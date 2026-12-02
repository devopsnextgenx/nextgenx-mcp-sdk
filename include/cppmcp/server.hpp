// SPDX-License-Identifier: MIT
#pragma once

#include <atomic>
#include <chrono>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <stop_token>
#include <string>
#include <thread>
#include <vector>
#include <set>

#include <nlohmann/json.hpp>

#include "cppmcp/auth/auth_context.hpp"
#include "cppmcp/auth/scope_authorization.hpp"
#include "cppmcp/core/json_rpc.hpp"
#include "cppmcp/core/json_schema.hpp"
#include "cppmcp/core/meta.hpp"
#include "cppmcp/core/limits.hpp"
#include "cppmcp/core/observability.hpp"
#include "cppmcp/core/request_state.hpp"
#include "cppmcp/core/version.hpp"
#include "cppmcp/sampling.hpp"
#include "cppmcp/server/tasks.hpp"
#include "cppmcp/transport/http_server.hpp"

namespace cppmcp {

class AppBuilder;

namespace transport {
struct HttpOptions;
class McpHttpHandler;
class SubscriptionRegistry;
}  // namespace transport

namespace examples {
class FeatureRegistry;
class PromptBuilder;
class ResourceBuilder;
class ResourceTemplateBuilder;
}  // namespace examples

struct ServerInfo {
    std::string name;
    std::string title;
    std::string version;
};

class IRequestStateSubjectProvider {
public:
    virtual ~IRequestStateSubjectProvider() = default;
    virtual std::string subject(const core::Request& request) const = 0;
};

struct ServerOptions {
    ServerLimits limits;
    core::SchemaValidationLimits schema_limits;
    std::vector<core::RequestStateKey> request_state_keys;
    std::chrono::seconds request_state_ttl{600};
    std::size_t max_request_state_bytes = 8192;
    std::size_t max_mrtr_rounds = 10;
    std::shared_ptr<ITaskStore> task_store = std::make_shared<InMemoryTaskStore>();
    std::chrono::milliseconds task_ttl{60000};
    std::size_t task_max_per_principal = 16;
    std::size_t task_max_global = 1024;
    std::size_t task_max_result_bytes = 1024 * 1024;
    std::size_t task_max_status_message_bytes = 1024;
    std::chrono::milliseconds task_poll_interval{250};
    std::size_t max_sampling_tool_iterations = 8;
    std::shared_ptr<const core::IRequestStateCodec> request_state_codec;
    std::shared_ptr<const IRequestStateSubjectProvider> subject_provider;
    enum class AppsListing { always, supported_only };
    AppsListing apps_listing = AppsListing::always;
    bool apps_emit_flat_alias = false;
};

struct ToolAnnotation {
    bool read_only_hint = false;
    bool destructive_hint = false;
    bool idempotent_hint = true;
    bool open_world_hint = false;
};

struct HeaderParamDefinition {
    std::string name;
    bool required = true;
    std::string type = "string";
};

struct InputRequired {
    nlohmann::json input_requests = nlohmann::json::object();
    nlohmann::json private_state = nlohmann::json::object();

    nlohmann::json to_json() const {
        return {{"resultType", "input_required"},
                {"inputRequests", input_requests},
                {"privateState", private_state}};
    }
};

struct PromptResult {
    nlohmann::json payload = nlohmann::json::object();
};

struct ReadResult {
    nlohmann::json payload = nlohmann::json::object();
};

struct ToolResult {
    nlohmann::json payload;
    bool is_error = false;

    static ToolResult text(std::string text) {
        return ToolResult{nlohmann::json{{"content", nlohmann::json::array(
                                                      {{{"type", "text"},
                                                        {"text", std::move(text)}}})}},
                          false};
    }
    static ToolResult structured(nlohmann::json value, bool also_text = true) {
        auto payload = nlohmann::json::object();
        if (also_text) {
            payload["content"] = nlohmann::json::array(
                {{{"type", "text"}, {"text", value.dump()}}});
        } else {
            payload["content"] = nlohmann::json::array();
        }
        payload["structuredContent"] = std::move(value);
        return ToolResult{std::move(payload), false};
    }
    static ToolResult error_text(std::string error) {
        return ToolResult{nlohmann::json{{"content", nlohmann::json::array(
                                                      {{{"type", "text"},
                                                        {"text", std::move(error)}}})}},
                          true};
    }
    static InputRequired input_required(nlohmann::json input_requests,
                                       nlohmann::json private_state = nlohmann::json::object()) {
        return {std::move(input_requests), std::move(private_state)};
    }
};

using ToolHandlerResult = std::variant<nlohmann::json, ToolResult, InputRequired>;
class ToolContext;

class ToolBuilder;

struct ToolDefinition {
    std::string name;
    std::string title;
    std::string description;
    nlohmann::json input_schema = nlohmann::json::object({{"type", "object"}});
    nlohmann::json output_schema = nlohmann::json::object();
    ToolAnnotation annotations;
    nlohmann::json meta = nlohmann::json::object();
    auth::ScopeSet required_scopes{};
    auth::DynamicScopeRequirements dynamic_scope_requirements{};
    ToolTaskMode task_mode = ToolTaskMode::never;
    std::function<ToolHandlerResult(const nlohmann::json&, const nlohmann::json&)> handler;

    ToolBuilder header_param(std::string name, bool required = true) &;
    ToolBuilder header_param(std::string name, bool required = true) &&;
    ToolBuilder requires_scopes(auth::ScopeSet scopes) &;
    ToolBuilder requires_scopes(auth::ScopeSet scopes) &&;
    ToolBuilder requires_scopes(auth::DynamicScopeRequirements requirements) &;
    ToolBuilder requires_scopes(auth::DynamicScopeRequirements requirements) &&;
};

class ToolBuilder {
public:
    explicit ToolBuilder(ToolDefinition tool);

    ToolBuilder& header_param(std::string name, bool required = true);
    ToolBuilder& requires_scopes(auth::ScopeSet scopes);
    ToolBuilder& requires_scopes(auth::DynamicScopeRequirements requirements);
    ToolBuilder& ui(std::string resource_uri);
    ToolBuilder& visibility(std::vector<std::string> values);
    ToolBuilder& task_mode(ToolTaskMode mode);

private:
    void validate_and_annotate();

    ToolDefinition tool_;
    std::vector<HeaderParamDefinition> header_params_;

    friend class Server;
};

class ToolContext {
public:
    ToolContext() = default;
    ToolContext(std::stop_token cancellation,
                std::function<void(nlohmann::json)> emitter,
                const nlohmann::json& request_params = nlohmann::json::object(),
                std::chrono::milliseconds minimum_notification_interval =
                    std::chrono::milliseconds(0),
                std::size_t maximum_notifications = 100,
                nlohmann::json client_capabilities = nlohmann::json::object());

    void emit(nlohmann::json event) const;
    void report_progress(double progress, std::optional<double> total = std::nullopt,
                         std::optional<std::string> message = std::nullopt) const;
    [[deprecated("MCP logging is deprecated in protocol 2026-07-28; use stderr or OpenTelemetry")]]
    void log(std::string_view level, std::string logger_name,
             nlohmann::json data) const;
    void set_log_level(std::string level);
    void finish() noexcept;
    [[nodiscard]] const nlohmann::json& input_responses() const noexcept;
    void set_input_responses(nlohmann::json responses);
    [[nodiscard]] const std::string& request_state() const noexcept;
    void set_request_state(std::string state);
    [[nodiscard]] const nlohmann::json& state() const noexcept;
    void set_state(nlohmann::json state);
    [[nodiscard]] const nlohmann::json& client_capabilities() const noexcept;
    void set_client_capabilities(nlohmann::json capabilities);
    [[nodiscard]] bool client_supports_ui() const noexcept;
    void set_input_request_handler(std::function<nlohmann::json(const nlohmann::json&)> handler);
    nlohmann::json request_input(const nlohmann::json& request) const;
    bool can_request_input() const noexcept;
    void set_request_subject(std::string subject);
    const std::string& request_subject() const noexcept;
    void set_auth_context(auth::AuthContext context);
    [[nodiscard]] const auth::AuthContext* auth() const noexcept;
    bool cancelled() const noexcept;
    std::stop_token cancellation_token() const noexcept;
    void update_status(std::string message) const;
    void progress(double value, std::optional<double> total = std::nullopt,
                  std::optional<std::string> message = std::nullopt) const;
    void run_as_task() noexcept;
    [[nodiscard]] bool requested_task() const noexcept;
    [[nodiscard]] bool is_task() const noexcept;
    [[nodiscard]] bool is_cancelled() const noexcept;
    void complete(ToolResult result) const;
    void fail(nlohmann::json error) const;
    [[deprecated("Sampling is deprecated in protocol 2026-07-28")]]
    SamplingResult create_message(const SamplingRequest& request);
    [[deprecated("Roots are deprecated in protocol 2026-07-28")]]
    std::vector<Root> list_roots();

private:
    std::stop_token cancellation_;
    std::function<void(nlohmann::json)> emitter_;
    std::optional<nlohmann::json> progress_token_;
    std::optional<std::string> log_level_;
    std::chrono::milliseconds minimum_notification_interval_{0};
    std::size_t maximum_notifications_ = 100;
    mutable std::mutex emission_mutex_;
    mutable std::size_t notification_count_ = 0;
    mutable std::optional<double> last_progress_;
    mutable std::chrono::steady_clock::time_point last_notification_{};
    bool finished_ = false;
    nlohmann::json input_responses_ = nlohmann::json::object();
    nlohmann::json state_ = nlohmann::json::object();
    nlohmann::json internal_state_ = nlohmann::json::object();
    std::string request_state_;
    nlohmann::json client_capabilities_ = nlohmann::json::object();
    std::function<nlohmann::json(const nlohmann::json&)> input_request_handler_;
    std::string request_subject_ = "anonymous";
    std::optional<auth::AuthContext> auth_context_;
    std::function<void(std::string)> task_status_updater_;
    std::function<void(TaskStatus, nlohmann::json)> task_terminal_updater_;
    bool requested_task_ = false;
    bool running_as_task_ = false;
    bool modern_protocol_ = false;
    std::size_t sampling_request_index_ = 0;
    std::size_t roots_request_index_ = 0;
    std::size_t sampling_tool_iterations_ = 0;
    std::size_t max_sampling_tool_iterations_ = 8;

    friend class Server;
};

using TaskContext = ToolContext;

using ContextToolHandler = std::function<ToolHandlerResult(
    const nlohmann::json&, const nlohmann::json&, ToolContext&)>;
using RequestHandler =
    std::function<core::Message(const core::Request&, ToolContext&)>;

class Server {
public:
    explicit Server(ServerInfo info = {"cppmcp", "cppmcp", "0.1.0"},
                    core::SchemaValidationLimits schema_limits = {});
    Server(ServerInfo info, ServerOptions options);
    ~Server();

    void add_tool(ToolDefinition tool);
    void add_tool(ToolDefinition tool, ContextToolHandler context_handler);
    void add_tool(ToolBuilder tool);
    void add_tool(ToolBuilder tool, ContextToolHandler context_handler);
    examples::PromptBuilder prompt(std::string name);
    examples::ResourceBuilder resource(std::string uri);
    examples::ResourceTemplateBuilder resource_template(std::string uri_template);
    AppBuilder app(std::string uri);
    ToolBuilder app_tool(std::string name);
    examples::FeatureRegistry& features();
    void add_request_handler(std::string method, RequestHandler handler);
    void set_validate_output(bool enabled) noexcept;
    bool has_tool(const std::string& name) const;
    std::vector<ToolDefinition> tools() const;
    std::vector<HeaderParamDefinition> tool_header_params(const std::string& name) const;
    [[nodiscard]] auth::ScopeSet required_tool_scopes(
        std::string_view name, const auth::RequestView& request) const;
    [[nodiscard]] std::vector<std::pair<std::string, auth::ScopeSet>>
    tool_scope_requirements() const;

    nlohmann::json discover() const;
    core::Message handle_message(const core::Message& message, ToolContext* context = nullptr);
    core::Message handle_request(const core::Request& request, ToolContext* context = nullptr);
    core::Message handle_notification(const core::Notification& notification);

    void notify_tools_list_changed();
    void notify_prompts_list_changed();
    void notify_resources_list_changed();
    void notify_resource_updated(std::string uri);

    void run_http(const transport::HttpOptions& options);
    std::unique_ptr<transport::HttpServerHandle> start_http(const transport::HttpOptions& options);

private:
    struct CompiledToolSchemas {
        std::shared_ptr<const core::ICompiledSchema> input;
        std::shared_ptr<const core::ICompiledSchema> output;
    };

    CompiledToolSchemas compile_tool_schemas(const ToolDefinition& tool) const;
    core::Message handle_registered_request(const core::Request& request,
                                            ToolContext* context,
                                            const RequestHandler& handler);
    std::string request_protocol_version(const core::Json& params) const;
    std::string request_method_name(const core::Request& request) const;

    mutable std::mutex mutex_;
    ServerInfo info_;
    std::map<std::string, ToolDefinition> tools_;
    std::map<std::string, ContextToolHandler> context_handlers_;
    std::map<std::string, std::vector<HeaderParamDefinition>> header_params_;
    std::map<std::string, CompiledToolSchemas> compiled_tool_schemas_;
    std::map<std::string, RequestHandler> request_handlers_;
    std::shared_ptr<core::ISchemaValidator> schema_validator_;
    core::SchemaValidationLimits schema_limits_;
    std::atomic_bool validate_output_{true};
    std::optional<std::string> legacy_log_level_;
    std::atomic<std::shared_ptr<const core::IRequestStateCodec>> request_state_codec_;
    std::shared_ptr<const IRequestStateSubjectProvider> subject_provider_;
    std::size_t max_mrtr_rounds_ = 10;
    nlohmann::json legacy_client_capabilities_ = nlohmann::json::object();
    ServerOptions::AppsListing apps_listing_ = ServerOptions::AppsListing::always;
    bool apps_emit_flat_alias_ = false;
    std::shared_ptr<ITaskStore> task_store_ = std::make_shared<InMemoryTaskStore>();
    std::chrono::milliseconds task_ttl_{60000};
    std::size_t task_max_per_principal_ = 16;
    std::size_t task_max_global_ = 1024;
    std::size_t task_max_result_bytes_ = 1024 * 1024;
    std::size_t task_max_status_message_bytes_ = 1024;
    std::chrono::milliseconds task_poll_interval_{250};
    std::size_t max_sampling_tool_iterations_ = 8;
    struct TaskExecution;
    std::map<std::string, std::shared_ptr<TaskExecution>> task_executions_;
    std::vector<std::jthread> task_workers_;
    void execute_task(const std::shared_ptr<TaskExecution>& execution,
                      nlohmann::json input_responses = nlohmann::json::object());
    void notify_task_status_change(std::string_view task_id,
                                   std::string_view principal);
    std::set<std::string> app_resources_;
    std::shared_ptr<transport::SubscriptionRegistry> subscriptions_;
    std::shared_ptr<examples::FeatureRegistry> feature_registry_;

    friend class transport::McpHttpHandler;
    friend class AppBuilder;
};

}  // namespace cppmcp
