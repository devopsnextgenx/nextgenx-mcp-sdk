// HTTP MCP server: tools (incl. phase-4 tools) + prompts, resources, completions, tasks.
//
// Default: examples' FrontDoor listener -> FeatureRegistry -> (fallthrough) McpHttpHandler.
// --sdk-listener: the SDK's own Server::run_http (TLS etc.), tools only.

#include <algorithm>
#include <atomic>
#include <chrono>
#include <csignal>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <iterator>
#include <limits>
#include <memory>
#include <stdexcept>
#include <stop_token>
#include <string>
#include <thread>
#include <utility>

#include "cppmcp/server.hpp"
#include "cppmcp/server/apps.hpp"
#include "cppmcp/auth/jwt_verifier.hpp"
#include "cppmcp/auth/introspection_verifier.hpp"
#include "cppmcp/transport/http.hpp"
#include "cppmcp/transport/http_server.hpp"

#include "../common/demo_features.hpp"
#include "../common/phase4_tools.hpp"
#include "../common/sampling_roots_tools.hpp"
#include "augmenting_exchange.hpp"
#include "front_door.hpp"

namespace {

using Json = nlohmann::json;

void add_tools(cppmcp::Server& server) {
    server.app("ui://demo/chart")
        .html_file("examples/apps/chart.html")
        .prefers_border(true);
    server.app("ui://demo/form")
        .html_file("examples/apps/form.html")
        .csp([]{cppmcp::apps::CspPolicy c;c.connect_domains={"https://api.example.com"};return c;}())
        .permissions([]{cppmcp::apps::PermissionsPolicy p;p.clipboard_write=true;return p;}())
        .prefers_border(true);

    cppmcp::ToolDefinition chart_demo;
    chart_demo.name = "chart_demo";
    chart_demo.description = "Display a deterministic chart.";
    chart_demo.input_schema = Json{{"type","object"},
        {"properties",{{"points",{{"type","integer"},{"minimum",1},{"maximum",50}}}}},
        {"required",Json::array({"points"})},{"additionalProperties",false}};
    chart_demo.meta = Json::object();
    chart_demo.handler = {};
    server.add_tool(cppmcp::ToolBuilder(chart_demo).ui("ui://demo/chart"),
        [](const Json& args, const Json&, cppmcp::ToolContext& ctx)
        -> cppmcp::ToolHandlerResult {
            int n = args.value("points", 5);
            if (n < 1 || n > 50) return cppmcp::ToolResult::error_text("points must be between 1 and 50");
            Json points = Json::array();
            std::string csv;
            for (int i = 1; i <= n; ++i) {
                points.push_back(i * i);
                if (i > 1) csv += ",";
                csv += std::to_string(i * i);
            }
            auto text = ctx.client_supports_ui()
                ? "Chart ready: " + std::to_string(n) + " points (shown in the app)"
                : "Chart data: [" + csv + "]";
            cppmcp::ToolResult result = cppmcp::ToolResult::structured({{"points", points}}, false);
            result.payload["content"] = Json::array({{{"type","text"},{"text",text}}});
            return result;
        });

    // Context-aware text fallback is kept in the library-compatible pattern.
    server.add_tool(cppmcp::ToolDefinition{
        .name="chart_refresh",
        .title="",
        .description="Refresh chart data.",
        .input_schema=Json{{"type","object"},{"properties",{{"points",{{"type","integer"},{"minimum",1},{"maximum",50}}}}},
                           {"required",Json::array({"points"})},{"additionalProperties",false}},
        .output_schema=Json::object(),
        .annotations=cppmcp::ToolAnnotation{},
        .meta=Json{{"ui",{{"visibility",Json::array({"app"})}}}},
        .handler=[](const Json& args,const Json&) {
            int n=args.value("points",5); Json points=Json::array();
            for(int i=1;i<=n;++i) points.push_back(i*i);
            return cppmcp::ToolResult::structured({{"points",points}}, true);
        }});
    server.add_tool(cppmcp::ToolDefinition{
        .name="form_demo",
        .title="",
        .description="Show a form app.",
        .input_schema=Json{{"type","object"},{"additionalProperties",false}},
        .output_schema=Json::object(),
        .annotations=cppmcp::ToolAnnotation{},
        .meta=Json{{"ui",{{"resourceUri","ui://demo/form"},{"visibility",Json::array({"model","app"})}}}},
        .handler=[](const Json&,const Json&) { return cppmcp::ToolResult::text("Form ready"); }});
    server.add_tool(cppmcp::ToolDefinition{
        .name="model_only",
        .title="",
        .description="Model-visible tool.",
        .input_schema=Json{{"type","object"},{"additionalProperties",false}},
        .output_schema=Json::object(),
        .annotations=cppmcp::ToolAnnotation{},
        .meta=Json{{"ui",{{"visibility",Json::array({"model"})}}}},
        .handler=[](const Json&,const Json&) { return cppmcp::ToolResult::text("model only"); }});
    server.add_tool({
        .name = "echo",
        .title = "Echo",
        .description = "Return the supplied value.",
        .input_schema = Json{{"type", "object"},
                             {"properties", {{"value", {{"description", "The value to return unchanged."}}}}},
                             {"required", Json::array({"value"})},
                             {"additionalProperties", false}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{.read_only_hint = true},
        .meta = Json::object(),
        .handler = [](const Json& args, const Json&) { return args.value("value", Json(nullptr)); },
    });
    server.add_tool(cppmcp::ToolDefinition{
        .name = "whoami",
        .title = "Current principal",
        .description = "Return the verified caller identity and granted scopes.",
        .input_schema = Json{{"type", "object"}, {"additionalProperties", false}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{},
        .meta = Json::object(),
        .handler = {},
    }, [](const Json&, const Json&, cppmcp::ToolContext& context) {
        const auto* principal = context.auth();
        if (principal == nullptr) {
            return Json{{"sub", "anonymous"}, {"client_id", ""}, {"scopes", Json::array()}};
        }
        return Json{{"sub", principal->subject},
                    {"client_id", principal->client_id},
                    {"scopes", std::vector<std::string>(principal->scopes.begin(),
                                                        principal->scopes.end())}};
    });
    server.add_tool(cppmcp::ToolDefinition{
        .name = "export_report",
        .title = "Export report",
        .description = "Export a report to the example files area.",
        .input_schema = Json{{"type", "object"}, {"additionalProperties", false}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{},
        .meta = Json::object(),
        .handler = [](const Json&, const Json&) {
            return Json{{"exported", true}};
        },
    }.requires_scopes({"reports:read", "files:write"}));
    server.add_tool({
        .name = "add",
        .title = "Add",
        .description = "Add two numbers.",
        .input_schema = Json{{"type", "object"},
                             {"properties", {{"a", {{"type", "number"}, {"description", "First addend."}}},
                                             {"b", {{"type", "number"}, {"description", "Second addend."}}}}},
                             {"required", Json::array({"a", "b"})},
                             {"additionalProperties", false}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{.read_only_hint = true},
        .meta = Json::object(),
        .handler = [](const Json& args, const Json&) { return Json(args.value("a", 0.0) + args.value("b", 0.0)); },
    });
    server.add_tool({
        .name = "slow_count",
        .title = "Slow count",
        .description = "Wait between counting steps.",
        .input_schema = Json{{"type", "object"},
                             {"properties", {{"count", {{"type", "integer"}, {"minimum", 0},
                                                        {"description", "Number of steps (default: 5)."}}},
                                             {"delay_ms", {{"type", "integer"}, {"minimum", 0},
                                                           {"description", "Delay between steps in ms (default: 10)."}}}}},
                             {"additionalProperties", false}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{},
        .meta = Json::object(),
        .handler = {},
    }, [](const Json& args, const Json&, cppmcp::ToolContext& context) {
        const auto count = args.value("count", 5);
        const auto delay = args.value("delay_ms", 10);
        for (int i = 1; i <= count; ++i) {
            const auto step_delay = std::chrono::milliseconds(10);
            for (auto elapsed = std::chrono::milliseconds(0); elapsed < std::chrono::milliseconds(delay);
                 elapsed += step_delay) {
                if (context.cancelled()) return Json{{"count", i - 1}, {"cancelled", true}};
                std::this_thread::sleep_for(std::min(step_delay, std::chrono::milliseconds(delay) - elapsed));
            }
            if (context.cancellation_token().stop_possible()) {
                context.emit(Json{{"type", "progress"}, {"count", i}, {"total", count}});
            }
        }
        return Json{{"count", count}};
    });
    server.add_tool({
        .name = "emit_demo",
        .title = "Emission demo",
        .description = "Return a simple result for the SSE demonstration.",
        .input_schema = Json{{"type", "object"},
                             {"properties", {{"count", {{"type", "integer"}, {"minimum", 0},
                                                        {"description", "Number of progress events (default: 3)."}}}}},
                             {"additionalProperties", false}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{},
        .meta = Json::object(),
        .handler = {},
    }, [](const Json& args, const Json&, cppmcp::ToolContext& context) {
        const auto count = args.value("count", 3);
        for (int i = 1; i <= count; ++i) {
            if (context.cancellation_token().stop_possible()) {
                context.emit(Json{{"type", "progress"}, {"count", i}, {"total", count}});
            }
        }
        return Json{{"count", count}};
    });
    server.add_tool(cppmcp::ToolDefinition{
        .name = "weather_like",
        .title = "Weather-like report",
        .description = "Return a deterministic example forecast.",
        .input_schema = Json{{"type", "object"},
                             {"properties", {{"city", {{"type", "string"}, {"description", "City for the report."}}}}},
                             {"required", Json::array({"city"})},
                             {"additionalProperties", false}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{},
        .meta = Json::object(),
        .handler = [](const Json& args, const Json&) {
            return Json{{"city", args.value("city", std::string("unknown"))},
                        {"conditions", "clear"}, {"temperature_c", 21}};
        },
    }.header_param("city"));
}

void add_task_tools(cppmcp::Server& server) {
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
                    context.progress(step, steps);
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

unsigned short parse_port(const std::string& value) {
    std::size_t consumed = 0;
    const auto parsed = std::stoul(value, &consumed);
    if (consumed != value.size() || parsed > 65535) throw std::invalid_argument("port must be an integer from 0 to 65535");
    return static_cast<unsigned short>(parsed);
}

cppmcp::transport::HttpMode parse_mode(const std::string& value) {
    if (value == "modern") return cppmcp::transport::HttpMode::modern;
    if (value == "legacy") return cppmcp::transport::HttpMode::legacy;
    if (value == "dual") return cppmcp::transport::HttpMode::dual;
    throw std::invalid_argument("mode must be one of: modern, legacy, dual");
}

std::chrono::milliseconds parse_ms(const std::string& value) {
    std::size_t consumed = 0;
    const auto parsed = std::stoul(value, &consumed);
    if (consumed != value.size() || parsed > static_cast<unsigned long>(std::numeric_limits<int>::max())) {
        throw std::invalid_argument("interval must be an integer millisecond value");
    }
    return std::chrono::milliseconds(static_cast<int>(parsed));
}

std::size_t parse_size(const std::string& value, const char* option) {
    if (value.empty() || value.front() == '-') {
        throw std::invalid_argument(std::string(option) + " must be a non-negative integer");
    }
    std::size_t consumed = 0;
    const auto parsed = std::stoull(value, &consumed);
    if (consumed != value.size() || parsed > std::numeric_limits<std::size_t>::max()) {
        throw std::invalid_argument(std::string(option) + " is out of range");
    }
    return static_cast<std::size_t>(parsed);
}

std::string parse_request_state_key(const std::string& value) {
    if (value.size() != 64 || !std::all_of(value.begin(), value.end(), [](unsigned char ch) { return std::isxdigit(ch) != 0; })) {
        throw std::invalid_argument("request-state key must contain exactly 64 hexadecimal characters");
    }
    return value;
}

bool https_url(const std::string& value) {
    return value.starts_with("https://");
}

std::vector<std::string> split_scopes(const std::string& value) {
    std::vector<std::string> result;
    std::size_t offset = 0;
    while (offset < value.size()) {
        while (offset < value.size() && std::isspace(static_cast<unsigned char>(value[offset]))) {
            ++offset;
        }
        const auto end = value.find_first_of(" \t\r\n", offset);
        if (offset < value.size()) {
            result.push_back(value.substr(offset, end == std::string::npos
                                                     ? end : end - offset));
        }
        if (end == std::string::npos) break;
        offset = end + 1;
    }
    return result;
}

std::string read_request_state_key_file(const std::string& path) {
    std::ifstream input(path, std::ios::binary);
    if (!input) throw std::runtime_error("unable to open request-state key file");
    std::string value((std::istreambuf_iterator<char>(input)),
                      std::istreambuf_iterator<char>());
    if (input.bad()) throw std::runtime_error("unable to read request-state key file");
    while (!value.empty() && (value.back() == '\n' || value.back() == '\r')) {
        value.pop_back();
    }
    return parse_request_state_key(value);
}

std::string read_secret_file(const std::string& path) {
    std::ifstream input(path, std::ios::binary);
    if (!input) throw std::runtime_error("unable to open introspection secret file");
    std::string value((std::istreambuf_iterator<char>(input)),
                      std::istreambuf_iterator<char>());
    if (input.bad() || value.empty() || value.size() > 8192) {
        throw std::runtime_error("introspection secret file is empty or too large");
    }
    while (!value.empty() && (value.back() == '\n' || value.back() == '\r')) {
        value.pop_back();
    }
    if (value.empty()) throw std::runtime_error("introspection secret file is empty");
    return value;
}

bool parse_validate_output(const std::string& value) {
    if (value == "on") return true;
    if (value == "off") return false;
    throw std::invalid_argument("--validate-output must be on or off");
}

std::optional<cppmcp::core::RpcError> validate_feature_headers(
    const cppmcp::core::Request& request, const cppmcp::transport::HttpRequest& http_request) {
    const auto meta = request.params.is_object() ? request.params.find("_meta")
                                                  : cppmcp::core::Json::const_iterator{};
    if (meta == request.params.end() || !meta->is_object() ||
        meta->value("io.modelcontextprotocol/protocolVersion", std::string{}) != "2026-07-28") {
        return std::nullopt;
    }

    auto mismatch = [](std::string header) {
        return cppmcp::core::RpcError{
            static_cast<std::int32_t>(cppmcp::core::ErrorCode::header_mismatch),
            "Mismatched " + header + " header", std::nullopt};
    };
    if (cppmcp::examples::header_value(http_request.headers, "Mcp-Method") != request.method) {
        return mismatch("Mcp-Method");
    }

    const bool needs_name = request.method == "prompts/get" || request.method == "resources/read";
    if (!needs_name) return std::nullopt;
    const char* field = request.method == "prompts/get" ? "name" : "uri";
    const auto target = request.params.find(field);
    const auto header = cppmcp::examples::header_value(http_request.headers, "Mcp-Name");
    std::string decoded;
    if (target == request.params.end() || !target->is_string() ||
        !cppmcp::transport::decode_mirrored_header_value(header, decoded) ||
        decoded != target->get<std::string>()) {
        return mismatch("Mcp-Name");
    }
    return std::nullopt;
}

std::atomic<bool> g_stop{false};
extern "C" void on_signal(int) { g_stop = true; }

}  // namespace

int main(int argc, char** argv) {
    try {
        cppmcp::transport::HttpOptions options;
        cppmcp::examples::FeatureOptions feature_options;
        std::string tls_cert, tls_key;
        std::string request_state_key_file;
        std::string introspection_url;
        std::string introspection_client_id;
        std::string introspection_secret_file;
        std::chrono::seconds introspection_cache_ttl{30};
        bool auth_insecure_http_for_testing = false;
        std::chrono::milliseconds tick_interval{0};
        std::chrono::milliseconds churn_interval{0};
        bool sdk_listener = false;
        std::size_t task_max_per_principal = 16;
        std::chrono::milliseconds task_ttl{60000};
        cppmcp::ServerOptions::AppsListing apps_listing =
            cppmcp::ServerOptions::AppsListing::always;
        bool apps_legacy_flat_key = false;
        for (int i = 1; i < argc; ++i) {
            const std::string argument = argv[i];
            if (argument == "--port" && i + 1 < argc) options.port = parse_port(argv[++i]);
            else if (argument == "--resource-root" && i + 1 < argc) feature_options.resource_root = argv[++i];
            else if (argument == "--max-resource-bytes" && i + 1 < argc)
                feature_options.max_resource_bytes = parse_size(argv[++i], "--max-resource-bytes");
            else if (argument == "--page-size" && i + 1 < argc)
                feature_options.page_size = parse_size(argv[++i], "--page-size");
            else if (argument == "--tick-ms" && i + 1 < argc) tick_interval = parse_ms(argv[++i]);
            else if (argument == "--churn-ms" && i + 1 < argc) churn_interval = parse_ms(argv[++i]);
            else if (argument == "--bind" && i + 1 < argc) options.bind_address = argv[++i];
            else if (argument == "--mode" && i + 1 < argc) { options.mode = parse_mode(argv[++i]); options.handler.mode = options.mode; }
            else if (argument == "--legacy-sse") options.handler.legacy_sse_enabled = true;
            else if (argument == "--legacy-sse-only") {
                options.handler.legacy_sse_enabled = true;
                options.handler.legacy_sse_only = true;
                options.handler.mode = cppmcp::transport::HttpMode::legacy;
                options.mode = cppmcp::transport::HttpMode::legacy;
            }
            else if (argument == "--legacy-sse-path" && i + 1 < argc)
                options.handler.legacy_sse_path = argv[++i];
            else if (argument == "--legacy-sse-endpoint-origin" && i + 1 < argc)
                options.handler.legacy_sse_endpoint_origin = argv[++i];
            else if (argument == "--task-ttl-ms" && i + 1 < argc)
                task_ttl = parse_ms(argv[++i]);
            else if (argument == "--task-max-per-principal" && i + 1 < argc)
                task_max_per_principal = parse_size(argv[++i], "--task-max-per-principal");
            else if (argument == "--ping-interval-ms" && i + 1 < argc) options.handler.ping_interval = parse_ms(argv[++i]);
            else if (argument == "--notify-interval-ms" && i + 1 < argc) options.notify_interval = parse_ms(argv[++i]);
            else if (argument == "--allow-non-loopback") { options.allow_non_loopback = true; options.allow_insecure_remote = true; }
            else if (argument == "--allow-insecure-remote") options.allow_insecure_remote = true;
            else if (argument == "--json-only") options.handler.response_mode = cppmcp::transport::HttpResponseMode::json_only;
            else if (argument == "--sse-only") options.handler.response_mode = cppmcp::transport::HttpResponseMode::sse_only;
            else if (argument == "--token" && i + 1 < argc) options.bearer_token = argv[++i];
            else if (argument == "--auth-issuer" && i + 1 < argc) {
                if (!options.oauth) options.oauth.emplace();
                options.oauth->authorization_servers.emplace_back(argv[++i]);
            }
            else if (argument == "--auth-resource" && i + 1 < argc) {
                if (!options.oauth) options.oauth.emplace();
                options.oauth->resource = argv[++i];
            }
            else if (argument == "--auth-scopes-supported" && i + 1 < argc) {
                if (!options.oauth) options.oauth.emplace();
                options.oauth->scopes_supported = split_scopes(argv[++i]);
            }
            else if (argument == "--auth-insecure-http-for-testing") {
                auth_insecure_http_for_testing = true;
            }
            else if (argument == "--auth-jwks-min-refresh-s" && i + 1 < argc) {
                if (!options.oauth) options.oauth.emplace();
                const auto seconds = parse_size(argv[++i], "--auth-jwks-min-refresh-s");
                if (seconds == 0) throw std::invalid_argument("--auth-jwks-min-refresh-s must be positive");
                options.oauth->jwks_min_refresh = std::chrono::seconds(seconds);
            }
            else if (argument == "--auth-listing" && i + 1 < argc) {
                if (!options.oauth) options.oauth.emplace();
                const std::string policy = argv[++i];
                if (policy != "show_all" && policy != "filter") {
                    throw std::invalid_argument("--auth-listing must be show_all or filter");
                }
                options.oauth->filter_listings = policy == "filter";
            }
            else if (argument == "--auth-omit-resource-metadata-param") {
                if (!options.oauth) options.oauth.emplace();
                options.oauth->omit_resource_metadata_parameter = true;
            }
            else if (argument == "--auth-introspect-url" && i + 1 < argc) {
                introspection_url = argv[++i];
            }
            else if (argument == "--auth-introspect-client-id" && i + 1 < argc) {
                introspection_client_id = argv[++i];
            }
            else if (argument == "--auth-introspect-secret-file" && i + 1 < argc) {
                introspection_secret_file = argv[++i];
            }
            else if (argument == "--auth-introspect-cache-s" && i + 1 < argc) {
                const auto seconds = parse_size(argv[++i], "--auth-introspect-cache-s");
                if (seconds == 0) throw std::invalid_argument("--auth-introspect-cache-s must be positive");
                introspection_cache_ttl = std::chrono::seconds(seconds);
            }
            else if (argument == "--tls-cert" && i + 1 < argc) tls_cert = argv[++i];
            else if (argument == "--tls-key" && i + 1 < argc) tls_key = argv[++i];
            else if (argument == "--request-state-key" && i + 1 < argc) options.request_state_key = parse_request_state_key(argv[++i]);
            else if (argument == "--request-state-key-file" && i + 1 < argc) request_state_key_file = argv[++i];
            else if (argument == "--validate-output" && i + 1 < argc) options.validate_output = parse_validate_output(argv[++i]);
            else if (argument == "--sdk-listener") sdk_listener = true;
            else if (argument == "--apps-listing" && i + 1 < argc) {
                const std::string policy = argv[++i];
                if (policy == "always") apps_listing = cppmcp::ServerOptions::AppsListing::always;
                else if (policy == "supported_only") apps_listing = cppmcp::ServerOptions::AppsListing::supported_only;
                else throw std::invalid_argument("--apps-listing must be always|supported_only");
            }
            else if (argument == "--apps-legacy-flat-key") apps_legacy_flat_key = true;
            else throw std::invalid_argument("unknown or incomplete option: " + argument);
        }
        if (options.oauth) {
            if (options.oauth->resource.empty() ||
                options.oauth->authorization_servers.empty()) {
                throw std::invalid_argument("OAuth requires --auth-resource and at least one --auth-issuer");
            }
            const auto validate_url = [&](const std::string& url, const char* label) {
                if (!https_url(url) &&
                    !(auth_insecure_http_for_testing && url.starts_with("http://"))) {
                    throw std::invalid_argument(std::string(label) +
                                                " must use HTTPS except for the explicit testing opt-in");
                }
            };
            validate_url(options.oauth->resource, "--auth-resource");
            for (const auto& issuer : options.oauth->authorization_servers) {
                validate_url(issuer, "--auth-issuer");
            }
            options.oauth->scope_hierarchy.add_implication("projects:admin", "projects:write");
            options.oauth->scope_hierarchy.add_implication("files:write", "files:read");
            options.handler.oauth = options.oauth;
            if (!introspection_url.empty()) {
                if (introspection_client_id.empty() ||
                    introspection_secret_file.empty()) {
                    throw std::invalid_argument(
                        "introspection requires client id and a secret file");
                }
                cppmcp::auth::IntrospectionVerifierOptions introspection;
                introspection.endpoint = std::move(introspection_url);
                introspection.client_id = std::move(introspection_client_id);
                introspection.client_secret = read_secret_file(introspection_secret_file);
                introspection.issuers = options.oauth->authorization_servers;
                introspection.resource = options.oauth->resource;
                introspection.cache_ttl = introspection_cache_ttl;
                introspection.network_policy.allow_http_loopback =
                    auth_insecure_http_for_testing;
                options.handler.token_verifier =
                    std::make_shared<cppmcp::auth::IntrospectionVerifier>(
                        std::move(introspection));
            } else {
                cppmcp::auth::JwtVerifierOptions jwt_options;
                jwt_options.issuers = options.oauth->authorization_servers;
                jwt_options.accepted_audiences = {options.oauth->resource};
                jwt_options.min_jwks_refresh = options.oauth->jwks_min_refresh;
                jwt_options.network_policy.allow_http_loopback =
                    auth_insecure_http_for_testing;
                options.handler.token_verifier =
                    std::make_shared<cppmcp::auth::JwtVerifier>(
                        std::move(jwt_options));
            }
            if (!https_url(options.oauth->resource) && !https_url(options.oauth->authorization_servers.front()) &&
                options.bind_address != "127.0.0.1" &&
                options.bind_address != "localhost" && !options.tls) {
                std::cerr << "WARNING: OAuth is enabled on a non-loopback plain-HTTP bind\n";
            }
        }
        if (options.request_state_key.empty()) {
            if (!request_state_key_file.empty()) {
                options.request_state_key = read_request_state_key_file(request_state_key_file);
            } else if (const char* key = std::getenv("CPPMCP_REQUEST_STATE_KEY")) {
                options.request_state_key = parse_request_state_key(key);
            }
        }
        if (tls_cert.empty() != tls_key.empty()) throw std::invalid_argument("--tls-cert and --tls-key must be supplied together");
        if (!tls_cert.empty()) {
            if (!sdk_listener) throw std::invalid_argument("TLS requires --sdk-listener (the example front door is plain HTTP)");
            options.tls = cppmcp::transport::HttpTlsOptions{.cert_chain_file = std::move(tls_cert), .private_key_file = std::move(tls_key)};
        }

        const cppmcp::ServerInfo info{"cppmcp-http-server", "cppmcp HTTP server", "0.1.0"};
        cppmcp::ServerOptions server_options;
        server_options.apps_listing = apps_listing;
        server_options.apps_emit_flat_alias = apps_legacy_flat_key;
        server_options.task_ttl = task_ttl;
        server_options.task_max_per_principal = task_max_per_principal;
        if (!options.request_state_key.empty() && !sdk_listener) {
            server_options.request_state_keys.push_back({"example", options.request_state_key});
        }
        cppmcp::Server server(info, server_options);
        server.features().configure(feature_options);
        add_tools(server);
        add_task_tools(server);
        cppmcp::examples::add_sampling_roots_tools(server);
        cppmcp::examples::add_phase4_tools(server);
        server.set_validate_output(options.validate_output);

        auto& registry = server.features();
        cppmcp::examples::add_demo_features(registry);
        registry.add_file_resource_template({"files:read"});
        server.add_request_handler("prompts/get", [&registry](const cppmcp::core::Request& request,
                                                               cppmcp::ToolContext& context) {
            return *registry.try_handle(request, &context);
        });
        server.add_request_handler("resources/read", [&registry](const cppmcp::core::Request& request,
                                                                  cppmcp::ToolContext& context) {
            return *registry.try_handle(request, &context);
        });
        // HTTP has no connection to push on: resource updates go through the SDK's subscription
        // registry (delivered to `listen` streams); task status is polled via tasks/get.
        registry.set_notifier([&server](const std::string& method, const Json& params) {
            if (method == "notifications/resources/updated") server.notify_resource_updated(params.value("uri", std::string{}));
        });
        registry.set_list_changed_notifier([&server](const std::string& kind) {
            if (kind == "prompts") server.notify_prompts_list_changed();
            else if (kind == "resources") server.notify_resources_list_changed();
        });

        std::jthread notifier;
        if (options.notify_interval.count() > 0) {
            notifier = std::jthread([&](std::stop_token stop) {
                while (!stop.stop_requested()) {
                    const auto until = std::chrono::steady_clock::now() + options.notify_interval;
                    while (!stop.stop_requested() && std::chrono::steady_clock::now() < until) {
                        std::this_thread::sleep_for(std::chrono::milliseconds(50));
                    }
                    if (stop.stop_requested()) break;
                    server.notify_tools_list_changed();
                    registry.resource_updated("demo://clock");
                }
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
                        context.update_status("step " + std::to_string(step) + " of " +
                                              std::to_string(steps));
                        context.progress(step, steps);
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
        std::jthread ticker;
        if (tick_interval.count() > 0) {
            ticker = std::jthread([&, next_counter = true](std::stop_token stop) mutable {
                while (!stop.stop_requested()) {
                    const auto until = std::chrono::steady_clock::now() + tick_interval;
                    while (!stop.stop_requested() && std::chrono::steady_clock::now() < until) {
                        std::this_thread::sleep_for(std::chrono::milliseconds(10));
                    }
                    if (stop.stop_requested()) break;
                    const std::string uri = next_counter ? "demo://counter" : "demo://other";
                    if (next_counter) {
                        cppmcp::examples::demo::counter_value.fetch_add(
                            1, std::memory_order_relaxed);
                    } else {
                        cppmcp::examples::demo::other_value.fetch_add(
                            1, std::memory_order_relaxed);
                    }
                    next_counter = !next_counter;
                    server.notify_resource_updated(uri);
                }
            });
        }
        std::jthread churn;
        if (churn_interval.count() > 0) {
            churn = std::jthread([&](std::stop_token stop) {
                bool registered = false;
                while (!stop.stop_requested()) {
                    const auto until = std::chrono::steady_clock::now() + churn_interval;
                    while (!stop.stop_requested() && std::chrono::steady_clock::now() < until) {
                        std::this_thread::sleep_for(std::chrono::milliseconds(10));
                    }
                    if (stop.stop_requested()) break;
                    if (registered) {
                        registry.remove_prompt("dynamic_prompt");
                        registry.remove_resource("demo://dynamic");
                    } else {
                        registry.add_prompt({
                            .name = "dynamic_prompt",
                            .title = "Dynamic prompt",
                            .description = "A prompt registered at runtime.",
                            .arguments = {},
                            .render = [](const Json&) {
                                return Json{{"messages",
                                             Json::array({{{"role", "user"},
                                                           {"content", {{"type", "text"},
                                                                        {"text", "dynamic"}}}}})}};
                            },
                        });
                        registry.add_resource({
                            .uri = "demo://dynamic",
                            .name = "dynamic",
                            .title = "Dynamic resource",
                            .description = "A resource registered at runtime.",
                            .mime_type = "text/plain",
                            .read = [] {
                                return cppmcp::examples::ResourceContent{
                                    "dynamic", std::nullopt, std::nullopt};
                            },
                        });
                    }
                    registered = !registered;
                }
            });
        }

        if (sdk_listener) {
            std::cerr << "http_server: using SDK listener (tools only; no prompts/resources/tasks)\n";
            server.run_http(options);
            notifier.request_stop();
            ticker.request_stop();
            churn.request_stop();
            return EXIT_SUCCESS;
        }

        if (!options.bearer_token.empty()) {
            const std::string expected = "Bearer " + options.bearer_token;
            options.handler.authenticator = [expected](const cppmcp::transport::HttpRequest& r) {
                return cppmcp::examples::header_value(r.headers, "Authorization") == expected;
            };
        }
        const bool loopback = options.bind_address == "127.0.0.1" || options.bind_address == "localhost";
        if (!loopback && !options.allow_non_loopback) {
            throw std::invalid_argument("refusing to bind " + options.bind_address + " without --allow-non-loopback");
        }

        cppmcp::transport::McpHttpHandler sdk_handler(server, options.handler);
        const std::string path = options.handler.path;

        cppmcp::examples::FrontDoor door(
            options.bind_address, options.port,
            [&](const std::shared_ptr<cppmcp::transport::IHttpExchange>& exchange) {
                const auto& request = exchange->request();
                const auto target = request.target.substr(0, request.target.find('?'));
                if (!options.oauth && target == path && request.method == "POST") {
                    if (!options.handler.authenticator || options.handler.authenticator(request)) {
                        const auto parsed = cppmcp::core::parse_message(request.body);
                        if (const auto* message = std::get_if<cppmcp::core::Message>(&parsed)) {
                            if (const auto* rpc = std::get_if<cppmcp::core::Request>(message)) {
                                if (const auto error = validate_feature_headers(*rpc, request)) {
                                    exchange->respond(
                                        400, {{"Content-Type", "application/json"}},
                                        cppmcp::core::serialize_message(
                                            cppmcp::core::ErrorResponse{rpc->id, *error}));
                                    return;
                                }
                                if (rpc->method.rfind("tasks/", 0) != 0 &&
                                    rpc->method != "prompts/get" &&
                                    rpc->method != "resources/read" &&
                                    rpc->method != "resources/subscribe" &&
                                    rpc->method != "resources/unsubscribe") {
                                    if (auto handled = registry.try_handle(*rpc)) {
                                    exchange->respond(200, {{"Content-Type", "application/json"}},
                                                      cppmcp::core::serialize_message(*handled));
                                    return;
                                    }
                                }
                            }
                        }
                    }
                }
                // Everything else (initialize/discover, tools/*, GET/DELETE, auth failures...) is the SDK's.
                sdk_handler.handle(std::make_shared<cppmcp::examples::AugmentingExchange>(exchange, registry));
            });

        std::cout << "LISTENING " << door.port() << std::endl;
        std::signal(SIGINT, on_signal);
        std::signal(SIGTERM, on_signal);
        while (!g_stop) std::this_thread::sleep_for(std::chrono::milliseconds(100));

        notifier.request_stop();
        ticker.request_stop();
        churn.request_stop();
        door.stop();
        if (notifier.joinable()) notifier.join();
        if (ticker.joinable()) ticker.join();
        if (churn.joinable()) churn.join();
        registry.shutdown();
        return EXIT_SUCCESS;
    } catch (const std::exception& error) {
        std::cerr << "http_server: " << error.what() << '\n';
        return EXIT_FAILURE;
    }
}
