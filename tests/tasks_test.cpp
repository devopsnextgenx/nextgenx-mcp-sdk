#include "cppmcp/server.hpp"

#include <chrono>
#include <iostream>
#include <stdexcept>
#include <string>
#include <thread>

namespace {

using Json = nlohmann::json;

void require(bool condition, const char* message) {
    if (!condition) throw std::runtime_error(message);
}

cppmcp::core::Message send(cppmcp::Server& server, const std::string& method,
                          Json params = Json::object(),
                          std::string principal = "anonymous",
                          bool task_capability = false) {
    auto& meta = params["_meta"];
    if (!meta.is_object()) meta = Json::object();
    meta["io.modelcontextprotocol/protocolVersion"] = "2026-07-28";
    Json capabilities = Json::object();
    if (task_capability || method.starts_with("tasks/")) {
        capabilities["extensions"]["io.modelcontextprotocol/tasks"] = Json::object();
    }
    meta["io.modelcontextprotocol/clientCapabilities"] = std::move(capabilities);
    cppmcp::ToolContext context({}, {}, params);
    context.set_request_subject(std::move(principal));
    return server.handle_request({std::int64_t{1}, method, std::move(params)}, &context);
}

Json result(cppmcp::core::Message message) {
    const auto* response = std::get_if<cppmcp::core::ResultResponse>(&message);
    require(response != nullptr, "expected successful JSON-RPC response");
    return response->result;
}

std::int32_t error_code(cppmcp::core::Message message) {
    const auto* response = std::get_if<cppmcp::core::ErrorResponse>(&message);
    require(response != nullptr, "expected JSON-RPC error response");
    return response->error.code;
}

std::unique_ptr<cppmcp::Server> make_server(
    std::shared_ptr<cppmcp::ITaskStore> store = {},
    std::chrono::milliseconds ttl = std::chrono::seconds(2)) {
    cppmcp::ServerOptions options;
    if (store) options.task_store = std::move(store);
    options.task_ttl = ttl;
    auto server = std::make_unique<cppmcp::Server>(
        cppmcp::ServerInfo{"tasks-test", "Tasks test", "1"}, options);
    cppmcp::ToolDefinition definition;
    definition.name = "work";
    definition.input_schema = Json{
        {"type", "object"},
        {"properties", {{"delay_ms", {{"type", "integer"}}}}},
        {"additionalProperties", false}};
    server->add_tool(cppmcp::ToolBuilder(std::move(definition))
                        .task_mode(cppmcp::ToolTaskMode::optional),
        [](const Json& args, const Json&, cppmcp::TaskContext& context)
            -> cppmcp::ToolHandlerResult {
            const auto deadline = std::chrono::steady_clock::now() +
                std::chrono::milliseconds(args.value("delay_ms", 20));
            context.update_status("working");
            while (!context.is_cancelled() &&
                   std::chrono::steady_clock::now() < deadline) {
                std::this_thread::sleep_for(std::chrono::milliseconds(2));
            }
            return cppmcp::ToolResult::text("done");
        });
    return server;
}

std::string create(cppmcp::Server& server, std::string principal = "anonymous",
                   int delay_ms = 25) {
    const auto created = result(send(server, "tools/call",
        {{"name", "work"}, {"arguments", {{"delay_ms", delay_ms}}}},
        std::move(principal), true));
    require(created.value("resultType", std::string{}) == "task", "task was not created");
    return created.at("taskId").get<std::string>();
}

void polling() {
    auto server_ptr = make_server();
    auto& server = *server_ptr;
    const auto id = create(server);
    const auto terminal = std::chrono::steady_clock::now() + std::chrono::seconds(2);
    Json current;
    bool observed_status_message = false;
    do {
        current = result(send(server, "tasks/get", {{"taskId", id}}));
        observed_status_message |=
            current.value("statusMessage", std::string{}) == "working";
        if (current.value("status", std::string{}) == "completed") break;
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    } while (std::chrono::steady_clock::now() < terminal);
    require(current.value("status", std::string{}) == "completed", "task did not complete");
    require(current.contains("result"), "terminal task omitted result");
    require(observed_status_message, "task status update was not visible while working");
}

void cancel() {
    auto server_ptr = make_server();
    auto& server = *server_ptr;
    const auto id = create(server, "anonymous", 500);
    result(send(server, "tasks/cancel", {{"taskId", id}}));
    const auto task = result(send(server, "tasks/get", {{"taskId", id}}));
    require(task.value("status", std::string{}) == "cancelled",
            "cancel did not transition task to cancelled");
}

void input_required() {
    auto server_ptr = make_server();
    auto& server = *server_ptr;
    cppmcp::ToolDefinition definition;
    definition.name = "confirm";
    server.add_tool(cppmcp::ToolBuilder(std::move(definition))
                        .task_mode(cppmcp::ToolTaskMode::always),
        [](const Json&, const Json&, cppmcp::TaskContext& context)
            -> cppmcp::ToolHandlerResult {
            if (!context.input_responses().contains("yes")) {
                return cppmcp::ToolResult::input_required({
                    {"yes", {{"method", "elicitation/create"}, {"params", Json::object()}}}});
            }
            return cppmcp::ToolResult::text("continued");
        });
    const auto created = result(send(server, "tools/call",
        {{"name", "confirm"}, {"arguments", Json::object()}}, "anonymous", true));
    const auto id = created.at("taskId").get<std::string>();
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(1);
    Json current;
    do {
        current = result(send(server, "tasks/get", {{"taskId", id}}));
        if (current.value("status", std::string{}) == "input_required") break;
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    } while (std::chrono::steady_clock::now() < deadline);
    require(current.value("status", std::string{}) == "input_required",
            "task did not request input");
    result(send(server, "tasks/update",
        {{"taskId", id}, {"inputResponses", {{"yes", {{"action", "accept"}}}}}}));
    do {
        current = result(send(server, "tasks/get", {{"taskId", id}}));
        if (current.value("status", std::string{}) == "completed") break;
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    } while (std::chrono::steady_clock::now() < deadline + std::chrono::seconds(1));
    require(current.value("status", std::string{}) == "completed",
            "task did not resume after input");
}

void owner_binding() {
    auto server_ptr = make_server();
    auto& server = *server_ptr;
    const auto id = create(server, "alice");
    for (const auto* method : {"tasks/get", "tasks/update", "tasks/cancel"}) {
        const auto params = std::string_view(method) == "tasks/update"
            ? Json{{"taskId", id}, {"inputResponses", Json::object()}}
            : Json{{"taskId", id}};
        require(error_code(send(server, method, params, "bob")) == -32602,
                "foreign principal accessed task");
    }
}

void ttl() {
    auto server_ptr = make_server({}, std::chrono::milliseconds(30));
    auto& server = *server_ptr;
    const auto id = create(server, "anonymous", 100);
    std::this_thread::sleep_for(std::chrono::milliseconds(50));
    require(error_code(send(server, "tasks/get", {{"taskId", id}})) == -32602,
            "expired task was still visible");
}

void two_instance() {
    auto store = std::make_shared<cppmcp::InMemoryTaskStore>();
    auto first_ptr = make_server(store);
    auto second_ptr = make_server(store);
    auto& first = *first_ptr;
    auto& second = *second_ptr;
    const auto id = create(first);
    const auto found = result(send(second, "tasks/get", {{"taskId", id}}));
    require(found.at("taskId") == id, "shared task store was not visible across instances");
}

void removed_methods() {
    auto server_ptr = make_server();
    auto& server = *server_ptr;
    for (const auto* method : {"tasks/list", "tasks/result"}) {
        require(error_code(send(server, method)) == -32601,
                "removed task method did not return method-not-found");
    }
}

void missing_capability() {
    auto server_ptr = make_server();
    auto& server = *server_ptr;
    Json params{{"_meta", {
        {"io.modelcontextprotocol/protocolVersion", "2026-07-28"},
        {"io.modelcontextprotocol/clientCapabilities", Json::object()}}}};
    cppmcp::ToolContext context({}, {}, params);
    const auto response = server.handle_request(
        {std::int64_t{1}, "tasks/get", {{"taskId", "not-known"}, {"_meta", params["_meta"]}}},
        &context);
    require(error_code(response) == -32021,
            "task method without declared extension did not return missing-capability");
}

void tool_error_completes_task() {
    cppmcp::Server server;
    cppmcp::ToolDefinition definition;
    definition.name = "tool_error";
    server.add_tool(cppmcp::ToolBuilder(std::move(definition))
                        .task_mode(cppmcp::ToolTaskMode::always),
        [](const Json&, const Json&, cppmcp::TaskContext&) {
            return cppmcp::ToolResult::error_text("tool-level error");
        });
    const auto created = result(send(server, "tools/call",
        {{"name", "tool_error"}, {"arguments", Json::object()}},
        "anonymous", true));
    const auto id = created.at("taskId").get<std::string>();
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(1);
    Json current;
    do {
        current = result(send(server, "tasks/get", {{"taskId", id}}));
        if (current.value("status", std::string{}) == "completed") break;
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    } while (std::chrono::steady_clock::now() < deadline);
    require(current.value("status", std::string{}) == "completed",
            "tool-level error was incorrectly represented as a failed task");
    require(current.contains("result") &&
                current["result"].value("isError", false),
            "completed task omitted its tool error result");
    require(!current.contains("error"),
            "tool-level error was incorrectly represented as a protocol error");
}

}  // namespace

int main(int argc, char** argv) {
    try {
        if (argc != 2) throw std::invalid_argument("test name is required");
        const std::string test = argv[1];
        if (test == "tasks_get_polling") polling();
        else if (test == "tasks_cancel") cancel();
        else if (test == "tasks_input_required") input_required();
        else if (test == "tasks_owner_binding") owner_binding();
        else if (test == "tasks_ttl") ttl();
        else if (test == "tasks_store_two_instance") two_instance();
        else if (test == "tasks_removed_methods") removed_methods();
        else if (test == "tasks_missing_capability") missing_capability();
        else if (test == "tasks_tool_error_completed") tool_error_completes_task();
        else throw std::invalid_argument("unknown test name");
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
