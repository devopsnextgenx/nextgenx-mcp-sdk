// stdio MCP server: tools (incl. phase-4 tools) + prompts, resources, completions, tasks.
//
// Request path:  Connection -> FeatureRegistry::try_handle -> (fallthrough) Server::handle_message
// Prompts/resources/completions/tasks are served by the registry in examples/common because the
// public cppmcp::Server only registers tools.

#include <chrono>
#include <condition_variable>
#include <cstdlib>
#include <limits>
#include <memory>
#include <fstream>
#include <mutex>
#include <stop_token>
#include <stdexcept>
#include <string>
#include <thread>
#include <variant>

#include "cppmcp/core/connection.hpp"
#include "cppmcp/core/log.hpp"
#include "cppmcp/server.hpp"
#include "cppmcp/server/apps.hpp"
#include "cppmcp/transport/stdio.hpp"

#include "../common/demo_features.hpp"
#include "../common/phase4_tools.hpp"
#include "../common/sampling_roots_tools.hpp"

namespace {

using Json = nlohmann::json;

const char* reason_name(cppmcp::core::CloseReason reason) {
    using cppmcp::core::CloseReason;
    switch (reason) {
        case CloseReason::normal: return "normal";
        case CloseReason::eof: return "eof";
        case CloseReason::parse_error: return "parse_error";
        case CloseReason::timeout: return "timeout";
        case CloseReason::error: return "error";
        case CloseReason::child_exit: return "child_exit";
        case CloseReason::shutdown: return "shutdown";
    }
    return "unknown";
}

void add_basic_tools(cppmcp::Server& server) {
    server.app("ui://demo/chart").html_file("examples/apps/chart.html").prefers_border(true);
    server.app("ui://demo/form").html_file("examples/apps/form.html")
        .csp([]{cppmcp::apps::CspPolicy c; c.connect_domains={"https://api.example.com"}; return c;}())
        .permissions([]{cppmcp::apps::PermissionsPolicy p; p.clipboard_write=true; return p;}());
    server.add_request_handler("resources/read", [](const cppmcp::core::Request& request,
                                                      cppmcp::ToolContext&) -> cppmcp::core::Message {
        const auto uri=request.params.value("uri",std::string{});
        std::string path;
        cppmcp::apps::UiResourceMeta meta;
        if(uri=="ui://demo/chart") path="examples/apps/chart.html",meta.prefers_border=true;
        else if(uri=="ui://demo/form") { path="examples/apps/form.html";meta.csp.connect_domains={"https://api.example.com"};meta.permissions.clipboard_write=true; }
        else return cppmcp::core::ErrorResponse{request.id,cppmcp::core::protocol_error(
            cppmcp::core::ErrorCode::invalid_params,"Resource not found")};
        std::ifstream input;
        for(const std::string& p:{path,"../"+path,"../../"+path}) {input.open(p,std::ios::binary);if(input)break;input.clear();}
        if(!input) return cppmcp::core::ErrorResponse{
            request.id,cppmcp::core::protocol_error(cppmcp::core::ErrorCode::internal_error,"Unable to read App resource")};
        std::string html((std::istreambuf_iterator<char>(input)),std::istreambuf_iterator<char>());
        nlohmann::json ui=cppmcp::apps::ui_resource_meta_to_json(meta);
        nlohmann::json content={{"uri",uri},{"mimeType",cppmcp::apps::kAppMimeType},{"text",html},{"_meta",{{"ui",ui}}}};
        nlohmann::json payload={{"contents",nlohmann::json::array({std::move(content)})}};
        if(request.params.value("_meta",nlohmann::json::object()).value("io.modelcontextprotocol/protocolVersion",std::string{})=="2026-07-28") {
            payload["ttlMs"]=60000;payload["cacheScope"]="private";
        }
        return cppmcp::core::ResultResponse{request.id,std::move(payload)};
    });
    cppmcp::ToolDefinition chart_demo;
    chart_demo.name="chart_demo"; chart_demo.description="Display a chart";
    chart_demo.input_schema=Json{{"type","object"},{"properties",{{"points",{{"type","integer"},{"minimum",1},{"maximum",50}}}}},
                                 {"required",Json::array({"points"})},{"additionalProperties",false}};
    server.add_tool(cppmcp::ToolBuilder(chart_demo).ui("ui://demo/chart"),
        [](const Json& args,const Json&,cppmcp::ToolContext& ctx)->cppmcp::ToolHandlerResult {
            int n=args.value("points",5); if(n<1||n>50) return cppmcp::ToolResult::error_text("invalid points");
            Json points=Json::array(); std::string csv;
            for(int i=1;i<=n;++i){points.push_back(i*i); if(i>1)csv+=",";csv+=std::to_string(i*i);}
            auto text=ctx.client_supports_ui()?"Chart ready: "+std::to_string(n)+" points (shown in the app)":"Chart data: ["+csv+"]";
            auto result=cppmcp::ToolResult::structured({{"points",points}},false);
            result.payload["content"]=Json::array({{{"type","text"},{"text",text}}});
            return result;
        });
    server.add_tool(cppmcp::ToolDefinition{
        .name="chart_refresh",
        .title="",.description="Refresh chart",
        .input_schema=Json{{"type","object"},{"properties",{{"points",{{"type","integer"},{"minimum",1},{"maximum",50}}}}},
                           {"required",Json::array({"points"})},{"additionalProperties",false}},
        .output_schema=Json::object(),
        .annotations=cppmcp::ToolAnnotation{},
        .meta=Json{{"ui",{{"visibility",Json::array({"app"})}}}},
        .handler=[](const Json& args,const Json&) {
            int n=args.value("points",5); Json points=Json::array(); for(int i=1;i<=n;++i)points.push_back(i*i);
            return cppmcp::ToolResult::structured({{"points",points}},true);
        }});
    server.add_tool(cppmcp::ToolDefinition{
        .name="form_demo",
        .title="",
        .description="Show form",
        .input_schema=Json{{"type","object"},{"additionalProperties",false}},
        .output_schema=Json::object(),
        .annotations=cppmcp::ToolAnnotation{},
        .meta=Json{{"ui",{{"resourceUri","ui://demo/form"},{"visibility",Json::array({"model","app"})}}}},
        .handler=[](const Json&,const Json&) {return cppmcp::ToolResult::text("Form ready");}});
    server.add_tool(cppmcp::ToolDefinition{
        .name="model_only",
        .title="",
        .description="Model only",
        .input_schema=Json{{"type","object"},{"additionalProperties",false}},
        .output_schema=Json::object(),
        .annotations=cppmcp::ToolAnnotation{},
        .meta=Json{{"ui",{{"visibility",Json::array({"model"})}}}},
        .handler=[](const Json&,const Json&) {return cppmcp::ToolResult::text("model only");}});
    server.add_tool({
        .name = "echo",
        .title = "Echo",
        .description = "Echo a value back to the client..",
        .input_schema = {{"type", "object"},
                         {"properties", {{"value", {{"type", "string"}}}}},
                         {"required", {"value"}},
                         {"additionalProperties", false}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{.read_only_hint = true},
        .meta = Json::object(),
        .handler = [](const Json& args, const Json&) { return args.value("value", Json(nullptr)); },
    });
    server.add_tool({
        .name = "add",
        .title = "Add",
        .description = "Add two numbers.",
        .input_schema = {{"type", "object"},
                         {"properties", {{"a", {{"type", "number"}}}, {"b", {{"type", "number"}}}}},
                         {"required", {"a", "b"}},
                         {"additionalProperties", false}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{.read_only_hint = true},
        .meta = Json::object(),
        .handler = [](const Json& args, const Json&) { return args.value("a", 0.0) + args.value("b", 0.0); },
    });
    cppmcp::ToolDefinition slow_report;
    slow_report.name = "slow_report";
    slow_report.title = "Slow report";
    slow_report.description = "Build a cancellable report in steps.";
    slow_report.input_schema = Json{
        {"type", "object"},
        {"properties", {{"steps", {{"type", "integer"}, {"minimum", 1}, {"maximum", 20}}},
                        {"step_ms", {{"type", "integer"}, {"minimum", 0}, {"maximum", 1000}}}}},
        {"required", Json::array({"steps", "step_ms"})},
        {"additionalProperties", false}};
    server.add_tool(cppmcp::ToolBuilder(std::move(slow_report))
                        .task_mode(cppmcp::ToolTaskMode::optional),
        [](const Json& args, const Json&, cppmcp::TaskContext& context)
            -> cppmcp::ToolHandlerResult {
            const auto steps = args.at("steps").get<int>();
            const auto delay = std::chrono::milliseconds(args.at("step_ms").get<int>());
            for (int step = 1; step <= steps; ++step) {
                if (context.is_cancelled()) {
                    return cppmcp::ToolResult::error_text("report cancelled");
                }
                if (context.is_task()) {
                    context.update_status("step " + std::to_string(step) + " of " +
                                          std::to_string(steps));
                }
                const auto deadline = std::chrono::steady_clock::now() + delay;
                while (!context.is_cancelled() &&
                       std::chrono::steady_clock::now() < deadline) {
                    std::this_thread::sleep_for(std::chrono::milliseconds(5));
                }
            }
            return cppmcp::ToolResult::text("report done");
        });

    cppmcp::ToolDefinition task_confirm;
    task_confirm.name = "task_confirm";
    task_confirm.title = "Confirm task";
    task_confirm.description = "Wait for a confirmation before completing.";
    task_confirm.input_schema = Json{{"type", "object"}, {"additionalProperties", false}};
    server.add_tool(cppmcp::ToolBuilder(std::move(task_confirm))
                        .task_mode(cppmcp::ToolTaskMode::always),
        [](const Json&, const Json&, cppmcp::TaskContext& context)
            -> cppmcp::ToolHandlerResult {
            if (!context.input_responses().contains("confirm")) {
                return cppmcp::ToolResult::input_required({
                    {"confirm", {{"method", "elicitation/create"},
                                 {"params", {{"mode", "form"},
                                             {"message", "Confirm this task"},
                                             {"requestedSchema",
                                              {{"type", "object"},
                                               {"properties", {{"confirm", {{"type", "boolean"}}}}},
                                               {"required", Json::array({"confirm"})},
                                               {"additionalProperties", false}}}}}}}});
            }
            const auto& response = context.input_responses().at("confirm");
            if (response.value("action", std::string{}) == "accept" &&
                response.value("content", Json::object()).value("confirm", false)) {
                return cppmcp::ToolResult::text("confirmed");
            }
            return cppmcp::ToolResult::text("not confirmed");
        });
}

}  // namespace

int main(int argc, char** argv) {
    cppmcp::examples::FeatureOptions feature_options;
    try {
        for (int i = 1; i < argc; ++i) {
            const std::string argument = argv[i];
            if (argument == "--resource-root" && i + 1 < argc) {
                feature_options.resource_root = argv[++i];
            } else if (argument == "--max-resource-bytes" && i + 1 < argc) {
                const std::string value = argv[++i];
                std::size_t consumed = 0;
                if (value.empty() || value.front() == '-') {
                    throw std::invalid_argument(
                        "--max-resource-bytes must be a non-negative integer");
                }
                const auto parsed = std::stoull(value, &consumed);
                if (consumed != value.size() ||
                    parsed > std::numeric_limits<std::size_t>::max()) {
                    throw std::invalid_argument("--max-resource-bytes is out of range");
                }
                feature_options.max_resource_bytes = static_cast<std::size_t>(parsed);
            } else {
                throw std::invalid_argument("unknown or incomplete option: " + argument);
            }
        }
    } catch (const std::exception& error) {
        CPPMCP_LOG_ERROR("stdio_server: " << error.what());
        return EXIT_FAILURE;
    }
    // Logs go to stderr (or CPPMCP_LOG_FILE); stdout is reserved for protocol frames.
    cppmcp::core::log::configure(cppmcp::core::log::Level::info);
    CPPMCP_LOG_INFO("starting cppmcp-stdio-server");

    cppmcp::Server server({"cppmcp-stdio-server", "stdio server", "0.1.0"});
    add_basic_tools(server);
    cppmcp::examples::add_sampling_roots_tools(server);
    cppmcp::examples::add_phase4_tools(server);

    cppmcp::examples::FeatureRegistry registry(feature_options);
    registry.add_resource(cppmcp::examples::ResourceDefinition{
        .uri="ui://demo/chart",.name="ui://demo/chart",
        .title="",
        .description="",
        .mime_type=cppmcp::apps::kAppMimeType,
        .read=[]()->cppmcp::examples::ResourceContent {
            std::ifstream input;
            for(const char* const& p:{"examples/apps/chart.html","../examples/apps/chart.html","../../examples/apps/chart.html"}) {input.open(p,std::ios::binary);if(input)break;input.clear();}
            std::string html((std::istreambuf_iterator<char>(input)),std::istreambuf_iterator<char>());
            return cppmcp::examples::ResourceContent{.text=html,.blob_base64=std::nullopt,.mime_type=cppmcp::apps::kAppMimeType};
        },
        .context_read={},
        .size=std::nullopt,
        .icons=nlohmann::json::array(),
        .annotations=nlohmann::json::object(),
        .meta={{"ui",cppmcp::apps::ui_resource_meta_to_json([]{cppmcp::apps::UiResourceMeta m;m.prefers_border=true;return m;}())}},
        .cache_hint=cppmcp::examples::CacheHint{60000,"private"}});
    registry.add_resource(cppmcp::examples::ResourceDefinition{
        .uri="ui://demo/form",.name="ui://demo/form",
        .title="",
        .description="",
        .mime_type=cppmcp::apps::kAppMimeType,
        .read=[]()->cppmcp::examples::ResourceContent {
            std::ifstream input;
            for(const char* const& p:{"examples/apps/form.html","../examples/apps/form.html","../../examples/apps/form.html"}) {input.open(p,std::ios::binary);if(input)break;input.clear();}
            std::string html((std::istreambuf_iterator<char>(input)),std::istreambuf_iterator<char>());
            return cppmcp::examples::ResourceContent{.text=html,.blob_base64=std::nullopt,.mime_type=cppmcp::apps::kAppMimeType};
        },
        .context_read={},
        .size=std::nullopt,
        .icons=nlohmann::json::array(),
        .annotations=nlohmann::json::object(),
        .meta={{"ui",cppmcp::apps::ui_resource_meta_to_json([]{
            cppmcp::apps::UiResourceMeta m;m.csp.connect_domains={"https://api.example.com"};
            m.permissions.clipboard_write=true;m.prefers_border=true;return m;}())}},
        .cache_hint=cppmcp::examples::CacheHint{60000,"private"}});
    cppmcp::examples::add_demo_features(registry);
    registry.add_file_resource_template();
    registry.set_tool_executor(cppmcp::examples::make_tool_executor(server));
    server.add_request_handler("prompts/get", [&registry](const cppmcp::core::Request& request,
                                                           cppmcp::ToolContext& context) {
        return *registry.try_handle(request, &context);
    });
    server.add_request_handler("resources/read", [&registry](const cppmcp::core::Request& request,
                                                              cppmcp::ToolContext& context) {
        return *registry.try_handle(request, &context);
    });

    auto transport = std::make_shared<cppmcp::transport::StdioServerTransport>();
    // tasks/result may block while a task runs, so keep spare workers.
    auto executor = std::make_shared<cppmcp::core::ThreadPoolExecutor>(8);
    auto connection = std::make_shared<cppmcp::core::Connection>(transport);

    // Server -> client notifications from the registry (resources/updated, tasks/status).
    registry.set_notifier([connection](const std::string& method, const Json& params) {
        connection->send_notification(method, params);
    });

    connection->set_request_handler([&](const cppmcp::core::Request& request) {
        executor->post([&, request] {
            if (request.method=="resources/read" &&
                request.params.value("uri",std::string{}).rfind("ui://",0)==0) {
                if (auto handled=registry.try_handle(request)) {
                    transport->send(*handled);
                    return;
                }
            }
            if (request.method != "prompts/get" && request.method != "resources/read") {
                if (auto handled = registry.try_handle(request)) {
                    transport->send(*handled);
                    return;
                }
            }
            std::stop_source cancellation;
            cppmcp::ToolContext context(cancellation.get_token(), [&](Json event) {
                if (!event.is_object() || !event.contains("method") || !event["method"].is_string()) return;
                connection->send_notification(event["method"].get<std::string>(),
                                              event.value("params", Json::object()));
            }, request.params);
            context.set_input_request_handler([connection](const Json& input) {
                return connection->send_request(input.at("method").get<std::string>(),
                                                input.value("params", Json::object()),
                                                std::chrono::seconds(30)).get();
            });
            auto response = server.handle_message(request, &context);
            context.finish();
            if (auto* result = std::get_if<cppmcp::core::ResultResponse>(&response)) {
                registry.augment_discover(result->result);
            }
            if (std::holds_alternative<cppmcp::core::ResultResponse>(response) ||
                std::holds_alternative<cppmcp::core::ErrorResponse>(response)) {
                transport->send(response);
            }
        });
    });
    connection->set_notification_handler([&](const cppmcp::core::Notification& notification) {
        (void)server.handle_notification(notification);
    });

    // Exit when the client goes away (stdin EOF). Callback runs on the reader thread: only signal.
    std::mutex done_mutex;
    std::condition_variable done_cv;
    bool done = false;
    transport->on_close([&](cppmcp::core::CloseReason reason) {
        CPPMCP_LOG_INFO("transport closed (reason=" << reason_name(reason) << "); shutting down");
        {
            std::lock_guard<std::mutex> lock(done_mutex);
            done = true;
        }
        done_cv.notify_all();
    });

    connection->start();
    CPPMCP_LOG_INFO("ready; serving " << server.tools().size() << " tool(s) over stdio");

    // Touch demo://clock once a second; only subscribed clients receive notifications.
    std::jthread ticker([&](std::stop_token stop) {
        while (!stop.stop_requested()) {
            std::this_thread::sleep_for(std::chrono::seconds(1));
            if (!stop.stop_requested()) registry.resource_updated("demo://clock");
        }
    });

    {
        std::unique_lock<std::mutex> lock(done_mutex);
        done_cv.wait(lock, [&] { return done; });
    }

    ticker.request_stop();
    ticker.join();
    registry.shutdown();  // cancels and joins running tasks before the connection goes away
    connection->close();
    executor.reset();
    CPPMCP_LOG_INFO("bye");
    return 0;
}
