// SPDX-License-Identifier: MIT
#pragma once

#include <functional>
#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <deque>
#include <map>
#include <memory>
#include <optional>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "cppmcp/auth/auth_context.hpp"
#include "cppmcp/auth/scope_authorization.hpp"
#include "cppmcp/core/limits.hpp"
#include "cppmcp/core/observability.hpp"
#include "cppmcp/server.hpp"

namespace cppmcp::transport {

using Headers = std::vector<std::pair<std::string, std::string>>;

struct SseEvent {
    std::string event = "message";
    std::string data;
    std::string last_event_id;
    std::optional<std::chrono::milliseconds> retry;
};

class SseParser {
public:
    explicit SseParser(std::size_t max_event_bytes = 1024 * 1024);

    std::vector<SseEvent> feed(std::string_view bytes);
    void reset();

private:
    void consume_byte(char byte, std::vector<SseEvent>& events);
    void consume_line(std::vector<SseEvent>& events);

    std::size_t max_event_bytes_;
    std::size_t event_bytes_ = 0;
    std::string bom_prefix_;
    std::string line_;
    std::string data_;
    std::string event_type_;
    std::string last_event_id_;
    std::optional<std::chrono::milliseconds> retry_;
    bool bom_complete_ = false;
    bool skip_lf_ = false;
    bool has_data_ = false;
};

struct PeerInfo {
    std::string remote_address;
};

struct HttpRequest {
    std::string method;
    std::string target;
    Headers headers;
    std::string body;
    PeerInfo peer;
    std::string scheme = "http";
};

class SseStream {
public:
    virtual ~SseStream() = default;
    virtual void write_event(std::string_view data) = 0;
    virtual void write_named_event(std::string_view event, std::string_view data) {
        (void)event;
        write_event(data);
    }
    virtual void write_comment(std::string_view) {}
    virtual void close() = 0;
};

class IHttpExchange {
public:
    virtual ~IHttpExchange() = default;
    virtual const HttpRequest& request() const = 0;
    virtual void respond(int status, Headers headers, std::string body) = 0;
    virtual SseStream& begin_sse(int status, Headers headers) = 0;
    virtual void on_disconnect(std::function<void()> callback) = 0;
};

enum class HttpResponseMode {
    automatic,
    json_only,
    sse_only,
};

enum class HttpMode {
    modern,
    legacy,
    dual,
};

struct OAuthResourceOptions {
    std::string resource;
    std::vector<std::string> authorization_servers;
    std::vector<std::string> scopes_supported;
    std::string resource_name;
    std::string resource_documentation;
    std::vector<std::string> bearer_methods_supported{"header"};
    bool omit_resource_metadata_parameter = false;
    std::chrono::seconds jwks_min_refresh{10};
    bool filter_listings = false;
    auth::ScopeSet required_scopes{"mcp:use"};
    auth::ScopeHierarchy scope_hierarchy;
};

struct HttpHandlerOptions {
    std::string path = "/mcp";
    bool legacy_sse_enabled = false;
    bool legacy_sse_only = false;
    std::string legacy_sse_path = "/sse";
    std::string legacy_messages_path = "/messages";
    std::string legacy_sse_endpoint_origin;
    std::chrono::milliseconds legacy_sse_idle_timeout{300000};
    std::chrono::milliseconds legacy_sse_absolute_timeout{3600000};
    std::size_t legacy_sse_max_sessions = 128;
    std::size_t legacy_sse_outbound_queue_max_bytes = 1024 * 1024;
    std::size_t legacy_sse_max_message_bytes = 4 * 1024 * 1024;
    std::size_t legacy_sse_max_requests_per_second = 100;
    HttpMode mode = HttpMode::dual;
    HttpResponseMode response_mode = HttpResponseMode::automatic;
    std::chrono::milliseconds ping_interval{500};
    std::chrono::milliseconds notification_min_interval{0};
    std::size_t max_notifications_per_request = 100;
    std::chrono::milliseconds input_request_timeout{30000};
    std::vector<std::string> allowed_origins;
    std::vector<std::string> allowed_hosts;
    std::function<bool(const HttpRequest&)> authenticator;
    std::function<std::string(const HttpRequest&)> request_state_subject;
    std::shared_ptr<const auth::ITokenVerifier> token_verifier;
    std::shared_ptr<const auth::IRateLimiter> failed_auth_rate_limiter;
    std::optional<OAuthResourceOptions> oauth;
};

enum class TlsVersion {
    tls_1_2,
    tls_1_3,
};

struct HttpTlsOptions {
    std::string cert_chain_file;
    std::string private_key_file;
    TlsVersion min_version = TlsVersion::tls_1_2;
};

struct HttpOptions {
    ServerLimits limits;
    std::string bind_address = "127.0.0.1";
    unsigned short port = 8000;
    std::string bearer_token;
    std::string request_state_key;
    bool validate_output = true;
    bool allow_non_loopback = false;
    bool allow_insecure_remote = false;
    std::optional<HttpTlsOptions> tls;
    std::optional<OAuthResourceOptions> oauth;
    HttpMode mode = HttpMode::dual;
    HttpHandlerOptions handler;
    std::function<std::optional<std::string>(const HttpRequest&)> route;
    std::size_t max_header_bytes = 32 * 1024;
    std::size_t max_body_bytes = 16 * 1024 * 1024;
    std::size_t sse_queue_max_bytes = 1024 * 1024;
    std::chrono::milliseconds header_timeout{5000};
    std::chrono::milliseconds body_timeout{10000};
    std::chrono::milliseconds idle_timeout{30000};
    std::chrono::milliseconds sse_keep_alive_interval{15000};
    std::chrono::milliseconds notify_interval{0};
};

struct SubscriptionFilter {
    bool tools_list_changed = false;
    bool prompts_list_changed = false;
    bool resources_list_changed = false;
    std::vector<std::string> resource_subscriptions;
    std::vector<std::string> task_ids;
};

enum class SubscriptionReadStatus {
    event,
    timeout,
    disconnected,
    shutdown,
    overflow,
};

struct LegacyStreamToken {
    std::string session_id;
    std::uint64_t stream_id = 0;
};

class SubscriptionLimitError : public std::runtime_error {
public:
    using std::runtime_error::runtime_error;
};

class SubscriptionRegistry {
public:
    explicit SubscriptionRegistry(std::size_t global_limit = 1024,
                                  std::size_t per_peer_limit = 32,
                                  std::size_t queue_max_bytes = 1024 * 1024);
    ~SubscriptionRegistry();
    SubscriptionRegistry(const SubscriptionRegistry&) = delete;
    SubscriptionRegistry& operator=(const SubscriptionRegistry&) = delete;

    std::uint64_t subscribe(std::string peer, nlohmann::json subscription_id,
                            SubscriptionFilter filter);
    SubscriptionReadStatus next(std::uint64_t subscriber_id, nlohmann::json& event,
                                std::chrono::milliseconds timeout);
    void unsubscribe(std::uint64_t subscriber_id);
    void notify_tools_list_changed();
    void notify_prompts_list_changed();
    void notify_resources_list_changed();
    void notify_resource_updated(std::string_view uri);
    void notify_task_updated(const nlohmann::json& task);
    void register_legacy_session(std::string session_id, bool tools_list_changed,
                                 bool prompts_list_changed = false,
                                 bool resources_list_changed = false);
    bool subscribe_legacy_resource(std::string_view session_id, std::string uri, bool on);
    void remove_legacy_session(std::string_view session_id);
    [[nodiscard]] LegacyStreamToken open_legacy_stream(std::string_view session_id);
    SubscriptionReadStatus next_legacy_stream(const LegacyStreamToken& token,
                                              nlohmann::json& event,
                                              std::chrono::milliseconds timeout);
    void close_legacy_stream(const LegacyStreamToken& token);
    void close_all();
    [[nodiscard]] std::size_t size() const;

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};

class McpHttpHandler {
public:
    explicit McpHttpHandler(Server& server, HttpHandlerOptions options = {},
                            std::optional<OAuthResourceOptions> oauth = std::nullopt);

    void handle(const std::shared_ptr<IHttpExchange>& exchange) const;

private:
    Server& server_;
    HttpHandlerOptions options_;
    std::optional<OAuthResourceOptions> oauth_;
};

[[nodiscard]] std::string encode_mirrored_header_value(std::string_view value);
[[nodiscard]] bool decode_mirrored_header_value(std::string_view value, std::string& decoded);

}  // namespace cppmcp::transport
