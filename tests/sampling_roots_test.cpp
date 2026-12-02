#include "cppmcp/client.hpp"
#include "cppmcp/server.hpp"

#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>

namespace {

using Json = nlohmann::json;

void require(bool condition, const char* message) {
    if (!condition) throw std::runtime_error(message);
}

Json caps(bool sampling = false, bool roots = false) {
    Json value = Json::object();
    if (sampling) value["sampling"] = Json::object();
    if (roots) value["roots"] = Json::object();
    return value;
}

cppmcp::core::Request tool_request(const Json& capabilities) {
    return {std::int64_t{1}, "tools/call",
        {{"name", "sample"}, {"arguments", {{"text", "hello"}}},
         {"_meta", {{"io.modelcontextprotocol/protocolVersion", "2026-07-28"},
                    {"io.modelcontextprotocol/clientCapabilities", capabilities}}}}};
}

Json sampling_response() {
    return {{"role", "assistant"},
            {"content", {{"type", "text"}, {"text", "SUMMARY"}}},
            {"model", "test-model"}, {"stopReason", "endTurn"}};
}

#if defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wdeprecated-declarations"
#endif

std::unique_ptr<cppmcp::Server> make_server() {
    auto server = std::make_unique<cppmcp::Server>();
    cppmcp::ToolDefinition tool;
    tool.name = "sample";
    server->add_tool(std::move(tool),
        [](const Json& args, const Json&, cppmcp::ToolContext& context)
            -> cppmcp::ToolHandlerResult {
            const auto response = context.create_message(cppmcp::SamplingRequest{{
                {"messages", Json::array({{{"role", "user"},
                    {"content", {{"type", "text"}, {"text", args.at("text")}}}}})},
                {"maxTokens", 1000}}});
            return cppmcp::ToolResult::text(
                response.value.at("content").at("text").get<std::string>());
        });
    cppmcp::ToolDefinition roots;
    roots.name = "roots";
    server->add_tool(std::move(roots),
        [](const Json&, const Json&, cppmcp::ToolContext& context) {
            Json values = Json::array();
            for (const auto& root : context.list_roots()) values.push_back(root.uri);
            return cppmcp::ToolResult::structured(std::move(values));
        });
    return server;
}

#if defined(__GNUC__)
#pragma GCC diagnostic pop
#endif

void modern_sampling() {
    auto server_ptr = make_server();
    auto& server = *server_ptr;
    auto request = tool_request(caps(true));
    auto response = server.handle_request(request);
    auto* result = std::get_if<cppmcp::core::ResultResponse>(&response);
    require(result && result->result.value("resultType", std::string{}) ==
                          "input_required", "modern sampling did not suspend");
    require(result->result["inputRequests"].contains("sampling-0"),
            "sampling input request key is missing");
    request.params["requestState"] = result->result["requestState"];
    request.params["inputResponses"] = {{"sampling-0", sampling_response()}};
    response = server.handle_request(request);
    result = std::get_if<cppmcp::core::ResultResponse>(&response);
    require(result && result->result["content"][0]["text"] == "SUMMARY",
            "modern sampling continuation did not complete");
}

void legacy_sampling() {
    auto server_ptr = make_server();
    auto& server = *server_ptr;
    Json params{{"name", "sample"}, {"arguments", {{"text", "hello"}}}};
    cppmcp::ToolContext context({}, {}, params, std::chrono::milliseconds(0), 100,
                                caps(true));
    context.set_input_request_handler([](const Json& request) {
        require(request["method"] == "sampling/createMessage",
                "legacy sampling used the wrong method");
        return sampling_response();
    });
    const auto response = server.handle_request(
        {std::int64_t{1}, "tools/call", params}, &context);
    const auto* result = std::get_if<cppmcp::core::ResultResponse>(&response);
    require(result && result->result["content"][0]["text"] == "SUMMARY",
            "legacy sampling continuation failed");
}

void approval_and_limits(bool approve) {
    auto server_ptr = make_server();
    auto& server = *server_ptr;
    auto [client_transport, server_transport] =
        cppmcp::core::make_memory_transport_pair();
    server_transport->on_message([&](const cppmcp::core::Message& message) {
        server_transport->send(server.handle_message(message));
    });
    struct Approver final : cppmcp::ISamplingApprover {
        explicit Approver(bool allowed) : value(allowed) {}
        bool value;
        bool approve(const cppmcp::SamplingRequest& request) override {
            require(request.params["maxTokens"] == 24,
                    "sampling maxTokens was not clamped");
            return value;
        }
    };
    cppmcp::ClientOptions options;
    options.sampling_approver = std::make_shared<Approver>(approve);
    options.sampling_handler = [](const cppmcp::SamplingRequest&) {
        return cppmcp::SamplingResult::text("SUMMARY", "test-model");
    };
    options.sampling_limits.max_tokens = 24;
    cppmcp::Client client({"test", "test", "1"},
                          cppmcp::NegotiationPolicy::prefer_modern, options);
    client.connect(client_transport);
    if (approve) {
        const auto result = client.call_tool("sample", {{"text", "hello"}});
        require(result["content"][0]["text"] == "SUMMARY",
                "approved sampling did not complete");
    } else {
        bool denied = false;
        try {
            (void)client.call_tool("sample", {{"text", "hello"}});
        } catch (const std::exception&) {
            denied = true;
        }
        require(denied, "sampling denial was not enforced");
    }
    client.close();
}

void sampling_response_validation() {
    const auto valid = sampling_response();
    for (auto value : {Json{{"role", "user"}, {"content", valid["content"]},
                            {"model", "model"}, {"stopReason", "endTurn"}},
                       Json{{"role", "assistant"},
                            {"content", {{"type", "other"}}},
                            {"model", "model"}, {"stopReason", "endTurn"}},
                       Json{{"role", "assistant"}, {"content", valid["content"]},
                            {"model", "model"}, {"stopReason", "bad"}}}) {
        bool rejected = false;
        try {
            (void)cppmcp::validate_sampling_result(value);
        } catch (const std::invalid_argument&) {
            rejected = true;
        }
        require(rejected, "invalid sampling response was accepted");
    }
    bool oversized = false;
    try {
        (void)cppmcp::validate_sampling_result(valid, 8);
    } catch (const std::length_error&) {
        oversized = true;
    }
    require(oversized, "oversized sampling response was accepted");
}

#if defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wdeprecated-declarations"
#endif

void sampling_tool_use_limit() {
    cppmcp::ServerOptions options;
    options.max_sampling_tool_iterations = 1;
    cppmcp::Server server({"loop", "loop", "1"}, options);
    cppmcp::ToolDefinition definition;
    definition.name = "loop";
    server.add_tool(std::move(definition),
        [](const Json&, const Json&, cppmcp::ToolContext& context)
            -> cppmcp::ToolHandlerResult {
            const cppmcp::SamplingRequest request{{
                {"messages", Json::array({{{"role", "user"},
                    {"content", {{"type", "text"}, {"text", "do work"}}}}})},
                {"maxTokens", 100},
                {"tools", Json::array({{{"name", "work"},
                    {"inputSchema", {{"type", "object"}}}}})},
                {"toolChoice", {{"mode", "auto"}}},
            }};
            (void)context.create_message(request);
            (void)context.create_message(request);
            return cppmcp::ToolResult::text("done");
        });
    cppmcp::core::Request request{
        std::int64_t{1}, "tools/call",
        {{"name", "loop"}, {"arguments", Json::object()},
         {"_meta", {{"io.modelcontextprotocol/protocolVersion", "2026-07-28"},
                    {"io.modelcontextprotocol/clientCapabilities",
                     {{"sampling", {{"tools", Json::object()}}}}}}}}};
    auto response = server.handle_request(request);
    auto* pending = std::get_if<cppmcp::core::ResultResponse>(&response);
    require(pending && pending->result["inputRequests"].contains("sampling-0"),
            "tool-use request did not suspend");
    const Json tool_use{{"role", "assistant"},
        {"content", Json::array({{{"type", "tool_use"}, {"id", "call-1"},
            {"name", "work"}, {"input", Json::object()}}})},
        {"model", "test-model"}, {"stopReason", "toolUse"}};
    request.params["requestState"] = pending->result["requestState"];
    request.params["inputResponses"] = {{"sampling-0", tool_use}};
    response = server.handle_request(request);
    pending = std::get_if<cppmcp::core::ResultResponse>(&response);
    require(pending && pending->result["inputRequests"].contains("sampling-1"),
            "second sampling request did not suspend");
    request.params["requestState"] = pending->result["requestState"];
    request.params["inputResponses"] = {{"sampling-1", tool_use}};
    response = server.handle_request(request);
    pending = std::get_if<cppmcp::core::ResultResponse>(&response);
    require(pending && pending->result.contains("isError") &&
                pending->result["isError"] == true,
            "sampling tool-use iteration cap was not enforced");
}

#if defined(__GNUC__)
#pragma GCC diagnostic pop
#endif

void modern_roots() {
    auto server_ptr = make_server();
    auto& server = *server_ptr;
    cppmcp::core::Request request{
        std::int64_t{1}, "tools/call",
        {{"name", "roots"}, {"arguments", Json::object()},
         {"_meta", {{"io.modelcontextprotocol/protocolVersion", "2026-07-28"},
                    {"io.modelcontextprotocol/clientCapabilities", caps(false, true)}}}}};
    auto response = server.handle_request(request);
    auto* result = std::get_if<cppmcp::core::ResultResponse>(&response);
    require(result && result->result["inputRequests"].contains("roots-0"),
            "modern roots request did not suspend");
    request.params["requestState"] = result->result["requestState"];
    request.params["inputResponses"] = {{"roots-0", {{"roots", Json::array({
        {{"uri", "file:///workspace"}, {"name", "ws"}}})}}}};
    response = server.handle_request(request);
    result = std::get_if<cppmcp::core::ResultResponse>(&response);
    require(result && result->result["structuredContent"][0] == "file:///workspace",
            "modern roots continuation failed");
}

void legacy_roots() {
    auto server_ptr = make_server();
    auto& server = *server_ptr;
    Json params{{"name", "roots"}, {"arguments", Json::object()}};
    cppmcp::ToolContext context({}, {}, params, std::chrono::milliseconds(0), 100,
                                caps(false, true));
    context.set_input_request_handler([](const Json& request) {
        require(request["method"] == "roots/list", "legacy roots used wrong method");
        return Json{{"roots", Json::array({{{"uri", "file:///workspace"}}})}};
    });
    const auto response = server.handle_request(
        {std::int64_t{1}, "tools/call", params}, &context);
    const auto* result = std::get_if<cppmcp::core::ResultResponse>(&response);
    require(result && result->result["structuredContent"][0] == "file:///workspace",
            "legacy roots request failed");
    bool rejected = false;
    try {
        (void)cppmcp::validate_roots_result(
            {{"roots", Json::array({{{"uri", "file:///workspace/../secret"}}})}});
    } catch (const std::invalid_argument&) {
        rejected = true;
    }
    require(rejected, "roots path traversal was accepted");
}

}  // namespace

int main(int argc, char** argv) {
    try {
        if (argc != 2) throw std::invalid_argument("test name is required");
        const std::string test = argv[1];
        if (test == "sampling_modern_mrtr") modern_sampling();
        else if (test == "sampling_legacy") legacy_sampling();
        else if (test == "sampling_approval") {
            approval_and_limits(true);
            approval_and_limits(false);
        }
        else if (test == "sampling_limits") {
            sampling_response_validation();
            approval_and_limits(true);
            sampling_tool_use_limit();
        } else if (test == "roots_modern") modern_roots();
        else if (test == "roots_legacy") legacy_roots();
        else throw std::invalid_argument("unknown test name");
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
