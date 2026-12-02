// SPDX-License-Identifier: MIT
#include "cppmcp/client.hpp"

#include <algorithm>
#include <cstdint>
#include <exception>
#include <set>
#include <stdexcept>

namespace cppmcp {

ClientCache::ClientCache(std::size_t max_entries) : max_entries_(max_entries) {
    if (max_entries_ == 0) {
        throw std::invalid_argument("client cache requires a positive entry limit");
    }
}

std::optional<nlohmann::json> ClientCache::get(std::string_view key) {
    std::lock_guard lock(mutex_);
    const auto found = entries_.find(std::string(key));
    if (found == entries_.end()) return std::nullopt;
    if (std::chrono::steady_clock::now() >= found->second.expires) {
        entries_.erase(found);
        return std::nullopt;
    }
    return found->second.value;
}

void ClientCache::put(std::string key, nlohmann::json value,
                      std::chrono::milliseconds ttl) {
    if (key.empty()) throw std::invalid_argument("client cache key must not be empty");
    std::lock_guard lock(mutex_);
    if (ttl.count() <= 0) {
        entries_.erase(key);
        return;
    }
    const auto now = std::chrono::steady_clock::now();
    for (auto it = entries_.begin(); it != entries_.end();) {
        if (now >= it->second.expires) it = entries_.erase(it);
        else ++it;
    }
    if (!entries_.contains(key) && entries_.size() >= max_entries_) {
        entries_.erase(entries_.begin());
    }
    entries_.insert_or_assign(std::move(key),
                              Entry{std::move(value), now + ttl});
}

void ClientCache::erase(std::string_view key) {
    std::lock_guard lock(mutex_);
    entries_.erase(std::string(key));
}

void ClientCache::clear() {
    std::lock_guard lock(mutex_);
    entries_.clear();
}

std::size_t ClientCache::size() const {
    std::lock_guard lock(mutex_);
    return entries_.size();
}

Client::Client(ClientInfo info, NegotiationPolicy policy, ClientOptions options)
    : info_(std::move(info)), policy_(policy), options_(std::move(options)) {
    if (options_.sampling_limits.max_tokens == 0 ||
        options_.sampling_limits.max_messages == 0 ||
        options_.sampling_limits.max_message_bytes == 0 ||
        options_.sampling_limits.requests_per_minute == 0) {
        throw std::invalid_argument("sampling limits must be positive");
    }
}

Client::~Client() {
    close();
}

void Client::connect(std::shared_ptr<cppmcp::core::ITransport> transport) {
    if (connection_) connection_->close();

    legacy_transport_ = policy_ == NegotiationPolicy::legacy_only ||
                        policy_ == NegotiationPolicy::legacy_sse_only;
    transport_ = std::move(transport);
    connection_ = std::make_shared<cppmcp::core::Connection>(transport_);
    connection_->set_request_handler([this](const core::Request& request) {
        handle_server_request(request);
    });
    connection_->set_notification_handler(
        [this](const core::Notification& notification) {
            handle_server_notification(notification);
        });
    connection_->start();
}

void Client::close() {
    std::lock_guard<std::mutex> update_lock(resource_subscription_update_mutex_);
    for (const auto& close_listen : listen_closers_) {
        close_listen();
    }
    listen_closers_.clear();
    {
        std::lock_guard<std::mutex> lock(resource_subscription_mutex_);
        resource_listen_handle_.reset();
        resource_callbacks_.clear();
    }
    if (connection_) {
        connection_->close();
    }
}

void Client::set_elicitation_handler(ElicitationHandler handler,
                                    std::size_t max_rounds) {
    std::lock_guard<std::mutex> lock(elicitation_handler_mutex_);
    elicitation_handler_ = std::move(handler);
    elicitation_max_rounds_ = max_rounds;
}

void Client::cancel(const cppmcp::core::RequestId& request_id) {
    if (!connection_) {
        throw std::runtime_error("client is not connected");
    }
    connection_->cancel(request_id);
}

void Client::notify_roots_list_changed() {
    if (!connection_) throw std::runtime_error("client is not connected");
    if (!legacy_transport_ || !options_.roots_provider) {
        throw std::logic_error(
            "roots list-changed notifications require a legacy session and roots provider");
    }
    transport_->send(core::Notification{"notifications/roots/list_changed", {}});
}

void Client::handle_server_notification(const core::Notification& notification) {
    if (notification.method == "notifications/resources/updated" ||
        notification.method == "notifications/resources/list_changed" ||
        notification.method == "notifications/prompts/list_changed") {
        cache_.clear();
    }
    if (notification.method == "notifications/progress") {
        const auto token = notification.params.find("progressToken");
        if (token == notification.params.end() || !token->is_string()) {
            return;
        }
        std::function<void(double, std::optional<double>, std::optional<std::string>)> callback;
        {
            std::lock_guard<std::mutex> lock(tool_callbacks_mutex_);
            const auto active = active_tool_calls_.find(token->get<std::string>());
            if (active != active_tool_calls_.end()) {
                callback = active->second.options.on_progress;
            }
        }
        if (callback) {
            const auto progress = notification.params.value("progress", 0.0);
            std::optional<double> total;
            if (notification.params.contains("total") &&
                notification.params["total"].is_number()) {
                total = notification.params["total"].get<double>();
            }
            std::optional<std::string> message;
            if (notification.params.contains("message") &&
                notification.params["message"].is_string()) {
                message = notification.params["message"].get<std::string>();
            }
            callback(progress, total, message);
        }
        return;
    }

    if (notification.method == "notifications/message") {
        const auto level = notification.params.value("level", std::string{});
        const auto logger = notification.params.value("logger", std::string{});
        const auto data = notification.params.value("data", nlohmann::json{});
        std::vector<std::function<void(const std::string&, const std::string&,
                                       const nlohmann::json&)>> callbacks;
        {
            std::lock_guard<std::mutex> lock(tool_callbacks_mutex_);
            for (const auto& [_, active] : active_tool_calls_) {
                if (!active.options.log_level.empty() && active.options.on_log) {
                    callbacks.push_back(active.options.on_log);
                }
            }
        }
        for (const auto& callback : callbacks) {
            callback(level, logger, data);
        }
    }
}

void Client::handle_server_request(const core::Request& request) {
    nlohmann::json result;
    try {
        CallToolOptions options;
        {
            std::lock_guard<std::mutex> lock(tool_callbacks_mutex_);
            const bool standalone = request.method == "sampling/createMessage" ||
                                    request.method == "roots/list";
            if (active_tool_calls_.size() == 1) {
                auto& active = active_tool_calls_.begin()->second;
                if (++active.input_requests > active.options.max_rounds) {
                    throw std::runtime_error(
                        "TooManyRounds: legacy input request limit reached");
                }
                options = active.options;
            } else if (!standalone || !active_tool_calls_.empty()) {
                throw std::runtime_error("Ambiguous legacy input request");
            }
        }
        const auto id = std::visit([](const auto& value) -> std::string {
            if constexpr (std::is_same_v<std::decay_t<decltype(value)>, std::string>) return value;
            else return std::to_string(value);
        }, request.id);
        const nlohmann::json input{{"method", request.method}, {"params", request.params}};
        if (request.method == "sampling/createMessage") {
            result = sample(request.params);
        } else if (request.method == "roots/list") {
            result = {{"roots", list_client_roots()}};
        } else if (options.on_input) {
            result = options.on_input(id, input);
        } else if (request.method == "elicitation/create" && options.on_elicit) {
            const auto mode = request.params.value("mode", std::string("form"));
            if (mode == "form") core::validate_elicitation_form_schema(request.params.at("requestedSchema"));
            else if (mode != "url" || !options.allow_url_elicitation) throw std::runtime_error("Unsupported elicitation mode");
            result = options.on_elicit(id, input);
        } else {
            throw std::runtime_error("No handler for legacy input request");
        }
    } catch (...) {
        transport_->send(core::ErrorResponse{request.id,
            core::protocol_error(core::ErrorCode::invalid_params, "Input request rejected")});
        throw;
    }
    transport_->send(core::ResultResponse{request.id, std::move(result)});
}

nlohmann::json Client::discover() {
    if (!connection_) {
        throw std::runtime_error("client is not connected");
    }
    auto future = connection_->send_request("server/discover", {{"_meta", {{"io.modelcontextprotocol/protocolVersion", "2026-07-28"}, {"io.modelcontextprotocol/clientCapabilities", nlohmann::json::object()}, {"io.modelcontextprotocol/clientInfo", {{"name", info_.name}, {"title", info_.title}, {"version", info_.version}}}}}});
    return future.get();
}

nlohmann::json Client::list_tools() {
    if (!connection_) {
        throw std::runtime_error("client is not connected");
    }
    auto future = connection_->send_request("tools/list", {{"_meta", {{"io.modelcontextprotocol/protocolVersion", "2026-07-28"}, {"io.modelcontextprotocol/clientCapabilities", nlohmann::json::object()}, {"io.modelcontextprotocol/clientInfo", {{"name", info_.name}, {"title", info_.title}, {"version", info_.version}}}}}});
    return future.get();
}

nlohmann::json Client::feature_request(const std::string& method,
                                       nlohmann::json params) {
    if (!connection_) {
        throw std::runtime_error("client is not connected");
    }
    if (!params.is_object()) {
        throw std::invalid_argument("feature request parameters must be an object");
    }
    auto& meta = params["_meta"];
    if (!meta.is_object()) meta = nlohmann::json::object();
    if (!legacy_transport_) {
        meta["io.modelcontextprotocol/protocolVersion"] = "2026-07-28";
    } else {
        meta.erase("io.modelcontextprotocol/protocolVersion");
        meta.erase("io.modelcontextprotocol/clientCapabilities");
    }
    meta["io.modelcontextprotocol/clientInfo"] = {
        {"name", info_.name}, {"title", info_.title}, {"version", info_.version}};
    auto capabilities = nlohmann::json::object();
    if (options_.sampling_handler && options_.sampling_approver) {
        capabilities["sampling"] = options_.sampling_tools
            ? nlohmann::json{{"tools", nlohmann::json::object()}}
            : nlohmann::json::object();
    }
    if (options_.roots_provider) capabilities["roots"] = {{"listChanged", true}};
    meta["io.modelcontextprotocol/clientCapabilities"] = std::move(capabilities);
    if (legacy_transport_) meta.erase("io.modelcontextprotocol/clientCapabilities");
    const auto key = method + "|" + params.dump();
    if (const auto cached = cache_.get(key)) return *cached;

    auto result = connection_->send_request(method, params).get();
    if (result.is_object() && result.contains("ttlMs") &&
        result["ttlMs"].is_number_integer()) {
        const auto ttl_ms = result["ttlMs"].get<std::int64_t>();
        if (ttl_ms > 0) {
            cache_.put(key, result, std::chrono::milliseconds(ttl_ms));
        }
    }
    return result;
}

nlohmann::json Client::list_prompts(std::optional<std::string> cursor) {
    auto params = nlohmann::json::object();
    if (cursor) params["cursor"] = std::move(*cursor);
    return feature_request("prompts/list", std::move(params));
}

std::vector<nlohmann::json> Client::list_all_prompts() {
    return list_all("prompts/list", "prompts");
}

nlohmann::json Client::get_prompt(const std::string& name,
                                  const nlohmann::json& arguments) {
    if (name.empty() || !arguments.is_object()) {
        throw std::invalid_argument("prompt request requires a name and object arguments");
    }
    return feature_request_with_elicitation(
        "prompts/get", {{"name", name}, {"arguments", arguments}});
}

nlohmann::json Client::list_resources(std::optional<std::string> cursor) {
    auto params = nlohmann::json::object();
    if (cursor) params["cursor"] = std::move(*cursor);
    return feature_request("resources/list", std::move(params));
}

std::vector<nlohmann::json> Client::list_all_resources() {
    return list_all("resources/list", "resources");
}

nlohmann::json Client::list_resource_templates(
    std::optional<std::string> cursor) {
    auto params = nlohmann::json::object();
    if (cursor) params["cursor"] = std::move(*cursor);
    return feature_request("resources/templates/list", std::move(params));
}

nlohmann::json Client::read_resource(const std::string& uri) {
    if (uri.empty()) throw std::invalid_argument("resource URI must not be empty");
    return feature_request_with_elicitation("resources/read", {{"uri", uri}});
}

nlohmann::json Client::feature_request_with_elicitation(
    const std::string& method, nlohmann::json params) {
    if (!connection_) {
        throw std::runtime_error("client is not connected");
    }

    ElicitationHandler handler;
    std::size_t max_rounds = 0;
    {
        std::lock_guard<std::mutex> lock(elicitation_handler_mutex_);
        handler = elicitation_handler_;
        max_rounds = std::max<std::size_t>(10, elicitation_max_rounds_);
    }
    if (!params.is_object()) {
        throw std::invalid_argument("feature request parameters must be an object");
    }
    auto& meta = params["_meta"];
    if (!meta.is_object()) meta = nlohmann::json::object();
    if (!legacy_transport_) {
        meta["io.modelcontextprotocol/protocolVersion"] = "2026-07-28";
    } else {
        meta.erase("io.modelcontextprotocol/protocolVersion");
        meta.erase("io.modelcontextprotocol/clientCapabilities");
    }
    meta["io.modelcontextprotocol/clientInfo"] = {
        {"name", info_.name}, {"title", info_.title}, {"version", info_.version}};
    auto capabilities = nlohmann::json::object();
    if (handler) capabilities["elicitation"] = {{"form", nlohmann::json::object()}};
    if (options_.sampling_handler && options_.sampling_approver) {
        capabilities["sampling"] = options_.sampling_tools
            ? nlohmann::json{{"tools", nlohmann::json::object()}}
            : nlohmann::json::object();
    }
    if (options_.roots_provider) capabilities["roots"] = {{"listChanged", true}};
    meta["io.modelcontextprotocol/clientCapabilities"] = std::move(capabilities);
    if (legacy_transport_) meta.erase("io.modelcontextprotocol/clientCapabilities");

    const auto original_params = params;
    for (std::size_t round = 0;; ++round) {
        auto result = connection_->send_request(method, params).get();
        if (result.value("resultType", std::string("complete")) != "input_required") {
            return result;
        }

        const auto requests = result.value("inputRequests", nlohmann::json::object());
        if (!requests.is_object() ||
            (!result.contains("inputRequests") && !result.contains("requestState")) ||
            (result.contains("requestState") && !result["requestState"].is_string())) {
            throw std::runtime_error("Invalid input-required result");
        }
        if (round >= max_rounds) {
            throw std::runtime_error(
                "TooManyRounds: feature request exceeded its elicitation round limit");
        }

        nlohmann::json responses = nlohmann::json::object();
        for (auto item = requests.begin(); item != requests.end(); ++item) {
            const auto input_method = item.value().value("method", std::string{});
            if (input_method == "sampling/createMessage") {
                responses[item.key()] = sample(item.value().value(
                    "params", nlohmann::json::object()));
            } else if (input_method == "roots/list") {
                responses[item.key()] = {{"roots", list_client_roots()}};
            } else if (input_method == "elicitation/create" && handler) {
                const auto& input_params = item.value().at("params");
                if (input_params.value("mode", std::string("form")) != "form") {
                    throw std::runtime_error("Unsupported elicitation mode");
                }
                core::validate_elicitation_form_schema(
                    input_params.at("requestedSchema"));
                responses[item.key()] = handler(item.key(), item.value());
            } else {
                throw std::runtime_error("No handler for input request method");
            }
        }

        params = original_params;
        if (!responses.empty()) {
            params["inputResponses"] = std::move(responses);
        }
        if (result.contains("requestState")) {
            params["requestState"] = result["requestState"];
        }
    }
}

nlohmann::json Client::complete(const nlohmann::json& params) {
    if (!params.is_object()) {
        throw std::invalid_argument("completion parameters must be an object");
    }
    return feature_request("completion/complete", params);
}

ClientCache& Client::cache() noexcept {
    return cache_;
}

std::vector<nlohmann::json> Client::list_all(const std::string& method,
                                             std::string_view collection) {
    std::vector<nlohmann::json> items;
    std::set<std::string> seen_cursors;
    std::optional<std::string> cursor;
    for (std::size_t page = 0; page < 10'000; ++page) {
        auto params = nlohmann::json::object();
        if (cursor) params["cursor"] = *cursor;
        const auto result = feature_request(method, std::move(params));
        const auto values = result.find(collection);
        if (values == result.end() || !values->is_array()) {
            throw std::runtime_error("feature list response is missing its collection");
        }
        items.insert(items.end(), values->begin(), values->end());
        const auto next = result.find("nextCursor");
        if (next == result.end()) return items;
        if (!next->is_string() || next->get_ref<const std::string&>().empty() ||
            !seen_cursors.insert(next->get<std::string>()).second) {
            throw std::runtime_error("feature list returned an invalid or repeated cursor");
        }
        cursor = next->get<std::string>();
    }
    throw std::runtime_error("feature list exceeded the maximum page count");
}

nlohmann::json Client::call_tool(const std::string& name, const nlohmann::json& args) {
    return call_tool(name, args, CallToolOptions{});
}

nlohmann::json Client::call_tool(const std::string& name, const nlohmann::json& args,
                                 CallToolOptions options) {
    if (!connection_) {
        throw std::runtime_error("client is not connected");
    }
    const auto call_id = "call-" + std::to_string(
        next_progress_token_.fetch_add(1, std::memory_order_relaxed));
    std::unique_lock<std::mutex> logging_guard(logging_tool_call_mutex_, std::defer_lock);
    if (!options.log_level.empty()) logging_guard.lock();
    std::unique_lock<std::mutex> legacy_guard(legacy_tool_call_mutex_, std::defer_lock);
    if (legacy_transport_) legacy_guard.lock();
    if (!options.client_capabilities.is_object() || options.timeout.count() <= 0) {
        throw std::invalid_argument("Tool call requires object capabilities and a positive timeout");
    }
    auto client_capabilities = options.client_capabilities;
    if (options.enable_tasks || options_.enable_tasks) {
        client_capabilities["extensions"]["io.modelcontextprotocol/tasks"] =
            nlohmann::json::object();
    }
    if (options_.sampling_handler && options_.sampling_approver) {
        client_capabilities["sampling"] = options_.sampling_tools
            ? nlohmann::json{{"tools", nlohmann::json::object()}}
            : nlohmann::json::object();
    } else {
        client_capabilities.erase("sampling");
    }
    if (options_.roots_provider ||
        (options.on_input && options.client_capabilities.contains("roots"))) {
        client_capabilities["roots"] = {{"listChanged", true}};
    } else {
        client_capabilities.erase("roots");
    }
    if (options.on_elicit) {
        client_capabilities["elicitation"] = {{"form", nlohmann::json::object()}};
        if (options.allow_url_elicitation) {
            client_capabilities["elicitation"]["url"] = nlohmann::json::object();
        }
    }
    nlohmann::json meta = {
        {"io.modelcontextprotocol/clientInfo",
         {{"name", info_.name}, {"title", info_.title}, {"version", info_.version}}},
    };
    if (!legacy_transport_) {
        meta["io.modelcontextprotocol/protocolVersion"] = "2026-07-28";
        meta["io.modelcontextprotocol/clientCapabilities"] =
            std::move(client_capabilities);
    }
    if (!options.log_level.empty()) {
        meta["io.modelcontextprotocol/logLevel"] = options.log_level;
    }
    if (options.on_progress) {
        meta["progressToken"] = call_id;
    }
    {
        std::lock_guard<std::mutex> lock(tool_callbacks_mutex_);
        active_tool_calls_.emplace(call_id, ActiveToolCall{options, 0});
    }
    try {
        nlohmann::json request_params = {
            {"name", name}, {"arguments", args}, {"_meta", std::move(meta)}};
        const auto original_params = request_params;
        const auto deadline = std::chrono::steady_clock::now() + options.timeout;
        for (std::size_t round = 0;; ++round) {
            const auto remaining = std::chrono::duration_cast<std::chrono::milliseconds>(
                deadline - std::chrono::steady_clock::now());
            if (remaining.count() <= 0) {
                throw std::runtime_error("Tool call timed out during input continuation");
            }
            auto future = connection_->send_request("tools/call", request_params,
                                                    remaining);
            auto result = future.get();
            if (result.value("resultType", std::string("complete")) != "input_required") {
                std::lock_guard<std::mutex> lock(tool_callbacks_mutex_);
                active_tool_calls_.erase(call_id);
                return result;
            }
            const auto requests = result.value("inputRequests", nlohmann::json::object());
            if (!requests.is_object() ||
                (!result.contains("inputRequests") && !result.contains("requestState")) ||
                (result.contains("requestState") && !result["requestState"].is_string())) {
                throw std::runtime_error("Invalid input-required result");
            }
            bool can_handle_requests = requests.is_object();
            for (auto item = requests.begin(); can_handle_requests &&
                 item != requests.end(); ++item) {
                const auto input_method = item.value().value("method", std::string{});
                if (input_method == "sampling/createMessage") {
                    can_handle_requests = options_.sampling_handler &&
                                          options_.sampling_approver;
                } else if (input_method == "roots/list") {
                    can_handle_requests = static_cast<bool>(options_.roots_provider) ||
                                          static_cast<bool>(options.on_input);
                } else if (input_method == "elicitation/create") {
                    can_handle_requests = static_cast<bool>(options.on_elicit) ||
                                          static_cast<bool>(options.on_input);
                } else {
                    can_handle_requests = static_cast<bool>(options.on_input);
                }
            }
            if (!requests.empty() && !can_handle_requests) {
                std::lock_guard lock(tool_callbacks_mutex_);
                active_tool_calls_.erase(call_id);
                return result;
            }
            if (round >= options.max_rounds) {
                throw std::runtime_error("TooManyRounds: tool call exceeded its elicitation round limit");
            }

            nlohmann::json responses = nlohmann::json::object();
            for (auto item = requests.begin(); item != requests.end(); ++item) {
                if (item.value().value("method", std::string{}) ==
                    "sampling/createMessage") {
                    responses[item.key()] = sample(item.value().value(
                        "params", nlohmann::json::object()));
                } else if (item.value().value("method", std::string{}) == "roots/list") {
                    responses[item.key()] = options_.roots_provider
                        ? nlohmann::json{{"roots", list_client_roots()}}
                        : options.on_input(item.key(), item.value());
                } else if (options.on_input) {
                    responses[item.key()] = options.on_input(item.key(), item.value());
                } else if (item.value().value("method", std::string{}) == "elicitation/create") {
                    const auto& params = item.value().at("params");
                    const auto mode = params.value("mode", std::string("form"));
                    if (mode == "form") {
                        core::validate_elicitation_form_schema(params.at("requestedSchema"));
                    } else if (mode != "url" || !options.allow_url_elicitation) {
                        throw std::runtime_error("Unsupported elicitation mode");
                    }
                    responses[item.key()] = options.on_elicit(item.key(), item.value());
                } else {
                    throw std::runtime_error("No handler for input request method");
                }
            }
            request_params = original_params;
            if (!responses.empty()) {
                request_params["inputResponses"] = std::move(responses);
            }
            if (result.contains("requestState")) {
                request_params["requestState"] = result["requestState"];
            }
        }
    } catch (...) {
        std::lock_guard<std::mutex> lock(tool_callbacks_mutex_);
        active_tool_calls_.erase(call_id);
        throw;
    }
}

ToolOutcome Client::call_tool_outcome(const std::string& name,
                                      const nlohmann::json& args,
                                      CallToolOptions options) {
    options.enable_tasks = true;
    const auto task_options = options;
    const auto result = call_tool(name, args, std::move(options));
    if (result.value("resultType", std::string{}) != "task") {
        return result;
    }
    const auto id = result.value("taskId", std::string{});
    if (id.empty()) throw std::runtime_error("Task creation result has no taskId");
    const auto poll_ms = result.value("pollIntervalMs", std::int64_t{250});
    if (poll_ms <= 0) throw std::runtime_error("Task creation result has invalid pollIntervalMs");
    TaskHandle::InputHandler input_handler = [this, task_options](
        const std::string& input_id, const nlohmann::json& request) {
        const auto method = request.value("method", std::string{});
        if (method == "sampling/createMessage") {
            return sample(request.value("params", nlohmann::json::object()));
        }
        if (method == "roots/list") return nlohmann::json{{"roots", list_client_roots()}};
        if (task_options.on_input) return task_options.on_input(input_id, request);
        if (task_options.on_elicit && method == "elicitation/create") {
            return task_options.on_elicit(input_id, request);
        }
        ElicitationHandler handler;
        {
            std::lock_guard lock(elicitation_handler_mutex_);
            handler = elicitation_handler_;
        }
        if (!handler) throw std::runtime_error("No elicitation handler is registered for task input");
        return handler(input_id, request);
    };
    return TaskHandle(id,
        [this](const std::string& method, const nlohmann::json& params) {
            return task_request(method, params);
        },
        std::move(input_handler), std::chrono::milliseconds(poll_ms));
}

nlohmann::json Client::sample(const nlohmann::json& params) {
    if (!options_.sampling_handler || !options_.sampling_approver) {
        throw std::runtime_error("Sampling is unavailable without a handler and approver");
    }
    if (!params.is_object() || !params.contains("messages") ||
        !params["messages"].is_array() || params["messages"].empty() ||
        params["messages"].size() > options_.sampling_limits.max_messages) {
        throw std::invalid_argument("Sampling request exceeds message count limits");
    }
    if (params.contains("tools") && !options_.sampling_tools) {
        throw std::runtime_error("Sampling tool use was not enabled by the client");
    }
    auto bounded = params;
    if (!bounded.contains("maxTokens") || !bounded["maxTokens"].is_number_integer() ||
        bounded["maxTokens"].get<std::int64_t>() <= 0) {
        throw std::invalid_argument("Sampling maxTokens must be a positive integer");
    }
    bounded["maxTokens"] = std::min<std::uint64_t>(
        bounded["maxTokens"].get<std::uint64_t>(),
        options_.sampling_limits.max_tokens);
    if (bounded["messages"].dump().size() > options_.sampling_limits.max_message_bytes) {
        throw std::length_error("Sampling messages exceed the configured size limit");
    }

    const auto now = std::chrono::steady_clock::now();
    {
        std::lock_guard lock(sampling_mutex_);
        std::erase_if(sampling_requests_, [now](const auto timestamp) {
            return now - timestamp >= std::chrono::minutes(1);
        });
        if (sampling_requests_.size() >=
            options_.sampling_limits.requests_per_minute) {
            throw std::runtime_error("Sampling rate limit exceeded");
        }
        sampling_requests_.push_back(now);
    }
    const SamplingRequest request{std::move(bounded)};
    if (!options_.sampling_approver->approve(request)) {
        throw std::runtime_error("Sampling request was denied");
    }
    return validate_sampling_result(options_.sampling_handler(request).value,
                                    options_.sampling_limits.max_message_bytes).value;
}

nlohmann::json Client::list_client_roots() const {
    if (!options_.roots_provider) {
        throw std::runtime_error("Roots are unavailable without a provider");
    }
    auto roots = options_.roots_provider();
    auto value = nlohmann::json{{"roots", roots_to_json(roots)}};
    (void)validate_roots_result(value);
    return value["roots"];
}

nlohmann::json Client::call_tool_and_wait(const std::string& name,
                                          const nlohmann::json& args,
                                          CallToolOptions options,
                                          std::chrono::milliseconds timeout) {
    auto outcome = call_tool_outcome(name, args, std::move(options));
    if (auto* task = std::get_if<TaskHandle>(&outcome)) return task->wait(timeout);
    return std::get<nlohmann::json>(std::move(outcome));
}

nlohmann::json Client::task_request(const std::string& method,
                                    const nlohmann::json& params) {
    if (!connection_) throw std::runtime_error("client is not connected");
    auto request_params = params;
    if (!request_params.is_object()) {
        throw std::invalid_argument("task request parameters must be an object");
    }
    request_params["_meta"] = {
        {"io.modelcontextprotocol/protocolVersion", "2026-07-28"},
        {"io.modelcontextprotocol/clientCapabilities",
         {{"extensions", {{"io.modelcontextprotocol/tasks", nlohmann::json::object()}}}}},
        {"io.modelcontextprotocol/clientInfo",
         {{"name", info_.name}, {"title", info_.title}, {"version", info_.version}}}};
    return connection_->send_request(method, std::move(request_params)).get();
}

nlohmann::json Client::ping() {
    if (!connection_) {
        throw std::runtime_error("client is not connected");
    }
    auto future = connection_->send_request("ping", {{"_meta", {{"io.modelcontextprotocol/protocolVersion", "2026-07-28"}, {"io.modelcontextprotocol/clientCapabilities", nlohmann::json::object()}, {"io.modelcontextprotocol/clientInfo", {{"name", info_.name}, {"title", info_.title}, {"version", info_.version}}}}}});
    return future.get();
}

}  // namespace cppmcp
