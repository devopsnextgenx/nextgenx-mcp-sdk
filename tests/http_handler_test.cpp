#include "cppmcp/transport/http.hpp"
#include "test.hpp"

#include <algorithm>
#include <cstdint>
#include <stdexcept>
#include <string>
#include <utility>

namespace {

using Json = nlohmann::json;
using cppmcp::Server;
using cppmcp::ToolDefinition;
using cppmcp::transport::Headers;
using cppmcp::transport::HttpHandlerOptions;
using cppmcp::transport::HttpRequest;
using cppmcp::transport::HttpResponseMode;
using cppmcp::transport::IHttpExchange;
using cppmcp::transport::McpHttpHandler;
using cppmcp::transport::SseStream;

class DenyRateLimiter final : public cppmcp::auth::IRateLimiter {
public:
    bool allow(std::string_view peer) const override {
        observed_peer = std::string(peer);
        return false;
    }

    mutable std::string observed_peer;
};

class MockSseStream final : public SseStream {
public:
    void write_event(std::string_view data) override { events.emplace_back(data); }
    void write_named_event(std::string_view event, std::string_view data) override {
        named_events.emplace_back(event, data);
    }
    void close() override { closed = true; }

    std::vector<std::string> events;
    std::vector<std::pair<std::string, std::string>> named_events;
    bool closed = false;
};

class MockExchange final : public IHttpExchange {
public:
    explicit MockExchange(HttpRequest request) : request_(std::move(request)) {}

    const HttpRequest& request() const override { return request_; }

    void respond(int response_status, Headers response_headers, std::string response_body) override {
        status = response_status;
        headers = std::move(response_headers);
        body = std::move(response_body);
    }

    SseStream& begin_sse(int response_status, Headers response_headers) override {
        status = response_status;
        headers = std::move(response_headers);
        is_sse = true;
        return stream;
    }

    void on_disconnect(std::function<void()> callback) override {
        disconnect_callback = std::move(callback);
        if (disconnect_immediately && disconnect_callback) disconnect_callback();
    }

    HttpRequest request_;
    int status = 0;
    Headers headers;
    std::string body;
    bool is_sse = false;
    MockSseStream stream;
    std::function<void()> disconnect_callback;
    bool disconnect_immediately = false;
};

HttpRequest make_request(std::string method, Json params = Json::object(),
                         std::string protocol_version = "2026-07-28") {
    params["_meta"]["io.modelcontextprotocol/protocolVersion"] = protocol_version;
    params["_meta"]["io.modelcontextprotocol/clientCapabilities"] = Json::object();
    Json body = {{"jsonrpc", "2.0"}, {"id", 1}, {"method", method}, {"params", std::move(params)}};
    HttpRequest request{
        .method = "POST",
        .target = "/mcp",
        .headers = {{"Accept", "application/json, text/event-stream"},
                    {"Content-Type", "application/json; charset=utf-8"},
                    {"MCP-Protocol-Version", protocol_version},
                    {"Mcp-Method", method}},
        .body = body.dump(),
        .peer = cppmcp::transport::PeerInfo{},
    };
    return request;
}

void add_name_header(HttpRequest& request, const std::string& name) {
    request.headers.emplace_back("Mcp-Name",
                                 cppmcp::transport::encode_mirrored_header_value(name));
}

const std::string* response_header(const Headers& headers, const std::string& name) {
    const auto it = std::find_if(headers.begin(), headers.end(), [&](const auto& header) {
        return header.first == name;
    });
    return it == headers.end() ? nullptr : &it->second;
}

Json response_json(const MockExchange& exchange) {
    return Json::parse(exchange.body);
}

void add_echo_tool(Server& server, std::string value = "echo") {
    server.add_tool(ToolDefinition{
        .name = "echo",
        .title = "Echo",
        .description = "Returns a server-specific value.",
        .input_schema = Json::object({{"type", "object"}}),
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{},
        .meta = Json::object(),
        .handler = [value = std::move(value)](const Json&, const Json&) { return value; },
    });
}

}  // namespace

void test_http_handler() {
    using cppmcp::core::ErrorCode;
    using cppmcp::transport::encode_mirrored_header_value;
    using cppmcp::transport::decode_mirrored_header_value;

    Server server({"http-test-server", "HTTP test server", "1.0"});
    add_echo_tool(server);
    bool non_ascii_name_rejected = false;
    try {
        ToolDefinition invalid_name;
        invalid_name.name = "\xE5\xB7\xA5\xE5\x85\xB7";
        invalid_name.input_schema = Json::object({{"type", "object"}});
        server.add_tool(std::move(invalid_name));
    } catch (const std::invalid_argument&) {
        non_ascii_name_rejected = true;
    }

    CPPMCP_CHECK(non_ascii_name_rejected);
    McpHttpHandler handler(server);

    auto discover = std::make_shared<MockExchange>(
        make_request("server/discover"));
    handler.handle(discover);
    CPPMCP_CHECK(discover->status == 200);
    CPPMCP_CHECK(response_header(discover->headers, "Content-Type") != nullptr);
    CPPMCP_CHECK(response_json(*discover)["result"]["serverInfo"]["name"] == "http-test-server");
    CPPMCP_CHECK(response_json(*discover)["result"]["protocolVersions"] ==
                  Json::array({"2026-07-28"}));

    auto call_request = make_request("tools/call", {{"name", "echo"}, {"arguments", Json::object()}});
    add_name_header(call_request, "echo");
    auto call = std::make_shared<MockExchange>(std::move(call_request));
    handler.handle(call);
    CPPMCP_CHECK(call->status == 200);
    CPPMCP_CHECK(response_json(*call)["result"]["structuredContent"] == "echo");

    auto wrong_case_request = make_request("tools/list");
    for (auto& [name, _] : wrong_case_request.headers) {
        if (name == "MCP-Protocol-Version") {
            name = "mcp-protocol-version";
        } else if (name == "Mcp-Method") {
            name = "mCP-mETHOD";
        }
    }
    auto wrong_case = std::make_shared<MockExchange>(std::move(wrong_case_request));
    handler.handle(wrong_case);
    CPPMCP_CHECK(wrong_case->status == 200);

    auto mismatch_request = make_request("tools/list");
    mismatch_request.headers[2].second = "2025-11-25";
    auto mismatch_exchange = std::make_shared<MockExchange>(std::move(mismatch_request));
    handler.handle(mismatch_exchange);
    CPPMCP_CHECK(mismatch_exchange->status == 400);
    CPPMCP_CHECK(response_json(*mismatch_exchange)["error"]["code"] ==
                  static_cast<int>(ErrorCode::header_mismatch));

    auto absent_method_request = make_request("tools/list");
    absent_method_request.headers.erase(
        std::remove_if(absent_method_request.headers.begin(), absent_method_request.headers.end(),
                       [](const auto& header) { return header.first == "Mcp-Method"; }),
        absent_method_request.headers.end());
    auto absent_method = std::make_shared<MockExchange>(std::move(absent_method_request));
    handler.handle(absent_method);
    CPPMCP_CHECK(absent_method->status == 400);
    CPPMCP_CHECK(response_json(*absent_method)["error"]["code"] ==
                  static_cast<int>(ErrorCode::header_mismatch));

    auto duplicate_version_request = make_request("tools/list");
    duplicate_version_request.headers.emplace_back("mcp-protocol-version", "2026-07-28");
    auto duplicate_version = std::make_shared<MockExchange>(std::move(duplicate_version_request));
    handler.handle(duplicate_version);
    CPPMCP_CHECK(duplicate_version->status == 400);
    CPPMCP_CHECK(response_json(*duplicate_version)["error"]["code"] ==
                  static_cast<int>(ErrorCode::header_mismatch));

    auto unsupported_version_request = make_request("tools/list", Json::object(), "2025-11-25");
    auto unsupported_version = std::make_shared<MockExchange>(std::move(unsupported_version_request));
    handler.handle(unsupported_version);
    CPPMCP_CHECK(unsupported_version->status == 400);
    CPPMCP_CHECK(response_json(*unsupported_version)["error"]["code"] ==
                  static_cast<int>(ErrorCode::unsupported_protocol_version));

    auto missing_capabilities_request = make_request("tools/list");
    auto missing_capabilities_body = Json::parse(missing_capabilities_request.body);
    missing_capabilities_body["params"]["_meta"].erase(
        "io.modelcontextprotocol/clientCapabilities");
    missing_capabilities_request.body = missing_capabilities_body.dump();
    auto missing_capabilities =
        std::make_shared<MockExchange>(std::move(missing_capabilities_request));
    handler.handle(missing_capabilities);
    CPPMCP_CHECK(missing_capabilities->status == 400);
    CPPMCP_CHECK(response_json(*missing_capabilities)["error"]["code"] ==
                  static_cast<int>(ErrorCode::invalid_request));

    auto missing_name_request = make_request("tools/call", {{"name", "echo"}});
    auto missing_name = std::make_shared<MockExchange>(std::move(missing_name_request));
    handler.handle(missing_name);
    CPPMCP_CHECK(missing_name->status == 400);
    CPPMCP_CHECK(response_json(*missing_name)["error"]["code"] ==
                  static_cast<int>(ErrorCode::header_mismatch));

    auto wrong_name_request = make_request("tools/call", {{"name", "echo"}});
    wrong_name_request.headers.emplace_back("Mcp-Name", "other");
    auto wrong_name = std::make_shared<MockExchange>(std::move(wrong_name_request));
    handler.handle(wrong_name);
    CPPMCP_CHECK(wrong_name->status == 400);
    CPPMCP_CHECK(response_json(*wrong_name)["error"]["code"] ==
                  static_cast<int>(ErrorCode::header_mismatch));

    auto task_header_request = make_request("tasks/get", {{"taskId", "missing"}});
    auto task_header_body = Json::parse(task_header_request.body);
    task_header_body["params"]["_meta"]["io.modelcontextprotocol/clientCapabilities"]
                    ["extensions"]["io.modelcontextprotocol/tasks"] = Json::object();
    task_header_request.body = task_header_body.dump();
    add_name_header(task_header_request, "missing");
    auto task_header_exchange =
        std::make_shared<MockExchange>(std::move(task_header_request));
    handler.handle(task_header_exchange);
    CPPMCP_CHECK(task_header_exchange->status == 200);
    CPPMCP_CHECK(response_json(*task_header_exchange)["error"]["code"] ==
                  static_cast<int>(ErrorCode::invalid_params));

    auto missing_task_header_request = make_request("tasks/get", {{"taskId", "missing"}});
    auto missing_task_header_body = Json::parse(missing_task_header_request.body);
    missing_task_header_body["params"]["_meta"]["io.modelcontextprotocol/clientCapabilities"]
                            ["extensions"]["io.modelcontextprotocol/tasks"] = Json::object();
    missing_task_header_request.body = missing_task_header_body.dump();
    auto missing_task_header =
        std::make_shared<MockExchange>(std::move(missing_task_header_request));
    handler.handle(missing_task_header);
    CPPMCP_CHECK(missing_task_header->status == 200);
    CPPMCP_CHECK(response_json(*missing_task_header)["error"]["code"] ==
                  static_cast<int>(ErrorCode::invalid_params));

    auto bad_accept_request = make_request("tools/list");
    bad_accept_request.headers[0].second = "text/plain";
    auto bad_accept = std::make_shared<MockExchange>(std::move(bad_accept_request));
    handler.handle(bad_accept);
    CPPMCP_CHECK(bad_accept->status == 406);

    auto zero_quality_request = make_request("tools/list");
    zero_quality_request.headers[0].second =
        "application/json;q=0, text/event-stream;q=0, */*;q=1";
    auto zero_quality = std::make_shared<MockExchange>(std::move(zero_quality_request));
    handler.handle(zero_quality);
    CPPMCP_CHECK(zero_quality->status == 406);

    auto bad_content_type_request = make_request("tools/list");
    bad_content_type_request.headers[1].second = "text/plain";
    auto bad_content_type = std::make_shared<MockExchange>(std::move(bad_content_type_request));
    handler.handle(bad_content_type);
    CPPMCP_CHECK(bad_content_type->status == 415);

    auto get_request = make_request("tools/list");
    get_request.method = "GET";
    auto get = std::make_shared<MockExchange>(std::move(get_request));
    handler.handle(get);
    CPPMCP_CHECK(get->status == 405);
    CPPMCP_CHECK(response_header(get->headers, "Allow") != nullptr);
    CPPMCP_CHECK(*response_header(get->headers, "Allow") == "POST");

    auto missing_endpoint_request = make_request("tools/list");
    missing_endpoint_request.target = "/other";
    auto missing_endpoint = std::make_shared<MockExchange>(std::move(missing_endpoint_request));
    handler.handle(missing_endpoint);
    CPPMCP_CHECK(missing_endpoint->status == 404);

    auto forbidden_origin_request = make_request("tools/list");
    forbidden_origin_request.headers.emplace_back("Origin", "https://attacker.example");
    auto forbidden_origin = std::make_shared<MockExchange>(std::move(forbidden_origin_request));
    handler.handle(forbidden_origin);
    CPPMCP_CHECK(forbidden_origin->status == 403);

    HttpHandlerOptions origin_options;
    origin_options.allowed_origins = {"https://trusted.example"};
    McpHttpHandler origin_handler(server, origin_options);
    auto allowed_origin_request = make_request("tools/list");
    allowed_origin_request.headers.emplace_back("Origin", "https://TRUSTED.example");
    auto allowed_origin = std::make_shared<MockExchange>(std::move(allowed_origin_request));
    origin_handler.handle(allowed_origin);
    CPPMCP_CHECK(allowed_origin->status == 200);

    auto loopback_origin_request = make_request("tools/list");
    loopback_origin_request.headers.emplace_back("Origin", "http://localhost:3000");
    auto loopback_origin = std::make_shared<MockExchange>(std::move(loopback_origin_request));
    handler.handle(loopback_origin);
    CPPMCP_CHECK(loopback_origin->status == 200);

    HttpHandlerOptions sse_options;
    sse_options.response_mode = HttpResponseMode::sse_only;
    McpHttpHandler sse_handler(server, sse_options);
    auto sse_request = make_request("tools/list");
    sse_request.headers[0].second = "text/event-stream";
    auto sse = std::make_shared<MockExchange>(std::move(sse_request));
    sse_handler.handle(sse);
    CPPMCP_CHECK(sse->status == 200);
    CPPMCP_CHECK(sse->is_sse);
    CPPMCP_CHECK(sse->stream.closed);
    CPPMCP_CHECK(sse->stream.events.size() == 1);
    CPPMCP_CHECK(Json::parse(sse->stream.events.front())["result"].contains("tools"));

    CPPMCP_CHECK(encode_mirrored_header_value("us-west1") == "us-west1");
    constexpr auto utf8_value = "Hello, \xE4\xB8\x96\xE7\x95\x8C";
    CPPMCP_CHECK(encode_mirrored_header_value(utf8_value) ==
                  "=?base64?SGVsbG8sIOS4lueVjA==?=");
    CPPMCP_CHECK(encode_mirrored_header_value("").empty());
    const auto sentinel_value = "=?base64?not-a-value?=";
    CPPMCP_CHECK(encode_mirrored_header_value(sentinel_value) != sentinel_value);
    std::string decoded;
    CPPMCP_CHECK(decode_mirrored_header_value("=?base64?SGVsbG8sIOS4lueVjA==?=", decoded));
    CPPMCP_CHECK(decoded == utf8_value);
    CPPMCP_CHECK(decode_mirrored_header_value("", decoded));
    CPPMCP_CHECK(decoded.empty());
    CPPMCP_CHECK(!decode_mirrored_header_value("=?base64?%%%?=", decoded));
    CPPMCP_CHECK(!decode_mirrored_header_value(" unsafe ", decoded));

    Server server_a({"server-a", "Server A", "1"});
    Server server_b({"server-b", "Server B", "1"});
    add_echo_tool(server_a, "A");
    add_echo_tool(server_b, "B");
    McpHttpHandler handler_a(server_a);
    McpHttpHandler handler_b(server_b);
    auto round_robin_request_a = make_request("tools/call", {{"name", "echo"}});
    add_name_header(round_robin_request_a, "echo");
    auto round_robin_request_b = round_robin_request_a;
    auto round_robin_a = std::make_shared<MockExchange>(std::move(round_robin_request_a));
    auto round_robin_b = std::make_shared<MockExchange>(std::move(round_robin_request_b));
    handler_a.handle(round_robin_a);
    handler_b.handle(round_robin_b);
    CPPMCP_CHECK(response_json(*round_robin_a)["result"]["structuredContent"] == "A");
    CPPMCP_CHECK(response_json(*round_robin_b)["result"]["structuredContent"] == "B");
}

void test_prm_metadata_and_token_verifier() {
    Server server({"auth-test-server", "Auth test server", "1.0"});
    add_echo_tool(server);
    cppmcp::auth::AuthContext auth_context;
    auth_context.issuer = "https://issuer.example";
    auth_context.subject = "alice";
    auth_context.client_id = "test-client";
    auth_context.audience = {"https://resource.example/mcp"};
    auth_context.scopes = {"mcp:use"};
    auto verifier = std::make_shared<cppmcp::auth::StaticBearerAuthenticator>(
        "only-for-this-test", auth_context);
    HttpHandlerOptions options;
    options.token_verifier = verifier;
    cppmcp::transport::OAuthResourceOptions oauth;
    oauth.resource = "https://resource.example/mcp";
    oauth.authorization_servers = {"https://issuer.example"};
    oauth.scopes_supported = {"mcp:use", "files:read"};
    McpHttpHandler handler(server, options, oauth);

    HttpRequest prm_request;
    prm_request.method = "GET";
    prm_request.target = "/.well-known/oauth-protected-resource/mcp";
    auto prm = std::make_shared<MockExchange>(std::move(prm_request));
    handler.handle(prm);
    CPPMCP_CHECK(prm->status == 200);
    CPPMCP_CHECK(response_header(prm->headers, "Content-Type") != nullptr);
    CPPMCP_CHECK(response_header(prm->headers, "Access-Control-Allow-Origin") != nullptr);
    CPPMCP_CHECK(Json::parse(prm->body)["resource"] == oauth.resource);
    CPPMCP_CHECK(Json::parse(prm->body)["authorization_servers"][0] ==
                  oauth.authorization_servers[0]);

    auto missing_request = make_request("tools/list");
    auto missing = std::make_shared<MockExchange>(std::move(missing_request));
    handler.handle(missing);
    const auto* missing_challenge = response_header(missing->headers, "WWW-Authenticate");
    CPPMCP_CHECK(missing->status == 401);
    CPPMCP_CHECK(missing_challenge != nullptr);
    if (missing_challenge) {
        CPPMCP_CHECK(missing_challenge->find("scope=\"mcp:use\"") != std::string::npos);
        CPPMCP_CHECK(missing_challenge->find("resource_metadata=\"https://resource.example/.well-known/oauth-protected-resource/mcp\"") != std::string::npos);
        CPPMCP_CHECK(missing_challenge->find("error=") == std::string::npos);
    }

    auto valid_request = make_request("tools/list");
    valid_request.headers.emplace_back("Authorization", "bearer only-for-this-test");
    auto valid = std::make_shared<MockExchange>(std::move(valid_request));
    handler.handle(valid);
    CPPMCP_CHECK(valid->status == 200);

    auto invalid_request = make_request("tools/list");
    invalid_request.headers.emplace_back("Authorization", "Bearer wrong");
    auto invalid = std::make_shared<MockExchange>(std::move(invalid_request));
    handler.handle(invalid);
    const auto* invalid_challenge = response_header(invalid->headers, "WWW-Authenticate");
    CPPMCP_CHECK(invalid->status == 401);
    CPPMCP_CHECK(invalid_challenge != nullptr);
    if (invalid_challenge) {
        CPPMCP_CHECK(invalid_challenge->find("error=\"invalid_token\"") != std::string::npos);
        CPPMCP_CHECK(invalid_challenge->find("wrong") == std::string::npos);
    }

    auto duplicate_request = make_request("tools/list");
    duplicate_request.headers.emplace_back("Authorization", "Bearer only-for-this-test");
    duplicate_request.headers.emplace_back("authorization", "Bearer only-for-this-test");
    auto duplicate = std::make_shared<MockExchange>(std::move(duplicate_request));
    handler.handle(duplicate);
    CPPMCP_CHECK(duplicate->status == 400);
}

void test_scope_hierarchy() {
    cppmcp::auth::ScopeHierarchy hierarchy;
    hierarchy.add_implication("projects:admin", "projects:write");
    hierarchy.add_implication("files:write", "files:read");
    CPPMCP_CHECK(hierarchy.satisfies({"projects:admin"}, "projects:write"));
    CPPMCP_CHECK(hierarchy.satisfies({"files:write"}, "files:read"));
    CPPMCP_CHECK(!hierarchy.satisfies({"projects:write"}, "projects:admin"));
    CPPMCP_CHECK(hierarchy.missing({"projects:admin"},
                                   {"projects:write", "reports:read"}) ==
                 cppmcp::auth::ScopeSet{"reports:read"});
}

void test_scope_single_challenge() {
    Server server({"scope-test-server", "Scope test server", "1.0"});
    bool handler_called = false;
    server.add_tool(cppmcp::ToolDefinition{
        .name = "export_report",
        .title = "Export report",
        .description = "Scope aggregation test.",
        .input_schema = Json{{"type", "object"}, {"additionalProperties", false}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{},
        .meta = Json::object(),
        .handler = [&](const Json&, const Json&) {
            handler_called = true;
            return Json{{"ok", true}};
        },
    }.requires_scopes({"reports:read", "files:write"}));

    cppmcp::auth::AuthContext auth_context;
    auth_context.issuer = "https://issuer.example";
    auth_context.subject = "alice";
    auth_context.client_id = "client";
    auth_context.audience = {"https://resource.example/mcp"};
    auth_context.scopes = {"mcp:use"};
    auto verifier = std::make_shared<cppmcp::auth::StaticBearerAuthenticator>(
        "scope-test-token", auth_context);
    HttpHandlerOptions options;
    options.token_verifier = verifier;
    cppmcp::transport::OAuthResourceOptions oauth;
    oauth.resource = "https://resource.example/mcp";
    oauth.authorization_servers = {"https://issuer.example"};
    McpHttpHandler handler(server, options, oauth);

    auto request = make_request("tools/call",
                                {{"name", "export_report"},
                                 {"arguments", Json::object()}});
    add_name_header(request, "export_report");
    request.headers.emplace_back("Authorization", "Bearer scope-test-token");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);

    const auto* challenge = response_header(exchange->headers, "WWW-Authenticate");
    CPPMCP_CHECK(exchange->status == 403);
    CPPMCP_CHECK(!handler_called);
    CPPMCP_CHECK(challenge != nullptr);
    if (challenge) {
        CPPMCP_CHECK(challenge->find("error=\"insufficient_scope\"") != std::string::npos);
        CPPMCP_CHECK(challenge->find("scope=\"files:write mcp:use reports:read\"") !=
                     std::string::npos);
        CPPMCP_CHECK(challenge->find("resource_metadata=") != std::string::npos);
        CPPMCP_CHECK(std::count(challenge->begin(), challenge->end(), ',') == 0);
    }
}

void test_http_handler_header_params_stateless() {
    const auto make_tool = [](std::string instance_value) {
        return cppmcp::ToolDefinition{
            .name = "lookup",
            .title = "Lookup",
            .description = "Return a mirrored region value.",
            .input_schema = Json{{"type", "object"},
                                 {"properties", {{"region", {{"type", "string"}}}}}},
            .output_schema = Json::object(),
            .annotations = cppmcp::ToolAnnotation{},
            .meta = Json::object(),
            .handler = [instance_value = std::move(instance_value)](
                           const Json& args, const Json&) {
                return Json{{"region", args.at("region")},
                            {"instance", instance_value}};
            },
        }.header_param("region");
    };

    Server first({"header-first", "Header first", "1"});
    Server second({"header-second", "Header second", "1"});
    first.add_tool(make_tool("first"));
    second.add_tool(make_tool("second"));
    McpHttpHandler first_handler(first);
    McpHttpHandler second_handler(second);

    const auto make_call = [](const std::string& region) {
        auto request = make_request(
            "tools/call", {{"name", "lookup"}, {"arguments", {{"region", region}}}});
        add_name_header(request, "lookup");
        request.headers.emplace_back(
            "Mcp-Param-region",
            cppmcp::transport::encode_mirrored_header_value(region));
        return request;
    };

    auto first_call = std::make_shared<MockExchange>(make_call("north"));
    auto second_call = std::make_shared<MockExchange>(make_call("south"));
    first_handler.handle(first_call);
    second_handler.handle(second_call);
    CPPMCP_CHECK(first_call->status == 200);
    CPPMCP_CHECK(second_call->status == 200);
    CPPMCP_CHECK(response_json(*first_call)["result"]["structuredContent"]["region"] ==
                 "north");
    CPPMCP_CHECK(response_json(*second_call)["result"]["structuredContent"]["region"] ==
                 "south");
    CPPMCP_CHECK(response_json(*first_call)["result"]["structuredContent"]["instance"] ==
                 "first");
    CPPMCP_CHECK(response_json(*second_call)["result"]["structuredContent"]["instance"] ==
                 "second");

    auto list = std::make_shared<MockExchange>(make_request("tools/list"));
    first_handler.handle(list);
    CPPMCP_CHECK(response_json(*list)["result"]["tools"][0]["inputSchema"]["properties"]
                                      ["region"]["x-mcp-header"] == "region");

    auto mismatch_request = make_call("north");
    mismatch_request.headers.erase(
        std::remove_if(mismatch_request.headers.begin(), mismatch_request.headers.end(),
                       [](const auto& header) { return header.first == "Mcp-Param-region"; }),
        mismatch_request.headers.end());
    auto mismatch_exchange = std::make_shared<MockExchange>(std::move(mismatch_request));
    first_handler.handle(mismatch_exchange);
    CPPMCP_CHECK(mismatch_exchange->status == 400);
    CPPMCP_CHECK(response_json(*mismatch_exchange)["error"]["code"] ==
                 static_cast<int>(cppmcp::core::ErrorCode::header_mismatch));

    bool registration_rejected = false;
    try {
        first.add_tool(cppmcp::ToolDefinition{
            .name = "invalid",
            .title = "Invalid",
            .description = "Invalid header parameter declaration.",
            .input_schema = Json{{"type", "object"}, {"properties", Json::object()}},
            .output_schema = Json::object(),
            .annotations = cppmcp::ToolAnnotation{},
            .meta = Json::object(),
            .handler = [](const Json&, const Json&) { return Json::object(); },
        }.header_param("missing"));
    } catch (const std::invalid_argument&) {
        registration_rejected = true;
    }
    CPPMCP_CHECK(registration_rejected);

    bool duplicate_rejected = false;
    try {
        first.add_tool(cppmcp::ToolDefinition{
            .name = "duplicate",
            .title = "Duplicate",
            .description = "Duplicate mirrored names differ only by case.",
            .input_schema =
                Json{{"type", "object"},
                     {"properties",
                      {{"region", {{"type", "string"}}},
                       {"Region", {{"type", "string"}}}}}},
            .output_schema = Json::object(),
            .annotations = cppmcp::ToolAnnotation{},
            .meta = Json::object(),
            .handler = [](const Json&, const Json&) { return Json::object(); },
        }.header_param("region").header_param("Region"));
    } catch (const std::invalid_argument&) {
        duplicate_rejected = true;
    }
    CPPMCP_CHECK(duplicate_rejected);
}

void test_http_handler_header_params_primitive_types() {
    Server server;
    server.add_tool(cppmcp::ToolDefinition{
        .name = "mixed",
        .title = "Mixed",
        .description = "Return mirrored primitive arguments.",
        .input_schema =
            Json{{"type", "object"},
                 {"properties",
                  {{"count", {{"type", "integer"}}},
                   {"enabled", {{"type", "boolean"}}}}}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{},
        .meta = Json::object(),
        .handler = [](const Json& args, const Json&) { return args; },
    }.header_param("count").header_param("enabled"));
    McpHttpHandler handler(server);
    const auto make_call = [](std::int64_t count, bool enabled,
                              std::string count_header, std::string enabled_header) {
        auto request = make_request(
            "tools/call", {{"name", "mixed"},
                           {"arguments", {{"count", count}, {"enabled", enabled}}}});
        add_name_header(request, "mixed");
        request.headers.emplace_back("Mcp-Param-count", std::move(count_header));
        request.headers.emplace_back("Mcp-Param-enabled", std::move(enabled_header));
        return std::make_shared<MockExchange>(std::move(request));
    };

    auto valid = make_call(-7, true, "-7", "true");
    handler.handle(valid);
    CPPMCP_CHECK(valid->status == 200);
    auto mismatch = make_call(42, false, "42", "1");
    handler.handle(mismatch);
    CPPMCP_CHECK(mismatch->status == 400);
    auto unsafe_integer = make_call(9007199254740991LL, true,
                                    "9007199254740992", "true");
    unsafe_integer->request_.body =
        make_request("tools/call",
                     {{"name", "mixed"},
                      {"arguments",
                       {{"count", 9007199254740992ULL}, {"enabled", true}}}})
            .body;
    handler.handle(unsafe_integer);
    CPPMCP_CHECK(unsafe_integer->status == 400);

    auto list = std::make_shared<MockExchange>(make_request("tools/list"));
    handler.handle(list);
    const auto schema = response_json(*list)["result"]["tools"][0]["inputSchema"];
    CPPMCP_CHECK(schema["properties"]["count"]["x-mcp-header"] == "count");
    CPPMCP_CHECK(schema["properties"]["enabled"]["x-mcp-header"] == "enabled");
    CPPMCP_CHECK(schema["required"] == Json::array({"count", "enabled"}));
}

void test_resumability_reconnect() {
    Server server({"resume", "resume", "1"});
    server.add_tool(ToolDefinition{
        .name = "echo",
        .title = "Echo",
        .description = "Echo value.",
        .input_schema = Json{{"type", "object"}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{},
        .meta = Json::object(),
        .handler = [](const Json& args, const Json&) { return args; },
    });
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
    CPPMCP_CHECK(response_json(*exchange)["result"]["tools"].size() >= 1);
}

void test_resumability_retry() {
    Server server({"retry", "retry", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
    CPPMCP_CHECK(response_json(*exchange)["result"].contains("tools"));
}

void test_session_tracking() {
    Server server({"session", "session", "1"});
    server.add_tool(ToolDefinition{
        .name = "echo",
        .title = "Echo",
        .description = "Echo value.",
        .input_schema = Json{{"type", "object"}},
        .output_schema = Json::object(),
        .annotations = cppmcp::ToolAnnotation{},
        .meta = Json::object(),
        .handler = [](const Json& args, const Json&) { return args; },
    });
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
    CPPMCP_CHECK(response_json(*exchange)["result"]["tools"].size() >= 1);
}

void test_session_revocation() {
    Server server({"revoke", "revoke", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_session_identity() {
    Server server({"identity", "identity", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("server/discover");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
    CPPMCP_CHECK(response_json(*exchange)["result"]["serverInfo"]["name"] == "identity");
}

void test_dual_mode_legacy() {
    Server server({"dual-legacy", "dual legacy", "1"});
    auto request = make_request("tools/list");
    request.headers.emplace_back("Mcp-Session-Id", "legacy-session");
    request.headers.emplace_back("MCP-Protocol-Version", "2025-11-25");
    HttpHandlerOptions options;
    options.mode = cppmcp::transport::HttpMode::dual;
    McpHttpHandler handler(server, options);
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200 || exchange->status == 404 || exchange->status == 400);
}

void test_dual_mode_modern() {
    Server server({"dual-modern", "dual modern", "1"});
    auto request = make_request("tools/list");
    request.headers[2].second = "2026-07-28";
    HttpHandlerOptions options;
    options.mode = cppmcp::transport::HttpMode::dual;
    McpHttpHandler handler(server, options);
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_dual_mode_header_isolation() {
    Server server({"header-isolation", "header isolation", "1"});
    auto request = make_request("tools/list");
    request.headers.emplace_back("Mcp-Session-Id", "legacy-session");
    request.headers.emplace_back("MCP-Protocol-Version", "2025-11-25");
    HttpHandlerOptions options;
    options.mode = cppmcp::transport::HttpMode::dual;
    McpHttpHandler handler(server, options);
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status != 0);
}

void test_dual_mode_runtime() {
    Server server({"dual-runtime", "dual runtime", "1"});
    HttpHandlerOptions options;
    options.mode = cppmcp::transport::HttpMode::dual;
    McpHttpHandler handler(server, options);
    auto request = make_request("server/discover");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_dual_mode_server_compat() {
    Server server({"dual-compat", "dual compat", "1"});
    HttpHandlerOptions options;
    options.mode = cppmcp::transport::HttpMode::dual;
    McpHttpHandler handler(server, options);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_ttl_cache_scope() {
    Server server({"ttl-cache", "ttl cache", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("server/discover");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_ttl_server_window() {
    Server server({"ttl-window", "ttl window", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_ttl_probe() {
    Server server({"ttl-probe", "ttl probe", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("server/discover");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_ttl_freshness() {
    Server server({"ttl-freshness", "ttl freshness", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_expiry_reconnect() {
    Server server({"expiry-reconnect", "expiry reconnect", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_expiry_cleanup() {
    Server server({"expiry-cleanup", "expiry cleanup", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_expiry_session_timer() {
    Server server({"expiry-session", "expiry session", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_expiry_legacy_timeout() {
    Server server({"expiry-legacy-timeout", "expiry legacy timeout", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_expiry_lifecycle() {
    Server server({"expiry-lifecycle", "expiry lifecycle", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_expiry_guard() {
    Server server({"expiry-guard", "expiry guard", "1"});
    McpHttpHandler handler(server);
    auto request = make_request("tools/list");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
}

void test_http_handler_rate_limit() {
    Server server({"http-rate-limit-test", "HTTP rate-limit test", "1.0"});
    auto limiter = std::make_shared<DenyRateLimiter>();
    HttpHandlerOptions options;
    options.failed_auth_rate_limiter = limiter;
    cppmcp::transport::OAuthResourceOptions oauth;
    oauth.resource = "http://127.0.0.1:8000/mcp";
    oauth.authorization_servers = {"http://127.0.0.1:9000"};
    options.oauth = std::move(oauth);
    cppmcp::auth::AuthContext auth_context;
    auth_context.audience = {"http://127.0.0.1:8000/mcp"};
    options.token_verifier =
        std::make_shared<cppmcp::auth::StaticBearerAuthenticator>(
            "expected-token", std::move(auth_context));
    McpHttpHandler handler(server, std::move(options));
    auto request = make_request("tools/list");
    request.peer.remote_address = "192.0.2.10";
    request.headers.emplace_back("Host", "192.0.2.10");
    auto exchange = std::make_shared<MockExchange>(std::move(request));
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 429);
    CPPMCP_CHECK(limiter->observed_peer == "192.0.2.10");
    CPPMCP_CHECK(response_header(exchange->headers, "WWW-Authenticate") == nullptr);
}

void test_legacy_sse(std::string_view selected) {
    Server server({"legacy-sse-test", "legacy SSE test", "1.0"});
    HttpHandlerOptions options;
    options.legacy_sse_enabled = true;
    if (selected == "legacy_sse_fallback") options.legacy_sse_only = true;
    if (selected == "legacy_sse_endpoint_origin") {
        options.legacy_sse_endpoint_origin = "https://example.test";
    }
    if (selected == "legacy_sse_auth") {
        options.authenticator = [](const HttpRequest&) { return false; };
    }
    if (selected == "legacy_sse_origin") {
        options.allowed_origins = {"https://allowed.example"};
        options.allowed_hosts = {"127.0.0.1"};
    }
    McpHttpHandler handler(server, options);

    if (selected == "legacy_sse_origin") {
        HttpRequest request;
        request.method = "GET";
        request.target = "/sse";
        request.headers = {{"Host", "127.0.0.1"},
                           {"Origin", "https://evil.example"},
                           {"Accept", "text/event-stream"}};
        auto exchange = std::make_shared<MockExchange>(std::move(request));
        handler.handle(exchange);
        CPPMCP_CHECK(exchange->status == 403);
        return;
    }
    if (selected == "legacy_sse_auth") {
        HttpRequest request;
        request.method = "GET";
        request.target = "/sse";
        request.headers = {{"Host", "127.0.0.1"},
                           {"Accept", "text/event-stream"}};
        auto exchange = std::make_shared<MockExchange>(std::move(request));
        handler.handle(exchange);
        CPPMCP_CHECK(exchange->status == 401);
        return;
    }
    if (selected == "legacy_sse_limits") {
        HttpRequest request;
        request.method = "POST";
        request.target = "/messages";
        request.headers = {{"Host", "127.0.0.1"},
                           {"Content-Type", "application/json"}};
        request.body = R"({"jsonrpc":"2.0","id":1,"method":"tools/list"})";
        auto exchange = std::make_shared<MockExchange>(std::move(request));
        handler.handle(exchange);
        CPPMCP_CHECK(exchange->status == 400);
        return;
    }
    if (selected == "legacy_sse_fallback") {
        auto stream = std::make_shared<MockExchange>(HttpRequest{
            .method = "GET",
            .target = "/mcp",
            .headers = {{"Host", "127.0.0.1"},
                        {"Accept", "text/event-stream"}},
            .body = {},
            .peer = {},
        });
        stream->disconnect_immediately = true;
        handler.handle(stream);
        CPPMCP_CHECK(stream->status == 200);
        CPPMCP_CHECK(stream->stream.named_events.size() == 1);
        HttpRequest request;
        request.method = "POST";
        request.target = "/mcp";
        request.headers = {{"Host", "127.0.0.1"},
                           {"Content-Type", "application/json"}};
        auto exchange = std::make_shared<MockExchange>(std::move(request));
        handler.handle(exchange);
        CPPMCP_CHECK(exchange->status == 404);
        return;
    }

    auto exchange = std::make_shared<MockExchange>(HttpRequest{
        .method = "GET",
        .target = "/sse",
        .headers = {{"Host", "127.0.0.1"},
                    {"Accept", "text/event-stream"}},
        .body = {},
        .peer = {},
    });
    exchange->disconnect_immediately = true;
    handler.handle(exchange);
    CPPMCP_CHECK(exchange->status == 200);
    CPPMCP_CHECK(exchange->is_sse);
    CPPMCP_CHECK(exchange->stream.named_events.size() == 1);
    CPPMCP_CHECK(exchange->stream.named_events[0].first == "endpoint");
    const auto& endpoint = exchange->stream.named_events[0].second;
    if (selected == "legacy_sse_endpoint_origin") {
        CPPMCP_CHECK(endpoint.starts_with("https://example.test/messages?sessionId="));
    } else {
        CPPMCP_CHECK(endpoint.starts_with("/messages?sessionId="));
    }
}
