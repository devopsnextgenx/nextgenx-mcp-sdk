// SPDX-License-Identifier: MIT
#include "cppmcp/server.hpp"
#include "cppmcp/apps/apps.hpp"
#include "cppmcp/server/apps.hpp"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <exception>
#include <array>
#include <set>
#include <stdexcept>
#include <string_view>

#include <openssl/rand.h>

#include "cppmcp/core/log.hpp"
#include "cppmcp/server/features.hpp"
#include "cppmcp/transport/http.hpp"

namespace cppmcp {
namespace {

bool valid_header_param_name(std::string_view name) {
    constexpr std::string_view punctuation = "!#$%&'*+-.^_`|~";
    return !name.empty() && std::all_of(name.begin(), name.end(), [&](unsigned char ch) {
        return (ch >= '0' && ch <= '9') || (ch >= 'A' && ch <= 'Z') ||
               (ch >= 'a' && ch <= 'z') ||
               punctuation.find(static_cast<char>(ch)) != std::string_view::npos;
    });
}

std::string lowercase_ascii(std::string_view value) {
    std::string result(value);
    std::transform(result.begin(), result.end(), result.begin(), [](unsigned char ch) {
        return static_cast<char>(std::tolower(ch));
    });
    return result;
}

int log_level_rank(std::string_view level) {
    constexpr std::array<std::pair<std::string_view, int>, 8> levels = {{
        {"emergency", 0}, {"alert", 1}, {"critical", 2}, {"error", 3},
        {"warning", 4}, {"notice", 5}, {"info", 6}, {"debug", 7},
    }};
    const auto match = std::find_if(levels.begin(), levels.end(), [&](const auto& entry) {
        return entry.first == level;
    });
    return match == levels.end() ? -1 : match->second;
}

nlohmann::json sanitize_log_value(const nlohmann::json& value) {
    if (value.is_object()) {
        auto sanitized = nlohmann::json::object();
        for (auto item = value.begin(); item != value.end(); ++item) {
            const auto key = lowercase_ascii(item.key());
            if (key.find("password") != std::string::npos ||
                key.find("secret") != std::string::npos ||
                key.find("token") != std::string::npos ||
                key.find("authorization") != std::string::npos ||
                key.find("api_key") != std::string::npos ||
                key.find("apikey") != std::string::npos) {
                sanitized[item.key()] = "[redacted]";
            } else {
                sanitized[item.key()] = sanitize_log_value(item.value());
            }
        }
        return sanitized;
    }
    if (value.is_array()) {
        auto sanitized = nlohmann::json::array();
        for (const auto& item : value) {
            sanitized.push_back(sanitize_log_value(item));
        }
        return sanitized;
    }
    if (value.is_string()) {
        const auto text = value.get<std::string>();
        if (text.find_first_of("\r\n") != std::string::npos ||
            (!text.empty() && text.front() == '/') || text.find(":\\") != std::string::npos) {
            return "[redacted]";
        }
    }
    return value;
}

std::string random_task_id() {
    std::array<unsigned char, 24> bytes{};
    if (RAND_bytes(bytes.data(), static_cast<int>(bytes.size())) != 1) {
        throw std::runtime_error("cryptographic task ID generation failed");
    }
    constexpr char digits[] = "0123456789abcdef";
    std::string value;
    value.reserve(bytes.size() * 2);
    for (const auto byte : bytes) {
        value.push_back(digits[byte >> 4]);
        value.push_back(digits[byte & 0x0f]);
    }
    return value;
}

struct PendingInputRequest {
    nlohmann::json requests;
};

struct MissingClientCapability {
    std::string capability;
};

void validate_sampling_request(const nlohmann::json& params) {
    if (!params.is_object() || !params.contains("messages") ||
        !params["messages"].is_array() || params["messages"].empty() ||
        !params.contains("maxTokens") || !params["maxTokens"].is_number_integer() ||
        params["maxTokens"].get<std::int64_t>() <= 0) {
        throw std::invalid_argument("Invalid sampling request");
    }
    if (params.contains("tools") && !params["tools"].is_array()) {
        throw std::invalid_argument("Sampling tools must be an array");
    }
    if (params.contains("toolChoice") && !params["toolChoice"].is_object()) {
        throw std::invalid_argument("Sampling toolChoice must be an object");
    }
    if (params.contains("includeContext") &&
        (!params["includeContext"].is_string() ||
         (params["includeContext"] != "none" &&
          params["includeContext"] != "thisServer" &&
          params["includeContext"] != "allServers"))) {
        throw std::invalid_argument("Invalid sampling includeContext");
    }
}

core::ErrorResponse missing_client_capability(const core::RequestId& id,
                                              bool modern,
                                              std::string_view capability) {
    const auto code = modern ? core::ErrorCode::missing_required_client_capability
                             : core::ErrorCode::method_not_found;
    return core::ErrorResponse{id,
        core::protocol_error(code, "Client does not support the required capability",
                             {{"requiredCapabilities", {{capability, nlohmann::json::object()}}}})};
}

core::Json tool_payload(const ToolDefinition& tool) {
    core::Json item = {
        {"name", tool.name},
        {"description", tool.description},
        {"inputSchema", tool.input_schema},
        {"annotations", {
            {"readOnlyHint", tool.annotations.read_only_hint},
            {"destructiveHint", tool.annotations.destructive_hint},
            {"idempotentHint", tool.annotations.idempotent_hint},
            {"openWorldHint", tool.annotations.open_world_hint},
        }},
    };
    if (!tool.title.empty()) {
        item["title"] = tool.title;
    }
    // output_schema and meta default to empty objects; an empty outputSchema would
    // be read by clients as a declared schema, so only advertise them when set.
    if (!tool.output_schema.empty()) {
        item["outputSchema"] = tool.output_schema;
    }
    if (!tool.meta.empty()) {
        item["_meta"] = tool.meta;
    }
    return item;
}

}  // namespace

Server::CompiledToolSchemas Server::compile_tool_schemas(const ToolDefinition& tool) const {
    const auto valid_name_char = [](unsigned char ch) {
        return (ch >= 'A' && ch <= 'Z') || (ch >= 'a' && ch <= 'z') ||
               (ch >= '0' && ch <= '9') || ch == '_' || ch == '.' || ch == '-';
    };
    if (tool.name.empty() || tool.name.size() > 128 ||
        !std::all_of(tool.name.begin(), tool.name.end(), [&](unsigned char ch) {
            return valid_name_char(ch);
        })) {
        throw std::invalid_argument(
            "tool name must match [A-Za-z0-9_.-]{1,128}");
    }
    if (!tool.input_schema.is_object() ||
        tool.input_schema.value("type", std::string{}) != "object") {
        throw std::invalid_argument("tool '" + tool.name +
                                    "' inputSchema must have root type 'object'");
    }
    CompiledToolSchemas schemas;
    try {
        schemas.input = schema_validator_->compile(tool.input_schema, schema_limits_);
        if (!tool.output_schema.empty()) {
            schemas.output = schema_validator_->compile(tool.output_schema, schema_limits_);
        }
    } catch (const std::exception& error) {
        throw std::invalid_argument("tool '" + tool.name + "' schema: " + error.what());
    }
    return schemas;
}

Server::Server(ServerInfo info, core::SchemaValidationLimits schema_limits)
    : info_(std::move(info)),
      schema_validator_(core::make_json_schema_validator()),
      schema_limits_(schema_limits),
      request_state_codec_(std::make_shared<core::HmacRequestStateCodec>(
          std::vector<core::RequestStateKey>{})),
      subscriptions_(std::make_shared<transport::SubscriptionRegistry>()),
      feature_registry_(std::make_shared<examples::FeatureRegistry>()) {
    feature_registry_->set_tool_executor(examples::make_tool_executor(*this));
    feature_registry_->set_list_changed_notifier([this](const std::string& kind) {
        if (kind == "prompts") notify_prompts_list_changed();
        else notify_resources_list_changed();
    });
}

Server::Server(ServerInfo info, ServerOptions options)
    : info_(std::move(info)),
      schema_validator_(core::make_json_schema_validator()),
      schema_limits_(options.schema_limits),
      request_state_codec_(options.request_state_codec ? std::move(options.request_state_codec) :
          std::make_shared<core::HmacRequestStateCodec>(
          std::move(options.request_state_keys), options.request_state_ttl,
          options.max_request_state_bytes)),
      subject_provider_(std::move(options.subject_provider)),
      max_mrtr_rounds_(options.max_mrtr_rounds),
      apps_listing_(options.apps_listing),
      apps_emit_flat_alias_(options.apps_emit_flat_alias),
      task_store_(options.task_store ? std::move(options.task_store)
                                     : std::make_shared<InMemoryTaskStore>()),
      task_ttl_(options.task_ttl),
      task_max_per_principal_(options.task_max_per_principal),
      task_max_global_(options.task_max_global),
      task_max_result_bytes_(options.task_max_result_bytes),
      task_max_status_message_bytes_(options.task_max_status_message_bytes),
      task_poll_interval_(options.task_poll_interval),
      max_sampling_tool_iterations_(options.max_sampling_tool_iterations),
      subscriptions_(std::make_shared<transport::SubscriptionRegistry>()),
      feature_registry_(std::make_shared<examples::FeatureRegistry>()) {
    if (max_mrtr_rounds_ == 0) {
        throw std::invalid_argument("max_mrtr_rounds must be greater than zero");
    }
    if (task_ttl_.count() <= 0 || task_max_per_principal_ == 0 ||
        task_max_global_ == 0 || task_max_result_bytes_ == 0 ||
        task_max_status_message_bytes_ == 0 || task_poll_interval_.count() <= 0 ||
        max_sampling_tool_iterations_ == 0) {
        throw std::invalid_argument("task limits and intervals must be positive");
    }
    feature_registry_->set_tool_executor(examples::make_tool_executor(*this));
    feature_registry_->set_list_changed_notifier([this](const std::string& kind) {
        if (kind == "prompts") notify_prompts_list_changed();
        else notify_resources_list_changed();
    });
}

struct Server::TaskExecution {
    std::string id;
    std::string principal;
    nlohmann::json arguments = nlohmann::json::object();
    nlohmann::json request_params = nlohmann::json::object();
    nlohmann::json client_capabilities = nlohmann::json::object();
    nlohmann::json state = nlohmann::json::object();
    nlohmann::json sdk_state = nlohmann::json::object();
    std::optional<auth::AuthContext> auth_context;
    decltype(ToolDefinition::handler) handler;
    ContextToolHandler context_handler;
    std::stop_source cancellation;
};

Server::~Server() {
    {
        std::lock_guard lock(mutex_);
        for (const auto& [_, execution] : task_executions_) {
            execution->cancellation.request_stop();
        }
    }
    for (auto& worker : task_workers_) {
        if (worker.joinable()) worker.join();
    }
}

void Server::execute_task(const std::shared_ptr<TaskExecution>& execution,
                          nlohmann::json input_responses) {
    auto params = execution->request_params;
    params["inputResponses"] = std::move(input_responses);
    ToolContext context(execution->cancellation.get_token(), {}, params,
                        std::chrono::milliseconds(0), 0,
                        execution->client_capabilities);
    context.set_request_subject(execution->principal);
    if (execution->auth_context) context.set_auth_context(*execution->auth_context);
    context.running_as_task_ = true;
    context.max_sampling_tool_iterations_ = max_sampling_tool_iterations_;
    context.set_state(execution->state);
    context.internal_state_ = execution->sdk_state;
    context.sampling_tool_iterations_ =
        context.internal_state_.value("samplingToolIterations", std::size_t{0});
    context.task_status_updater_ = [this, execution](std::string message) {
        if (message.size() > task_max_status_message_bytes_) {
            throw std::length_error("task status message exceeds configured limit");
        }
        if (task_store_->update(execution->id, execution->principal,
                                TaskStatus::working, std::move(message))) {
            notify_task_status_change(execution->id, execution->principal);
        }
    };
    context.task_terminal_updater_ = [this, execution](TaskStatus status,
                                                        nlohmann::json value) {
        if (value.dump().size() > task_max_result_bytes_) {
            throw std::length_error("task result exceeds configured limit");
        }
        if (task_store_->update(
                execution->id, execution->principal, status, std::nullopt,
                nlohmann::json::object(),
                status == TaskStatus::completed ? std::move(value) : nullptr,
                status == TaskStatus::failed ? std::move(value) : nullptr)) {
            notify_task_status_change(execution->id, execution->principal);
        }
    };
    try {
        if (execution->cancellation.stop_requested()) return;
        ToolHandlerResult result;
        try {
            result = execution->context_handler
                ? execution->context_handler(execution->arguments, params, context)
                : execution->handler(execution->arguments, params);
        } catch (const PendingInputRequest& pending) {
            execution->state = context.state();
            execution->sdk_state = context.internal_state_;
            if (task_store_->update(execution->id, execution->principal,
                                    TaskStatus::input_required, std::nullopt,
                                    pending.requests)) {
                notify_task_status_change(execution->id, execution->principal);
            }
            return;
        } catch (const MissingClientCapability&) {
            if (task_store_->update(
                    execution->id, execution->principal, TaskStatus::failed,
                    std::nullopt, nlohmann::json::object(), nullptr,
                    {{"code", -32021},
                     {"message", "Required client capability is missing"}})) {
                notify_task_status_change(execution->id, execution->principal);
            }
            return;
        }
        if (execution->cancellation.stop_requested()) return;
        if (const auto* input = std::get_if<InputRequired>(&result)) {
            if (!input->input_requests.is_object() || input->input_requests.empty()) {
                throw std::invalid_argument("task input requests must be a non-empty object");
            }
            if (input->input_requests.dump().size() > task_max_result_bytes_) {
                throw std::length_error("task input requests exceed configured limit");
            }
            execution->state = input->private_state;
            execution->sdk_state = context.internal_state_;
            if (task_store_->update(execution->id, execution->principal,
                                    TaskStatus::input_required, std::nullopt,
                                    input->input_requests)) {
                notify_task_status_change(execution->id, execution->principal);
            }
            return;
        }
        nlohmann::json payload;
        if (const auto* tool_result = std::get_if<ToolResult>(&result)) {
            payload = tool_result->payload;
            if (tool_result->is_error) payload["isError"] = true;
        } else {
            auto value = std::get<nlohmann::json>(result);
            payload = {{"content", nlohmann::json::array(
                        {{{"type", "text"}, {"text", value.dump()}}})},
                       {"structuredContent", std::move(value)}};
        }
        if (payload.dump().size() > task_max_result_bytes_) {
            throw std::length_error("task result exceeds configured limit");
        }
        if (task_store_->update(execution->id, execution->principal,
                                TaskStatus::completed, std::nullopt,
                                nlohmann::json::object(), std::move(payload))) {
            notify_task_status_change(execution->id, execution->principal);
        }
        std::lock_guard lock(mutex_);
        task_executions_.erase(execution->id);
    } catch (const std::exception&) {
        if (task_store_->update(
                execution->id, execution->principal, TaskStatus::failed,
                std::nullopt, nlohmann::json::object(), nullptr,
                {{"code", -32603}, {"message", "Task execution failed"}})) {
            notify_task_status_change(execution->id, execution->principal);
        }
        std::lock_guard lock(mutex_);
        task_executions_.erase(execution->id);
    }
}

void Server::notify_task_status_change(std::string_view task_id,
                                       std::string_view principal) {
    const auto task = task_store_->get(task_id, principal);
    if (!task) return;
    auto notification = task_record_json(*task);
    notification.erase("resultType");
    subscriptions_->notify_task_updated(notification);
}

void Server::notify_tools_list_changed() {
    subscriptions_->notify_tools_list_changed();
}

void Server::notify_prompts_list_changed() {
    subscriptions_->notify_prompts_list_changed();
}

void Server::notify_resources_list_changed() {
    subscriptions_->notify_resources_list_changed();
}

void Server::notify_resource_updated(std::string uri) {
    if (feature_registry_) feature_registry_->resource_updated(uri);
    subscriptions_->notify_resource_updated(uri);
}

examples::FeatureRegistry& Server::features() {
    return *feature_registry_;
}

examples::PromptBuilder Server::prompt(std::string name) {
    return examples::PromptBuilder(features(), std::move(name));
}

examples::ResourceBuilder Server::resource(std::string uri) {
    return examples::ResourceBuilder(features(), std::move(uri));
}

examples::ResourceTemplateBuilder Server::resource_template(std::string uri_template) {
    return examples::ResourceTemplateBuilder(features(), std::move(uri_template));
}

AppBuilder Server::app(std::string uri) {
    AppSpec spec;
    spec.uri = std::move(uri);
    return AppBuilder(*this, std::move(spec));
}

ToolBuilder Server::app_tool(std::string name) {
    ToolBuilder builder(ToolDefinition{});
    builder.tool_.name = std::move(name);
    return builder;
}

ToolBuilder::ToolBuilder(ToolDefinition tool) : tool_(std::move(tool)) {}

ToolBuilder& ToolBuilder::header_param(std::string name, bool required) {
    header_params_.push_back({std::move(name), required});
    return *this;
}

ToolBuilder& ToolBuilder::requires_scopes(auth::ScopeSet scopes) {
    auth::validate_scope_set(scopes);
    tool_.required_scopes = std::move(scopes);
    return *this;
}

ToolBuilder& ToolBuilder::requires_scopes(auth::DynamicScopeRequirements requirements) {
    if (!requirements) {
        throw std::invalid_argument("dynamic scope requirements must not be empty");
    }
    tool_.dynamic_scope_requirements = std::move(requirements);
    return *this;
}

ToolBuilder& ToolBuilder::ui(std::string resource_uri) {
    apps::ToolUiMeta ui_meta;
    ui_meta.resource_uri = std::move(resource_uri);
    tool_.meta["ui"] = apps::tool_ui_meta_to_json(ui_meta);
    return *this;
}

ToolBuilder& ToolBuilder::visibility(std::vector<std::string> values) {
    apps::ToolUiMeta ui_meta;
    ui_meta.resource_uri = tool_.meta.value("ui", nlohmann::json::object())
                                  .value("resourceUri", std::string{});
    ui_meta.visibility = std::move(values);
    tool_.meta["ui"] = apps::tool_ui_meta_to_json(ui_meta);
    return *this;
}

ToolBuilder& ToolBuilder::task_mode(ToolTaskMode mode) {
    tool_.task_mode = mode;
    return *this;
}

ToolBuilder ToolDefinition::header_param(std::string header_name, bool required) & {
    return ToolBuilder(*this).header_param(std::move(header_name), required);
}

ToolBuilder ToolDefinition::header_param(std::string header_name, bool required) && {
    return ToolBuilder(std::move(*this)).header_param(std::move(header_name), required);
}

ToolBuilder ToolDefinition::requires_scopes(auth::ScopeSet scopes) & {
    return ToolBuilder(*this).requires_scopes(std::move(scopes));
}

ToolBuilder ToolDefinition::requires_scopes(auth::ScopeSet scopes) && {
    return ToolBuilder(std::move(*this)).requires_scopes(std::move(scopes));
}

ToolBuilder ToolDefinition::requires_scopes(auth::DynamicScopeRequirements requirements) & {
    return ToolBuilder(*this).requires_scopes(std::move(requirements));
}

ToolBuilder ToolDefinition::requires_scopes(auth::DynamicScopeRequirements requirements) && {
    return ToolBuilder(std::move(*this)).requires_scopes(std::move(requirements));
}

void ToolBuilder::validate_and_annotate() {
    if (tool_.meta.contains("ui")) {
        const auto ui = apps::tool_ui_meta_from_json(tool_.meta["ui"]);
        if (!ui) throw std::invalid_argument("invalid MCP App tool _meta.ui");
    }
    if (header_params_.empty()) {
        return;
    }
    auto& schema = tool_.input_schema;
    if (!schema.is_object()) {
        throw std::invalid_argument(
            "header parameters require an object inputSchema with properties");
    }
    const auto type = schema.find("type");
    const auto properties = schema.find("properties");
    if (!schema.is_object() || type == schema.end() || !type->is_string() ||
        type->get<std::string>() != "object" || properties == schema.end() ||
        !properties->is_object()) {
        throw std::invalid_argument(
            "header parameters require an object inputSchema with properties");
    }

    auto required_it = schema.find("required");
    core::Json required = required_it == schema.end() ? core::Json::array() : *required_it;
    if (!required.is_array()) {
        throw std::invalid_argument("inputSchema.required must be an array");
    }
    std::set<std::string> names;
    for (auto& header_param : header_params_) {
        if (!valid_header_param_name(header_param.name) ||
            !names.insert(lowercase_ascii(header_param.name)).second) {
            throw std::invalid_argument("header parameter names must be unique HTTP tokens");
        }
        auto property = schema["properties"].find(header_param.name);
        if (property == schema["properties"].end() || !property->is_object() ||
            !property->contains("type") || !(*property)["type"].is_string() ||
            ((*property)["type"].get<std::string>() != "string" &&
             (*property)["type"].get<std::string>() != "integer" &&
             (*property)["type"].get<std::string>() != "boolean") ||
            property->contains("x-mcp-header")) {
            throw std::invalid_argument(
                "header parameters must name an unannotated string, integer, or boolean property");
        }
        header_param.type = (*property)["type"].get<std::string>();
        (*property)["x-mcp-header"] = header_param.name;
        const auto already_required = std::find(required.begin(), required.end(),
                                                core::Json(header_param.name)) != required.end();
        if (header_param.required && !already_required) {
            required.push_back(header_param.name);
        } else if (!header_param.required && already_required) {
            throw std::invalid_argument(
                "optional header parameters cannot be required by inputSchema");
        }
    }
    if (!required.empty() || schema.contains("required")) {
        schema["required"] = std::move(required);
    }
}

ToolContext::ToolContext(std::stop_token cancellation,
                         std::function<void(nlohmann::json)> emitter,
                         const nlohmann::json& request_params,
                         std::chrono::milliseconds minimum_notification_interval,
                                                 std::size_t maximum_notifications,
                                                 nlohmann::json client_capabilities)
    : cancellation_(cancellation),
      emitter_(std::move(emitter)),
      minimum_notification_interval_(minimum_notification_interval),
            maximum_notifications_(maximum_notifications),
            input_responses_(request_params.value("inputResponses", nlohmann::json::object())),
            request_state_(request_params.contains("requestState") && request_params["requestState"].is_string()
                         ? request_params["requestState"].get<std::string>() : std::string{}),
            client_capabilities_(std::move(client_capabilities)) {
        const auto meta = core::meta::get_meta(request_params);
              const auto version = meta.value("io.modelcontextprotocol/protocolVersion",
                                              nlohmann::json{});
              modern_protocol_ = version.is_string() && !version.get<std::string>().empty();
        if (client_capabilities_.empty()) {
                client_capabilities_ = meta.value("io.modelcontextprotocol/clientCapabilities",
                                                                                 nlohmann::json::object());
        }
    const auto token = meta.find("progressToken");
    if (token != meta.end() && (token->is_string() || token->is_number_integer())) {
        progress_token_ = *token;
    }
    const auto level = meta.find("io.modelcontextprotocol/logLevel");
    if (level != meta.end() && level->is_string() &&
        log_level_rank(level->get_ref<const std::string&>()) >= 0) {
        log_level_ = level->get<std::string>();
    }
}

void ToolContext::emit(nlohmann::json event) const {
    if (!emitter_) {
        throw std::logic_error("request context does not support emissions");
    }
    std::lock_guard<std::mutex> lock(emission_mutex_);
    if (finished_ || cancelled() || notification_count_ >= maximum_notifications_) {
        return;
    }
    if (event.is_object() && event.value("method", std::string{}) == "notifications/message") {
        if (!log_level_) {
            return;
        }
        auto& params = event["params"];
        const auto level = params.value("level", std::string{});
        const auto message_rank = log_level_rank(level);
        const auto threshold_rank = log_level_rank(*log_level_);
        if (message_rank < 0 || threshold_rank < 0 || message_rank > threshold_rank) {
            return;
        }
        if (params.contains("data")) {
            params["data"] = sanitize_log_value(params["data"]);
        }
    }
    const auto now = std::chrono::steady_clock::now();
    if (notification_count_ > 0 && minimum_notification_interval_.count() > 0 &&
        now - last_notification_ < minimum_notification_interval_) {
        return;
    }
    emitter_(std::move(event));
    ++notification_count_;
    last_notification_ = now;
}

void ToolContext::report_progress(double progress, std::optional<double> total,
                                  std::optional<std::string> message) const {
    if (!progress_token_) {
        return;
    }
    if (!std::isfinite(progress) || (total && !std::isfinite(*total))) {
        throw std::invalid_argument("progress values must be finite numbers");
    }
    if (!emitter_) {
        throw std::logic_error("request context does not support emissions");
    }
    std::lock_guard<std::mutex> lock(emission_mutex_);
    if (finished_ || cancelled() || notification_count_ >= maximum_notifications_) {
        return;
    }
    if (last_progress_ && progress <= *last_progress_) {
        throw std::invalid_argument("progress values must strictly increase");
    }
    const auto now = std::chrono::steady_clock::now();
    if (notification_count_ > 0 && minimum_notification_interval_.count() > 0 &&
        now - last_notification_ < minimum_notification_interval_) {
        return;
    }
    nlohmann::json params = {{"progressToken", *progress_token_}, {"progress", progress}};
    if (total) {
        params["total"] = *total;
    }
    if (message) {
        params["message"] = std::move(*message);
    }
    emitter_({{"jsonrpc", "2.0"}, {"method", "notifications/progress"},
              {"params", std::move(params)}});
    last_progress_ = progress;
    ++notification_count_;
    last_notification_ = now;
}

void ToolContext::log(std::string_view level, std::string logger_name,
                      nlohmann::json data) const {
    emit({{"jsonrpc", "2.0"}, {"method", "notifications/message"},
          {"params", {{"level", level}, {"logger", std::move(logger_name)},
                       {"data", std::move(data)}}}});
}

void ToolContext::set_log_level(std::string level) {
    if (log_level_rank(level) < 0) {
        throw std::invalid_argument("unrecognized log level");
    }
    std::lock_guard<std::mutex> lock(emission_mutex_);
    log_level_ = std::move(level);
}

void ToolContext::finish() noexcept {
    std::lock_guard<std::mutex> lock(emission_mutex_);
    finished_ = true;
}

const nlohmann::json& ToolContext::input_responses() const noexcept {
    return input_responses_;
}

void ToolContext::set_input_responses(nlohmann::json responses) {
    input_responses_ = responses.is_object() ? std::move(responses)
                                             : nlohmann::json::object();
}

const std::string& ToolContext::request_state() const noexcept {
    return request_state_;
}

void ToolContext::set_request_state(std::string state) {
    request_state_ = std::move(state);
}

const nlohmann::json& ToolContext::state() const noexcept {
    return state_;
}

void ToolContext::set_state(nlohmann::json state) {
    state_ = std::move(state);
}

const nlohmann::json& ToolContext::client_capabilities() const noexcept {
    return client_capabilities_;
}

bool ToolContext::client_supports_ui() const noexcept {
    return apps::client_supports_ui(client_capabilities());
}

void ToolContext::set_client_capabilities(nlohmann::json capabilities) {
    client_capabilities_ = capabilities.is_object() ? std::move(capabilities)
                                                     : nlohmann::json::object();
}

bool ToolContext::cancelled() const noexcept {
    return cancellation_.stop_requested();
}

void ToolContext::set_input_request_handler(
    std::function<nlohmann::json(const nlohmann::json&)> handler) {
    input_request_handler_ = std::move(handler);
}

nlohmann::json ToolContext::request_input(const nlohmann::json& request) const {
    if (!input_request_handler_ || cancelled()) {
        throw std::runtime_error("Input request unavailable or cancelled");
    }
    return input_request_handler_(request);
}

bool ToolContext::can_request_input() const noexcept {
    return static_cast<bool>(input_request_handler_);
}

void ToolContext::set_request_subject(std::string subject) {
    if (subject.empty()) throw std::invalid_argument("Request-state subject must not be empty");
    request_subject_ = std::move(subject);
}

const std::string& ToolContext::request_subject() const noexcept {
    return request_subject_;
}

void ToolContext::set_auth_context(auth::AuthContext context) {
    auth_context_ = std::move(context);
    if (!auth_context_->issuer.empty() && !auth_context_->subject.empty()) {
        set_request_subject(auth_context_->issuer + "|" + auth_context_->subject);
    }
}

const auth::AuthContext* ToolContext::auth() const noexcept {
    return auth_context_ ? &*auth_context_ : nullptr;
}

std::stop_token ToolContext::cancellation_token() const noexcept {
    return cancellation_;
}

void ToolContext::update_status(std::string message) const {
    if (!task_status_updater_) {
        throw std::logic_error("request context is not running as a task");
    }
    task_status_updater_(std::move(message));
}

void ToolContext::progress(double value, std::optional<double> total,
                           std::optional<std::string> message) const {
    report_progress(value, total, std::move(message));
}

void ToolContext::run_as_task() noexcept {
    requested_task_ = true;
}

bool ToolContext::requested_task() const noexcept {
    return requested_task_;
}

bool ToolContext::is_task() const noexcept {
    return running_as_task_;
}

bool ToolContext::is_cancelled() const noexcept {
    return cancelled();
}

void ToolContext::complete(ToolResult result) const {
    if (!task_terminal_updater_) {
        throw std::logic_error("request context is not running as a task");
    }
    task_terminal_updater_(TaskStatus::completed, std::move(result.payload));
}

void ToolContext::fail(nlohmann::json error) const {
    if (!task_terminal_updater_) {
        throw std::logic_error("request context is not running as a task");
    }
    task_terminal_updater_(TaskStatus::failed, std::move(error));
}

SamplingResult ToolContext::create_message(const SamplingRequest& request) {
    validate_sampling_request(request.params);
    const auto sampling = client_capabilities_.value("sampling", nlohmann::json::object());
    if (!sampling.is_object()) throw MissingClientCapability{"sampling"};
    const bool uses_tools = request.params.contains("tools") ||
                            request.params.contains("toolChoice");
    if (uses_tools &&
        (!sampling.contains("tools") || !sampling["tools"].is_object())) {
        throw MissingClientCapability{"sampling.tools"};
    }
    if (request.params.value("includeContext", std::string("none")) != "none") {
        const auto context_capability = sampling.value("context", nlohmann::json::object());
        if (!context_capability.is_object()) {
            throw MissingClientCapability{"sampling.context"};
        }
    }
    const auto key = "sampling-" + std::to_string(sampling_request_index_++);
    nlohmann::json response;
    bool cached_response = false;
    auto& saved_responses = internal_state_["samplingResponses"];
    if (!saved_responses.is_object()) saved_responses = nlohmann::json::object();
    const auto previous = saved_responses.find(key);
    if (previous != saved_responses.end()) {
        response = previous.value();
        cached_response = true;
    } else if (modern_protocol_) {
        if (!input_responses_.contains(key)) {
            throw PendingInputRequest{{{key, {{"method", "sampling/createMessage"},
                                               {"params", request.params}}}}};
        }
        response = input_responses_.at(key);
        saved_responses[key] = response;
    } else {
        response = request_input({{"method", "sampling/createMessage"},
                                  {"params", request.params}});
        saved_responses[key] = response;
    }
    auto validated = validate_sampling_result(response);
    if (validated.value.value("stopReason", std::string{}) == "toolUse") {
        if (!uses_tools) {
            throw std::invalid_argument("Sampling returned tool use without requested tools");
        }
        if (!cached_response &&
            ++sampling_tool_iterations_ > max_sampling_tool_iterations_) {
            throw std::runtime_error("Sampling tool-use iteration limit exceeded");
        }
        if (!cached_response) {
            internal_state_["samplingToolIterations"] =
                sampling_tool_iterations_;
        }
    }
    return validated;
}

std::vector<Root> ToolContext::list_roots() {
    const auto roots = client_capabilities_.value("roots", nlohmann::json::object());
    if (!roots.is_object()) throw MissingClientCapability{"roots"};
    const auto key = "roots-" + std::to_string(roots_request_index_++);
    nlohmann::json response;
    auto& saved_responses = internal_state_["rootsResponses"];
    if (!saved_responses.is_object()) saved_responses = nlohmann::json::object();
    const auto previous = saved_responses.find(key);
    if (previous != saved_responses.end()) {
        response = previous.value();
    } else if (modern_protocol_) {
        if (!input_responses_.contains(key)) {
            throw PendingInputRequest{{{key, {{"method", "roots/list"},
                                               {"params", nlohmann::json::object()}}}}};
        }
        response = input_responses_.at(key);
        saved_responses[key] = response;
    } else {
        response = request_input({{"method", "roots/list"},
                                  {"params", nlohmann::json::object()}});
        saved_responses[key] = response;
    }
    return validate_roots_result(response);
}

void Server::add_tool(ToolDefinition tool) {
    auth::validate_scope_set(tool.required_scopes);
    const auto schemas = compile_tool_schemas(tool);
    std::lock_guard<std::mutex> lock(mutex_);
    CPPMCP_LOG_DEBUG("registering tool '" << tool.name << "'");
    context_handlers_.erase(tool.name);
    header_params_.erase(tool.name);
    compiled_tool_schemas_[tool.name] = schemas;
    tools_[tool.name] = std::move(tool);
}

void Server::add_tool(ToolDefinition tool, ContextToolHandler context_handler) {
    if (!context_handler) {
        throw std::invalid_argument("context tool handler must not be empty");
    }
    const auto schemas = compile_tool_schemas(tool);
    std::lock_guard<std::mutex> lock(mutex_);
    CPPMCP_LOG_DEBUG("registering context tool '" << tool.name << "'");
    header_params_.erase(tool.name);
    compiled_tool_schemas_[tool.name] = schemas;
    context_handlers_[tool.name] = std::move(context_handler);
    tools_[tool.name] = std::move(tool);
}

void Server::add_tool(ToolBuilder tool) {
    tool.validate_and_annotate();
    if (tool.tool_.meta.contains("ui") && tool.tool_.meta["ui"].contains("resourceUri")) {
        const auto uri = tool.tool_.meta["ui"]["resourceUri"].get<std::string>();
        std::lock_guard<std::mutex> lock(mutex_);
        if (!app_resources_.count(uri)) throw std::invalid_argument("tool resourceUri is not a registered ui:// resource: " + uri);
    }
    const auto schemas = compile_tool_schemas(tool.tool_);
    std::lock_guard<std::mutex> lock(mutex_);
    const auto name = tool.tool_.name;
    CPPMCP_LOG_DEBUG("registering tool '" << name << "' with "
                                          << tool.header_params_.size()
                                          << " mirrored parameter(s)");
    context_handlers_.erase(name);
    compiled_tool_schemas_[name] = schemas;
    header_params_[name] = std::move(tool.header_params_);
    tools_[name] = std::move(tool.tool_);
}

void Server::add_tool(ToolBuilder tool, ContextToolHandler context_handler) {
    if (!context_handler) {
        throw std::invalid_argument("context tool handler must not be empty");
    }
    tool.validate_and_annotate();
    if (tool.tool_.meta.contains("ui") && tool.tool_.meta["ui"].contains("resourceUri")) {
        const auto uri = tool.tool_.meta["ui"]["resourceUri"].get<std::string>();
        std::lock_guard<std::mutex> lock(mutex_);
        if (!app_resources_.count(uri)) throw std::invalid_argument("tool resourceUri is not a registered ui:// resource: " + uri);
    }
    const auto schemas = compile_tool_schemas(tool.tool_);
    std::lock_guard<std::mutex> lock(mutex_);
    const auto name = tool.tool_.name;
    CPPMCP_LOG_DEBUG("registering context tool '" << name << "' with "
                                                  << tool.header_params_.size()
                                                  << " mirrored parameter(s)");
    compiled_tool_schemas_[name] = schemas;
    context_handlers_[name] = std::move(context_handler);
    header_params_[name] = std::move(tool.header_params_);
    tools_[name] = std::move(tool.tool_);
}

void Server::add_request_handler(std::string method, RequestHandler handler) {
    if (method.empty() || !handler) {
        throw std::invalid_argument("request handler requires a method and callback");
    }
    std::lock_guard<std::mutex> lock(mutex_);
    request_handlers_[std::move(method)] = std::move(handler);
}

void Server::set_validate_output(bool enabled) noexcept {
    validate_output_.store(enabled, std::memory_order_relaxed);
}

bool Server::has_tool(const std::string& name) const {
    std::lock_guard<std::mutex> lock(mutex_);
    return tools_.find(name) != tools_.end();
}

std::vector<ToolDefinition> Server::tools() const {
    std::lock_guard<std::mutex> lock(mutex_);
    std::vector<ToolDefinition> result;
    result.reserve(tools_.size());
    for (const auto& [_, tool] : tools_) {
        result.push_back(tool);
    }
    return result;
}

std::vector<HeaderParamDefinition> Server::tool_header_params(const std::string& name) const {
    std::lock_guard<std::mutex> lock(mutex_);
    const auto it = header_params_.find(name);
    return it == header_params_.end() ? std::vector<HeaderParamDefinition>{} : it->second;
}

auth::ScopeSet Server::required_tool_scopes(
    std::string_view name, const auth::RequestView& request) const {
    std::optional<ToolDefinition> tool;
    {
        std::lock_guard<std::mutex> lock(mutex_);
        const auto found = tools_.find(std::string(name));
        if (found != tools_.end()) tool = found->second;
    }
    if (!tool) return {};
    auto scopes = tool->required_scopes;
    if (tool->dynamic_scope_requirements) {
        const auto dynamic = tool->dynamic_scope_requirements(request);
        auth::validate_scope_set(dynamic);
        scopes.insert(dynamic.begin(), dynamic.end());
    }
    return scopes;
}

std::vector<std::pair<std::string, auth::ScopeSet>> Server::tool_scope_requirements() const {
    std::vector<ToolDefinition> tools;
    {
        std::lock_guard<std::mutex> lock(mutex_);
        tools.reserve(tools_.size());
        for (const auto& [_, tool] : tools_) tools.push_back(tool);
    }
    std::vector<std::pair<std::string, auth::ScopeSet>> result;
    result.reserve(tools.size());
    for (const auto& tool : tools) {
        auto scopes = tool.required_scopes;
        if (tool.dynamic_scope_requirements) {
            auth::RequestView view;
            view.method = "tools/list";
            view.name = tool.name;
            const auto dynamic = tool.dynamic_scope_requirements(view);
            auth::validate_scope_set(dynamic);
            scopes.insert(dynamic.begin(), dynamic.end());
        }
        result.emplace_back(tool.name, std::move(scopes));
    }
    return result;
}

nlohmann::json Server::discover() const {
    nlohmann::json result = {
        {"protocolVersions", nlohmann::json::array({"2026-07-28", "2025-11-25"})},
        {"capabilities", {{"tools", {{"listChanged", true}}},
                          {"logging", nlohmann::json::object()},
                          {"extensions", {{"io.modelcontextprotocol/tasks",
                                           nlohmann::json::object()}}}}},
        {"serverInfo", {{"name", info_.name}, {"title", info_.title}, {"version", info_.version}}}};
    feature_registry_->augment_discover(result);
    return result;
}

std::string Server::request_protocol_version(const core::Json& params) const {
    const auto meta = core::meta::get_meta(params);
    const auto it = meta.find("io.modelcontextprotocol/protocolVersion");
    if (it == meta.end() || !it.value().is_string()) {
        return "";
    }
    return it.value().get<std::string>();
}

std::string Server::request_method_name(const core::Request& request) const {
    return request.method;
}

core::Message Server::handle_notification(const core::Notification& notification) {
    CPPMCP_LOG_DEBUG("notification method=" << notification.method);
    if (notification.method == "notifications/initialized") {
        return core::Notification{"notifications/initialized", {}};
    }
    if (notification.method == "notifications/roots/list_changed") {
        return core::Notification{"notifications/roots/list_changed", {}};
    }
    CPPMCP_LOG_WARN("unhandled notification method=" << notification.method);
    return core::ErrorResponse{
        std::nullopt,
        core::protocol_error(core::ErrorCode::method_not_found,
                             "Notification method not implemented")};
}

core::Message Server::handle_request(const core::Request& request, ToolContext* context) {
    const auto method = request.method;
    const auto version = request_protocol_version(request.params);
    CPPMCP_LOG_DEBUG("request method=" << method << " protocolVersion='" << version << "'");

    if (!version.empty()) {
        const auto meta = core::meta::get_meta(request.params);
        const auto level = meta.find("io.modelcontextprotocol/logLevel");
        if (level != meta.end() &&
            (!level->is_string() || log_level_rank(level->get<std::string>()) < 0)) {
            return core::ErrorResponse{
                request.id,
                core::protocol_error(core::ErrorCode::invalid_params,
                                     "Invalid logging level")};
        }
    }

    if (method == "server/discover") {
        return core::ResultResponse{request.id, discover()};
    }

    if (method == "initialize") {
        {
            std::lock_guard<std::mutex> lock(mutex_);
            legacy_client_capabilities_ = request.params.value("capabilities", nlohmann::json::object());
        }
        nlohmann::json result = {{"protocolVersion", "2025-11-25"},
                                 {"capabilities", {{"tools", {{"listChanged", true}}},
                                                   {"logging", nlohmann::json::object()}}},
                                 {"serverInfo", {{"name", info_.name},
                                                 {"title", info_.title},
                                                 {"version", info_.version}}}};
        feature_registry_->augment_discover(result);
        return core::ResultResponse{request.id, std::move(result)};
    }

    if (method == "ping") {
        return core::ResultResponse{request.id, core::Json::object()};
    }

    if (method == "tasks/list" || method == "tasks/result") {
        return core::ErrorResponse{request.id,
            core::protocol_error(core::ErrorCode::method_not_found, "Method not found")};
    }

    if (method == "tasks/get" || method == "tasks/update" || method == "tasks/cancel") {
        if (version.empty()) {
            return core::ErrorResponse{request.id,
                core::protocol_error(core::ErrorCode::method_not_found,
                                     "Tasks extension requires a modern request")};
        }
        ToolContext fallback({}, {}, request.params);
        auto& task_context = context == nullptr ? fallback : *context;
        const auto extensions = task_context.client_capabilities().value(
            "extensions", nlohmann::json::object());
        if (!extensions.is_object() ||
            !extensions.contains("io.modelcontextprotocol/tasks") ||
            !extensions["io.modelcontextprotocol/tasks"].is_object()) {
            auto error = core::protocol_error(
                core::ErrorCode::missing_required_client_capability,
                "Client does not support the tasks extension",
                {{"requiredCapabilities",
                  {{"extensions",
                    {{"io.modelcontextprotocol/tasks", nlohmann::json::object()}}}}}});
            return core::ErrorResponse{request.id, std::move(error)};
        }
        const auto task_id = request.params.value("taskId", std::string{});
        if (task_id.empty()) {
            return core::ErrorResponse{request.id,
                core::protocol_error(core::ErrorCode::invalid_params, "taskId is required")};
        }
        const auto principal = task_context.request_subject();
        const auto task = task_store_->get(task_id, principal);
        if (!task) {
            return core::ErrorResponse{request.id,
                core::protocol_error(core::ErrorCode::invalid_params, "Task not found")};
        }
        if (method == "tasks/get") {
            return core::ResultResponse{request.id, task_record_json(*task)};
        }
        if (method == "tasks/cancel") {
            if (task->status == TaskStatus::working ||
                task->status == TaskStatus::input_required) {
                task_store_->cancel(task_id, principal);
                notify_task_status_change(task_id, principal);
            }
            std::lock_guard lock(mutex_);
            const auto running = task_executions_.find(task_id);
            if (running != task_executions_.end()) {
                running->second->cancellation.request_stop();
                task_executions_.erase(running);
            }
            return core::ResultResponse{request.id, {{"resultType", "complete"}}};
        }
        const auto responses = request.params.value("inputResponses", nlohmann::json::object());
        if (!responses.is_object()) {
            return core::ErrorResponse{request.id,
                core::protocol_error(core::ErrorCode::invalid_params,
                                     "inputResponses must be an object")};
        }
        if (task->status == TaskStatus::input_required) {
            for (auto response = responses.begin(); response != responses.end(); ++response) {
                if (!task->input_requests.contains(response.key()) ||
                    !response.value().is_object()) {
                    return core::ErrorResponse{request.id,
                        core::protocol_error(core::ErrorCode::invalid_params,
                                             "Invalid task input response")};
                }
            }
            std::shared_ptr<TaskExecution> execution;
            {
                std::lock_guard lock(mutex_);
                const auto found = task_executions_.find(task_id);
                if (found != task_executions_.end()) execution = found->second;
            }
            if (!execution) {
                return core::ErrorResponse{request.id,
                    core::protocol_error(core::ErrorCode::invalid_params,
                                         "Task cannot be resumed by this server instance")};
            }
            if (!task_store_->update(task_id, principal, TaskStatus::working)) {
                return core::ErrorResponse{request.id,
                    core::protocol_error(core::ErrorCode::invalid_params,
                                         "Task is no longer waiting for input")};
            }
            notify_task_status_change(task_id, principal);
            std::lock_guard lock(mutex_);
            task_workers_.emplace_back([this, execution, responses] {
                execute_task(execution, responses);
            });
        }
        return core::ResultResponse{request.id, {{"resultType", "complete"}}};
    }

    if (method == "logging/setLevel") {
        if (!version.empty()) {
            return core::ErrorResponse{
                request.id,
                core::protocol_error(core::ErrorCode::method_not_found,
                                     "logging/setLevel is only available to legacy clients")};
        }
        const auto level = request.params.value("level", std::string{});
        if (log_level_rank(level) < 0) {
            return core::ErrorResponse{
                request.id,
                core::protocol_error(core::ErrorCode::invalid_params,
                                     "Invalid logging level")};
        }
        {
            std::lock_guard<std::mutex> lock(mutex_);
            legacy_log_level_ = level;
        }
        return core::ResultResponse{request.id, core::Json::object()};
    }

    if (method == "tools/list") {
        std::lock_guard<std::mutex> lock(mutex_);
        nlohmann::json capabilities = core::meta::client_capabilities(request.params);
        if (capabilities.empty()) capabilities = legacy_client_capabilities_;
        const bool supports_ui = apps::client_supports_ui(capabilities);
        nlohmann::json tools = nlohmann::json::array();
        for (const auto& [_, tool] : tools_) {
            nlohmann::json payload = tool_payload(tool);
            const bool has_ui = tool.meta.contains("ui");
            std::vector<std::string> visibility = {"model", "app"};
            if (has_ui && tool.meta["ui"].contains("visibility")) {
                visibility = tool.meta["ui"]["visibility"].get<std::vector<std::string>>();
            }
            if (apps_listing_ == ServerOptions::AppsListing::supported_only &&
                !supports_ui) {
                if (std::find(visibility.begin(), visibility.end(), "app") != visibility.end() &&
                    std::find(visibility.begin(), visibility.end(), "model") == visibility.end()) {
                    continue;
                }
                if (has_ui) payload.erase("_meta");
            }
            if (apps_emit_flat_alias_ && has_ui &&
                payload["_meta"]["ui"].contains("resourceUri")) {
                payload["_meta"]["ui/resourceUri"] =
                    payload["_meta"]["ui"]["resourceUri"];
            }
            tools.push_back(std::move(payload));
        }
        nlohmann::json result = {{"tools", std::move(tools)}};
        if (apps_listing_ == ServerOptions::AppsListing::supported_only &&
            !supports_ui) {
            result["ttlMs"] = 0;
            result["cacheScope"] = "private";
        }
        if (!version.empty()) {
            result["ttlMs"] = 1000;
            result["cacheScope"] = "private";
            result["resultType"] = "complete";
        }
        return core::ResultResponse{request.id, std::move(result)};
    }

    RequestHandler request_handler;
    {
        std::lock_guard<std::mutex> lock(mutex_);
        const auto it = request_handlers_.find(method);
        if (it != request_handlers_.end()) request_handler = it->second;
    }
    if (request_handler) {
        return handle_registered_request(request, context, request_handler);
    }

    if (feature_registry_) {
        if (auto feature_result = feature_registry_->try_handle(request, context)) {
            return std::move(*feature_result);
        }
    }

    if (method == "tools/call") {
        const auto name = request.params.value("name", std::string{});
        if (name.empty()) {
            CPPMCP_LOG_WARN("tools/call without a tool name");
            return core::ErrorResponse{request.id,
                                      core::protocol_error(core::ErrorCode::invalid_params,
                                                           "A tool name is required")};
        }

        // Copy the handler out so the server mutex is not held while user code runs
        // (a handler that calls add_tool(), or a slow one, must not block the server).
        decltype(ToolDefinition::handler) handler;
        ContextToolHandler context_handler;
        CompiledToolSchemas schemas;
        ToolTaskMode tool_task_mode = ToolTaskMode::never;
        bool found = false;
        {
            std::lock_guard<std::mutex> lock(mutex_);
            const auto it = tools_.find(name);
            if (it != tools_.end()) {
                found = true;
                handler = it->second.handler;
                tool_task_mode = it->second.task_mode;
                const auto contextual = context_handlers_.find(name);
                if (contextual != context_handlers_.end()) {
                    context_handler = contextual->second;
                }
                const auto compiled = compiled_tool_schemas_.find(name);
                if (compiled != compiled_tool_schemas_.end()) {
                    schemas = compiled->second;
                }
            }
        }
        if (!found) {
            CPPMCP_LOG_WARN("tools/call for unknown tool '" << name << "'");
            return core::ErrorResponse{request.id,
                                      core::protocol_error(core::ErrorCode::invalid_params,
                                                           "Unknown tool: " + name)};
        }

        auto finalize = [&](nlohmann::json payload) -> core::Message {
            if (!version.empty()) {
                payload["resultType"] = "complete";
                payload["_meta"] = {{"io.modelcontextprotocol/serverInfo",
                                     {{"name", info_.name}, {"title", info_.title}, {"version", info_.version}}}};
            }
            return core::ResultResponse{request.id, std::move(payload)};
        };

        ToolContext fallback({}, {}, request.params);
        auto& tool_context = context == nullptr ? fallback : *context;
        tool_context.max_sampling_tool_iterations_ = max_sampling_tool_iterations_;
        if (version.empty() && tool_context.client_capabilities().empty()) {
            std::lock_guard<std::mutex> lock(mutex_);
            tool_context.set_client_capabilities(legacy_client_capabilities_);
        }
        core::RequestStateBinding binding;
        const auto request_state_codec = request_state_codec_.load();
        binding.method = method;
        binding.name = name;
        binding.params = request.params;
        binding.subject = subject_provider_ ? subject_provider_->subject(request) : tool_context.request_subject();
        std::size_t round = 0;
        try {
            tool_context.set_request_state(request.params.value("requestState", std::string{}));
            const auto responses = request.params.value("inputResponses", nlohmann::json::object());
            if (!responses.is_object()) {
                throw std::invalid_argument("inputResponses must be an object");
            }
            if (request.params.contains("requestState")) {
                const auto claims = request_state_codec->verify(
                    request.params.at("requestState").get<std::string>(), binding);
                if (claims.round > max_mrtr_rounds_) {
                    throw std::invalid_argument("TooManyRounds: continuation limit reached");
                }
                round = claims.round;
                const auto& pending = claims.private_payload.at("inputRequests");
                for (auto response = responses.begin(); response != responses.end(); ++response) {
                    if (std::find(claims.input_request_ids.begin(), claims.input_request_ids.end(),
                                  response.key()) == claims.input_request_ids.end()) {
                        throw std::invalid_argument("Unknown input response ID");
                    }
                    const auto& value = response.value();
                    const auto& pending_request = pending.at(response.key());
                    const auto input_method = pending_request.at("method").get<std::string>();
                    if (input_method != "elicitation/create") {
                        if (input_method == "roots/list") (void)validate_roots_result(value);
                        else if (input_method == "sampling/createMessage")
                            (void)validate_sampling_result(value, task_max_result_bytes_);
                        else throw std::invalid_argument("Invalid input response method");
                        continue;
                    }
                    if (!value.is_object() || !value.contains("action") ||
                        !value["action"].is_string()) {
                        throw std::invalid_argument("Input response requires an action");
                    }
                    const auto action = value["action"].get<std::string>();
                    if (action != "accept" && action != "decline" && action != "cancel") {
                        throw std::invalid_argument("Invalid elicitation action");
                    }
                    const auto& params = pending.at(response.key()).at("params");
                    if (action == "accept" && params.value("mode", std::string("form")) == "form") {
                        const auto validator = schema_validator_->compile(
                            params.at("requestedSchema"), schema_limits_);
                        if (!value.contains("content") || validator->validate(value.at("content"))) {
                            throw std::invalid_argument("Invalid elicitation response content");
                        }
                    }
                }
                tool_context.set_state(claims.private_payload.at("state"));
                tool_context.internal_state_ =
                    claims.private_payload.value("sdkState", nlohmann::json::object());
                tool_context.sampling_tool_iterations_ =
                    tool_context.internal_state_.value("samplingToolIterations",
                                                       std::size_t{0});
            } else if (!responses.empty()) {
                throw std::invalid_argument("inputResponses requires requestState");
            }
            tool_context.set_input_responses(responses);
        } catch (const std::exception&) {
            return core::ErrorResponse{request.id,
                core::protocol_error(core::ErrorCode::invalid_params,
                                     "Invalid tool continuation")};
        }

        CPPMCP_LOG_DEBUG("calling tool '" << name << "'");
        if (context != nullptr && version.empty()) {
            std::optional<std::string> level;
            {
                std::lock_guard<std::mutex> lock(mutex_);
                level = legacy_log_level_;
            }
            if (level) {
                context->set_log_level(*level);
            }
        }
        const auto arguments = request.params.value("arguments", nlohmann::json::object());
        if (schemas.input) {
            const auto validation_error = schemas.input->validate(arguments);
            if (validation_error) {
                std::string message = "Invalid tool arguments";
                if (!validation_error->instance_path.empty()) {
                    message += " at " + validation_error->instance_path;
                }
                message += ": " + validation_error->message;
                return finalize({{"content", nlohmann::json::array(
                                               {{{"type", "text"}, {"text", message}}})},
                                 {"isError", true}});
            }
        }
        const auto task_extensions =
            tool_context.client_capabilities().value("extensions", nlohmann::json::object());
        const bool task_capability =
            task_extensions.is_object() &&
            task_extensions.contains("io.modelcontextprotocol/tasks") &&
            task_extensions["io.modelcontextprotocol/tasks"].is_object();
        if (tool_task_mode == ToolTaskMode::always && !task_capability) {
            return finalize({{"content", nlohmann::json::array(
                               {{{"type", "text"},
                                 {"text", "This tool requires the tasks extension"}}})},
                             {"isError", true}});
        }
        if (tool_task_mode != ToolTaskMode::never && task_capability) {
            auto execution = std::make_shared<TaskExecution>();
            execution->id = random_task_id();
            execution->principal = tool_context.request_subject();
            execution->arguments = arguments;
            execution->request_params = request.params;
            execution->client_capabilities = tool_context.client_capabilities();
            if (tool_context.auth() != nullptr) {
                execution->auth_context = *tool_context.auth();
            }
            execution->handler = handler;
            execution->context_handler = context_handler;

            TaskRecord task;
            task.task_id = execution->id;
            task.principal = execution->principal;
            task.created_at = task_timestamp_now();
            task.last_updated_at = task.created_at;
            task.ttl_ms = task_ttl_.count();
            task.expires_at = std::chrono::steady_clock::now() + task_ttl_;
            task.poll_interval = task_poll_interval_;
            if (!task_store_->create(std::move(task), task_max_global_,
                                     task_max_per_principal_)) {
                return finalize({{"content", nlohmann::json::array(
                                   {{{"type", "text"}, {"text", "Task limit exceeded"}}})},
                                 {"isError", true}});
            }
            notify_task_status_change(execution->id, execution->principal);
            {
                std::lock_guard lock(mutex_);
                task_executions_[execution->id] = execution;
                task_workers_.emplace_back([this, execution] {
                    execute_task(execution);
                });
            }
            auto created = task_store_->get(execution->id, execution->principal);
            if (!created) {
                return core::ErrorResponse{request.id,
                    core::protocol_error(core::ErrorCode::internal_error,
                                         "Task persistence failed")};
            }
            auto payload = task_record_json(*created, false);
            payload["resultType"] = "task";
            return core::ResultResponse{request.id, std::move(payload)};
        }
        ToolHandlerResult result;
        try {
            if (context_handler) {
                result = context_handler(arguments, request.params, tool_context);
            } else {
                result = handler(arguments, request.params);
            }
        } catch (const PendingInputRequest& pending) {
            result = InputRequired{pending.requests, tool_context.state()};
        } catch (const MissingClientCapability& missing) {
            return missing_client_capability(request.id, tool_context.modern_protocol_,
                                             missing.capability);
        } catch (const std::exception&) {
            CPPMCP_LOG_ERROR("tool '" << name << "' execution failed");
            nlohmann::json content = nlohmann::json::array();
            content.push_back({{"type", "text"},
                               {"text", "Tool execution failed"}});
            return finalize({{"content", std::move(content)}, {"isError", true}});
        }

        nlohmann::json payload;
        bool is_error = false;
        if (auto* tool_result = std::get_if<ToolResult>(&result)) {
            payload = std::move(tool_result->payload);
            is_error = tool_result->is_error;
        } else if (const auto* input_required = std::get_if<InputRequired>(&result)) {
            payload = input_required->to_json();
        } else {
            auto raw_result = std::move(std::get<nlohmann::json>(result));
            payload = {{"content", nlohmann::json::array(
                                        {{{"type", "text"}, {"text", raw_result.dump()}}})},
                       {"structuredContent", std::move(raw_result)}};
        }
        if (payload.value("resultType", std::string{}) == "input_required") {
            try {
                const auto requests = payload.value("inputRequests", nlohmann::json::object());
                if (!requests.is_object()) {
                    throw std::invalid_argument("inputRequests must be an object");
                }
                const auto capabilities = tool_context.client_capabilities();
                const auto elicitation = capabilities.value("elicitation", nlohmann::json::object());
                for (auto input = requests.begin(); input != requests.end(); ++input) {
                    if (input.key().empty() || !input.value().is_object()) {
                        throw std::invalid_argument("Unsupported input request");
                    }
                    const auto input_method = input.value().value("method", std::string{});
                    if (input_method != "elicitation/create") {
                        const auto capability = input_method == "roots/list" ? "roots" :
                            input_method == "sampling/createMessage" ? "sampling" : "";
                        if (std::string_view(capability).empty()) {
                            throw std::invalid_argument("Unsupported input request method");
                        }
                        if (!capabilities.contains(capability) || !capabilities[capability].is_object()) {
                            return core::ErrorResponse{request.id,
                                core::protocol_error(core::ErrorCode::missing_required_client_capability,
                                    "Client does not support the required input method",
                                    {{"requiredCapabilities", {{capability, nlohmann::json::object()}}}})};
                        }
                        if (input_method == "sampling/createMessage" &&
                            input.value().contains("params") &&
                            (input.value()["params"].contains("tools") ||
                             input.value()["params"].contains("toolChoice")) &&
                            (!capabilities["sampling"].contains("tools") ||
                             !capabilities["sampling"]["tools"].is_object())) {
                            return core::ErrorResponse{request.id,
                                core::protocol_error(
                                    core::ErrorCode::missing_required_client_capability,
                                    "Client does not support sampling tools",
                                    {{"requiredCapabilities",
                                      {{"sampling", {{"tools", nlohmann::json::object()}}}}}})};
                        }
                        binding.input_request_ids.push_back(input.key());
                        continue;
                    }
                    const auto& params = input.value().at("params");
                    const auto mode = params.value("mode", std::string("form"));
                    if (mode != "form" && mode != "url") {
                        throw std::invalid_argument("Invalid elicitation mode");
                    }
                    if (!elicitation.is_object() || !elicitation.contains(mode) || !elicitation[mode].is_object()) {
                        return core::ErrorResponse{request.id,
                            core::protocol_error(core::ErrorCode::missing_required_client_capability,
                                "Client does not support the required elicitation mode",
                                {{"requiredCapabilities", {{"elicitation", {{mode, nlohmann::json::object()}}}}}})};
                    }
                    if (!params.contains("message") || !params["message"].is_string()) {
                        throw std::invalid_argument("Elicitation requires a message");
                    }
                    if (mode == "form") {
                        const auto& schema = params.at("requestedSchema");
                        core::validate_elicitation_form_schema(schema);
                        (void)schema_validator_->compile(schema, schema_limits_);
                    } else if (!params.contains("url") || !params["url"].is_string() ||
                               !params["url"].get_ref<const std::string&>().starts_with("https://")) {
                        throw std::invalid_argument("URL elicitation requires an HTTPS URL");
                    }
                    binding.input_request_ids.push_back(input.key());
                }
                if (round >= max_mrtr_rounds_) {
                    return core::ErrorResponse{request.id,
                        core::protocol_error(core::ErrorCode::invalid_params,
                                             "TooManyRounds: continuation limit reached")};
                }
                binding.round = round + 1;
                binding.private_payload = {
                    {"state", payload.value("privateState", tool_context.state())},
                    {"sdkState", tool_context.internal_state_},
                    {"inputRequests", requests}};
                payload.erase("privateState");
                payload["requestState"] = request_state_codec->issue(binding);
                return core::ResultResponse{request.id, std::move(payload)};
            } catch (const std::exception&) {
                return core::ErrorResponse{request.id,
                    core::protocol_error(core::ErrorCode::internal_error,
                                         "Invalid input-required tool result")};
            }
        }
        if (is_error) {
            payload["isError"] = true;
        } else if (schemas.output && validate_output_.load(std::memory_order_relaxed)) {
            const auto structured = payload.find("structuredContent");
            const auto validation_error = structured == payload.end()
                                              ? std::optional<core::SchemaValidationError>(
                                                    core::SchemaValidationError{
                                                        {}, "structuredContent is missing"})
                                              : schemas.output->validate(*structured);
            if (validation_error) {
                CPPMCP_LOG_ERROR("tool '" << name << "' returned output that violates its schema");
                return core::ErrorResponse{
                    request.id,
                    core::protocol_error(core::ErrorCode::internal_error,
                                         "Tool output did not conform to its declared schema")};
            }
        }
        return finalize(std::move(payload));
    }

    if (method == "notifications/cancelled") {
        return core::ErrorResponse{request.id,
                                  core::protocol_error(core::ErrorCode::method_not_found,
                                                       "Cancellation notification requires a live request context")};
    }

    CPPMCP_LOG_WARN("unknown method '" << method << "'");
    return core::ErrorResponse{request.id,
                              core::protocol_error(core::ErrorCode::method_not_found,
                                                   "Unknown method")};
}

core::Message Server::handle_registered_request(const core::Request& request,
                                                ToolContext* context,
                                                const RequestHandler& handler) {
    ToolContext fallback({}, {}, request.params);
    auto& operation_context = context == nullptr ? fallback : *context;
    operation_context.max_sampling_tool_iterations_ =
        max_sampling_tool_iterations_;
    const auto version = request_protocol_version(request.params);
    auto capabilities = nlohmann::json::object();
    if (!version.empty()) {
        const auto meta = core::meta::get_meta(request.params);
        const auto found = meta.find("io.modelcontextprotocol/clientCapabilities");
        if (found != meta.end() && found->is_object()) capabilities = *found;
    } else {
        capabilities = operation_context.client_capabilities();
        if (capabilities.empty()) {
            std::lock_guard<std::mutex> lock(mutex_);
            capabilities = legacy_client_capabilities_;
        }
    }
    operation_context.set_client_capabilities(capabilities);

    std::string target;
    if (request.method == "prompts/get") {
        target = request.params.value("name", std::string{});
    } else if (request.method == "resources/read") {
        target = request.params.value("uri", std::string{});
    }
    if (target.empty()) {
        return core::ErrorResponse{request.id,
            core::protocol_error(core::ErrorCode::invalid_params,
                                 "Operation target is required")};
    }

    core::RequestStateBinding binding;
    binding.method = request.method;
    binding.name = target;
    binding.params = request.params;
    binding.subject = subject_provider_ ? subject_provider_->subject(request)
                                        : operation_context.request_subject();
    const auto codec = request_state_codec_.load();
    nlohmann::json responses = nlohmann::json::object();
    std::size_t round = 0;
    try {
        if (request.params.contains("inputResponses")) {
            responses = request.params.at("inputResponses");
            if (!responses.is_object()) throw std::invalid_argument("inputResponses must be an object");
        }
        if (request.params.contains("requestState")) {
            const auto claims = codec->verify(
                request.params.at("requestState").get<std::string>(), binding);
            round = claims.round;
            const auto pending = claims.private_payload.at("inputRequests");
            for (auto response = responses.begin(); response != responses.end(); ++response) {
                if (!pending.contains(response.key()) || !response.value().is_object()) {
                    throw std::invalid_argument("Invalid elicitation response");
                }
                const auto input_method = pending.at(response.key()).value(
                    "method", std::string{});
                if (input_method == "roots/list") {
                    (void)validate_roots_result(response.value());
                    continue;
                }
                if (input_method == "sampling/createMessage") {
                    (void)validate_sampling_result(response.value(),
                                                    task_max_result_bytes_);
                    continue;
                }
                if (input_method != "elicitation/create" ||
                    !response.value().contains("action") ||
                    !response.value()["action"].is_string()) {
                    throw std::invalid_argument("Invalid elicitation response");
                }
                const auto action = response.value()["action"].get<std::string>();
                if (action != "accept" && action != "decline" && action != "cancel") {
                    throw std::invalid_argument("Invalid elicitation action");
                }
                const auto& input_params = pending.at(response.key()).at("params");
                if (action == "accept" &&
                    input_params.value("mode", std::string("form")) == "form") {
                    const auto validator = schema_validator_->compile(
                        input_params.at("requestedSchema"), schema_limits_);
                    if (!response.value().contains("content") ||
                        validator->validate(response.value().at("content"))) {
                        throw std::invalid_argument("Invalid elicitation response content");
                    }
                }
            }
            operation_context.set_state(claims.private_payload.at("state"));
            operation_context.internal_state_ =
                claims.private_payload.value("sdkState", nlohmann::json::object());
            operation_context.sampling_tool_iterations_ =
                operation_context.internal_state_.value("samplingToolIterations",
                                                        std::size_t{0});
        } else if (!responses.empty()) {
            throw std::invalid_argument("inputResponses requires requestState");
        }
        operation_context.set_request_state(
            request.params.value("requestState", std::string{}));
        operation_context.set_input_responses(std::move(responses));
    } catch (const std::exception&) {
        return core::ErrorResponse{request.id,
            core::protocol_error(core::ErrorCode::invalid_params,
                                 "Invalid operation continuation")};
    }

    core::Message handled;
    try {
        handled = handler(request, operation_context);
    } catch (const PendingInputRequest& pending) {
        handled = core::ResultResponse{
            request.id,
            {{"resultType", "input_required"},
             {"inputRequests", pending.requests},
             {"privateState", operation_context.state()}}};
    } catch (const MissingClientCapability& missing) {
        return missing_client_capability(request.id, operation_context.modern_protocol_,
                                         missing.capability);
    } catch (const std::exception&) {
        return core::ErrorResponse{request.id,
            core::protocol_error(core::ErrorCode::internal_error,
                                 "Request handler failed")};
    }
    if (const auto* error = std::get_if<core::ErrorResponse>(&handled)) return *error;
    const auto* completed = std::get_if<core::ResultResponse>(&handled);
    if (completed == nullptr || !completed->result.is_object()) {
        return core::ErrorResponse{request.id,
            core::protocol_error(core::ErrorCode::internal_error,
                                 "Request handler returned an invalid result")};
    }
    auto result = completed->result;

    if (result.value("resultType", std::string{}) == "input_required") {
        try {
            const auto requests = result.value("inputRequests", nlohmann::json::object());
            if (!requests.is_object() || requests.empty()) {
                throw std::invalid_argument("inputRequests must be a non-empty object");
            }
            const auto elicitation = capabilities.value("elicitation", nlohmann::json::object());
            for (auto input = requests.begin(); input != requests.end(); ++input) {
                if (input.key().empty() || !input.value().is_object() ||
                    !input.value().contains("params") || !input.value()["params"].is_object()) {
                    throw std::invalid_argument("Unsupported input request");
                }
                const auto input_method = input.value().value("method", std::string{});
                if (input_method == "roots/list" ||
                    input_method == "sampling/createMessage") {
                    const auto capability = input_method == "roots/list"
                        ? "roots" : "sampling";
                    if (!capabilities.contains(capability) ||
                        !capabilities[capability].is_object()) {
                        return missing_client_capability(request.id, !version.empty(),
                                                         capability);
                    }
                    if (input_method == "sampling/createMessage") {
                        validate_sampling_request(input.value()["params"]);
                        if ((input.value()["params"].contains("tools") ||
                             input.value()["params"].contains("toolChoice")) &&
                            (!capabilities["sampling"].contains("tools") ||
                             !capabilities["sampling"]["tools"].is_object())) {
                            return missing_client_capability(request.id, !version.empty(),
                                                             "sampling.tools");
                        }
                    }
                    binding.input_request_ids.push_back(input.key());
                    continue;
                }
                if (input_method != "elicitation/create") {
                    throw std::invalid_argument("Unsupported input request method");
                }
                const auto& input_params = input.value()["params"];
                const auto mode = input_params.value("mode", std::string("form"));
                if (mode != "form" && mode != "url") {
                    throw std::invalid_argument("Invalid elicitation mode");
                }
                if (!elicitation.is_object() || !elicitation.contains(mode) ||
                    !elicitation[mode].is_object()) {
                    return core::ErrorResponse{request.id,
                        core::protocol_error(
                            core::ErrorCode::missing_required_client_capability,
                            "Client does not support the required elicitation mode",
                            {{"requiredCapabilities", {{"elicitation", {{mode, nlohmann::json::object()}}}}}})};
                }
                if (mode == "form") {
                    core::validate_elicitation_form_schema(input_params.at("requestedSchema"));
                    (void)schema_validator_->compile(input_params.at("requestedSchema"),
                                                     schema_limits_);
                } else if (!input_params.contains("url") ||
                           !input_params["url"].is_string() ||
                           !input_params["url"].get<std::string>().starts_with("https://")) {
                    throw std::invalid_argument("URL elicitation requires HTTPS");
                }
                binding.input_request_ids.push_back(input.key());
            }
            if (round >= max_mrtr_rounds_) {
                return core::ErrorResponse{request.id,
                    core::protocol_error(core::ErrorCode::invalid_params,
                                         "TooManyRounds: continuation limit reached")};
            }
            binding.round = round + 1;
            binding.private_payload = {
                {"state", result.value("privateState", operation_context.state())},
                {"sdkState", operation_context.internal_state_},
                {"inputRequests", requests}};
            result.erase("privateState");
            result["requestState"] = codec->issue(binding);
        } catch (const std::exception&) {
            return core::ErrorResponse{request.id,
                core::protocol_error(core::ErrorCode::internal_error,
                                     "Invalid input-required request result")};
        }
    } else if (!version.empty()) {
        result["resultType"] = "complete";
        result["_meta"] = {{"io.modelcontextprotocol/serverInfo",
                            {{"name", info_.name}, {"title", info_.title},
                             {"version", info_.version}}}};
    }
    return core::ResultResponse{request.id, std::move(result)};
}

core::Message Server::handle_message(const core::Message& message, ToolContext* context) {
    return std::visit(
        [this, context](const auto& value) -> core::Message {
            using T = std::decay_t<decltype(value)>;
            if constexpr (std::is_same_v<T, core::Request>) {
                auto response = handle_request(value, context);
                if (context == nullptr || !context->can_request_input() ||
                    !request_protocol_version(value.params).empty()) {
                    return response;
                }
                try {
                    for (std::size_t round = 0; round <= max_mrtr_rounds_; ++round) {
                        const auto* result = std::get_if<core::ResultResponse>(&response);
                        if (result == nullptr ||
                            result->result.value("resultType", std::string{}) != "input_required") {
                            return response;
                        }
                        auto retry = value;
                        retry.params["requestState"] = result->result.at("requestState");
                        auto responses = nlohmann::json::object();
                        const auto requests = result->result.value("inputRequests", nlohmann::json::object());
                        for (auto input = requests.begin(); input != requests.end(); ++input) {
                            auto legacy_input = input.value();
                            if (legacy_input.value("method", std::string{}) == "elicitation/create" &&
                                legacy_input["params"].value("mode", std::string("form")) == "url") {
                                legacy_input["params"]["elicitationId"] = input.key();
                            }
                            responses[input.key()] = context->request_input(legacy_input);
                        }
                        retry.params["inputResponses"] = std::move(responses);
                        context->sampling_request_index_ = 0;
                        context->roots_request_index_ = 0;
                        response = handle_request(retry, context);
                    }
                    return core::ErrorResponse{value.id,
                        core::protocol_error(core::ErrorCode::invalid_params,
                                             "TooManyRounds: legacy input continuation limit reached")};
                } catch (const std::exception&) {
                    return core::ErrorResponse{value.id,
                        core::protocol_error(core::ErrorCode::internal_error,
                                             "Legacy input request failed or timed out")};
                }
            } else if constexpr (std::is_same_v<T, core::Notification>) {
                return handle_notification(value);
            } else {
                return value;
            }
        },
        message);
}

}  // namespace cppmcp