// SPDX-License-Identifier: MIT
#include "cppmcp/apps/host/bridge.hpp"

#include <chrono>
#include <cstring>
#include <iostream>
#include <stdexcept>
#include <thread>
#include <unistd.h>

namespace cppmcp {

std::optional<apps::UiLaunch> Client::resolve_ui(const std::string& tool_name,
                                                  std::size_t max_resource_bytes) {
    const auto tools = list_tools();
    if (!tools.contains("tools") || !tools["tools"].is_array()) return std::nullopt;
    nlohmann::json tool;
    for (const auto& entry : tools["tools"]) {
        if (entry.value("name", std::string{}) == tool_name) {
            tool = entry;
            break;
        }
    }
    if (tool.empty()) return std::nullopt;
    const auto meta = tool.find("_meta");
    if (meta == tool.end() || !meta->is_object() ||
        !meta->contains("ui") || !(*meta)["ui"].is_object()) return std::nullopt;
    const auto ui = (*meta)["ui"];
    if (!ui.contains("resourceUri") || !ui["resourceUri"].is_string()) return std::nullopt;
    const auto uri = ui["resourceUri"].get<std::string>();
    if (uri.rfind("ui://", 0) != 0) return std::nullopt;

    apps::UiLaunch launch;
    launch.tool = tool;
    launch.resource_uri = uri;
    launch.visibility = ui.value("visibility", nlohmann::json::array({"model","app"}))
                            .get<std::vector<std::string>>();

    const std::string cache_key = "ui-resource:" + uri;
    nlohmann::json read;
    if (auto cached = cache().get(cache_key)) read = std::move(*cached);
    else {
        read = read_resource(uri);
        if (read.contains("ttlMs") && read["ttlMs"].is_number_integer()) {
            cache().put(cache_key, read,
                        std::chrono::milliseconds(read["ttlMs"].get<std::int64_t>()));
        }
    }
    if (!read.contains("contents") || !read["contents"].is_array() ||
        read["contents"].empty()) return std::nullopt;
    const auto& content = read["contents"][0];
    if (content.value("mimeType", std::string{}) != apps::kAppMimeType) return std::nullopt;
    if (!content.contains("text") || !content["text"].is_string()) return std::nullopt;
    launch.html = content["text"].get<std::string>();
    if (launch.html.size() > max_resource_bytes) return std::nullopt;
    if (content.contains("_meta") && content["_meta"].is_object() &&
        content["_meta"].contains("ui")) {
        launch.ui_meta = apps::ui_resource_meta_from_json(content["_meta"]["ui"]);
    }
    launch.effective_csp = apps::build_csp(launch.ui_meta);
    return launch;
}

nlohmann::json Client::call_tool_ui(const std::string& name,
                                    const nlohmann::json& args,
                                    std::optional<apps::UiLaunch>* launch) {
    return call_tool_ui(name,args,launch,CallToolOptions{});
}
nlohmann::json Client::call_tool_ui(const std::string& name,
                                    const nlohmann::json& args,
                                    std::optional<apps::UiLaunch>* launch,
                                    CallToolOptions options) {
    auto result = call_tool(name, args, std::move(options));
    if (launch) *launch = resolve_ui(name);
    return result;
}

}  // namespace cppmcp

namespace cppmcp::apps {

LintUiResourceReviewer::LintUiResourceReviewer(std::size_t max_bytes)
    : max_bytes_(max_bytes) {}

bool LintUiResourceReviewer::review(const UiLaunch& launch) {
    if (launch.html.size() > max_bytes_) return false;
    return lint_app_html(launch.html).empty();
}

void InMemoryViewChannel::send(const nlohmann::json& message) {
    std::lock_guard lock(mutex_);
    outbound_.push_back(message);
    if (callback_) callback_(message);
}
void InMemoryViewChannel::on_message(std::function<void(const nlohmann::json&)> callback) {
    std::lock_guard lock(mutex_);
    callback_ = std::move(callback);
    for (const auto& message : inbound_) callback_(message);
    inbound_.clear();
}
void InMemoryViewChannel::close() {
    std::lock_guard lock(mutex_);
    callback_ = nullptr;
    inbound_.clear();
}
nlohmann::json InMemoryViewChannel::receive_one() {
    std::lock_guard lock(mutex_);
    if (outbound_.empty()) return nullptr;
    auto first = outbound_.front();
    outbound_.erase(outbound_.begin());
    return first;
}

PipeViewChannel::PipeViewChannel(int read_fd, int write_fd)
    : read_fd_(read_fd), write_fd_(write_fd) {}
PipeViewChannel::~PipeViewChannel() { close(); }
void PipeViewChannel::send(const nlohmann::json& message) {
    if (closed_) return;
    const auto line = message.dump() + "\n";
    std::size_t offset = 0;
    while (offset < line.size()) {
        ssize_t n = ::write(write_fd_, line.data() + offset, line.size() - offset);
        if (n <= 0) break;
        offset += static_cast<std::size_t>(n);
    }
}
void PipeViewChannel::on_message(std::function<void(const nlohmann::json&)> callback) {
    std::thread([this, callback = std::move(callback)] {
        std::string buffer;
        char chunk[4096];
        while (!closed_) {
            ssize_t n = ::read(read_fd_, chunk, sizeof(chunk));
            if (n <= 0) break;
            buffer.append(chunk, static_cast<std::size_t>(n));
            std::size_t newline;
            while ((newline = buffer.find('\n')) != std::string::npos) {
                const auto line = buffer.substr(0, newline);
                buffer.erase(0, newline + 1);
                if (line.empty()) continue;
                try {
                    callback(nlohmann::json::parse(line));
                } catch (...) {}
            }
        }
    }).detach();
}
void PipeViewChannel::close() {
    if (closed_) return;
    closed_ = true;
    ::close(read_fd_);
    ::close(write_fd_);
}

class AppBridge::Impl {
public:
    Impl(Client& client, UiLaunch launch, IViewChannel& channel,
         IHostActions& actions, HostPolicy policy,
         HostContextProvider* provider, IUiResourceReviewer* reviewer)
        : client_(client), launch_(std::move(launch)), channel_(channel),
          actions_(actions), policy_(std::move(policy)), provider_(provider),
          reviewer_(reviewer) {
        if (policy_.resource_allow_list.empty()) {
            policy_.resource_allow_list.push_back(launch_.resource_uri);
        }
        if (reviewer_ && !reviewer_->review(launch_)) rejected_ = true;
    }

    void start() {
        if (rejected_) return;
        channel_.on_message([this](const nlohmann::json& message) { receive(message); });
    }

    void receive(const nlohmann::json& message) {
        if (!message.is_object() || message.value("jsonrpc", std::string{}) != "2.0") return;
        const auto method = message.value("method", std::string{});
        if (method.empty()) return;
        const auto id_present = message.contains("id");
        if (!initialized_) {
            if (method != "ui/initialize") {
                if (id_present) error(message["id"], -32600, "initialize is required first");
                return;
            }
            initialize(message);
            return;
        }
        if (method == "ui/initialize") {
            if (id_present) error(message["id"], -32600, "duplicate initialize");
        } else if (method == "tools/call") {
            tools_call(message);
        } else if (method == "resources/read") {
            resources_read(message);
        } else if (method == "ui/open-link") {
            open_link(message);
        } else if (method == "ui/message" || method == "ui/update-model-context") {
            limited_action(message);
        } else if (method == "ui/request-display-mode") {
            display_mode(message);
        } else if (method == "ui/notifications/size-changed") {
            actions_.on_size_changed(message.value("params", nlohmann::json::object()));
        } else if (method == "ui/notifications/initialized") {
            // View acknowledges initialization.
        } else {
            if (id_present) error(message["id"], -32601, "Method not found");
        }
    }

private:
    Client& client_;
    UiLaunch launch_;
    IViewChannel& channel_;
    IHostActions& actions_;
    HostPolicy policy_;
    HostContextProvider* provider_;
    IUiResourceReviewer* reviewer_;
    bool initialized_ = false;
    bool closed_ = false;
    bool rejected_ = false;
    std::mutex mutex_;
    std::chrono::steady_clock::time_point rate_start_ = std::chrono::steady_clock::now();
    std::size_t rate_count_ = 0;

    void initialize(const nlohmann::json& message) {
        HostContext context;
        if (provider_) context = provider_->context();
        nlohmann::json result = {
            {"protocolVersion","2026-01-26"},
            {"hostInfo",{{"name","cppmcp-app-host"},{"version","0.1.0"}}},
            {"hostCapabilities",nlohmann::json::object()},
            {"hostContext",{
                {"theme",context.theme},{"locale",context.locale},{"timeZone",context.time_zone},
                {"displayMode",context.display_mode},{"availableDisplayModes",context.available_display_modes},
                {"containerDimensions",context.container_dimensions},{"platform",context.platform},
                {"cssVariables",context.css_variables}}}};
        initialized_ = true;
        channel_.send({{"jsonrpc","2.0"},{"id",message.value("id",0)},{"result",result}});
    }

    void error(const nlohmann::json& id, int code, const std::string& message) {
        channel_.send({{"jsonrpc","2.0"},{"id",id},{"error",{{"code",code},{"message",message}}}});
    }

    void tools_call(const nlohmann::json& message) {
        const auto params = message.value("params", nlohmann::json::object());
        const auto name = params.value("name", std::string{});
        nlohmann::json tools = client_.list_tools();
        bool allowed = false;
        if (tools.contains("tools") && tools["tools"].is_array()) {
            for (const auto& tool : tools["tools"]) {
                if (tool.value("name", std::string{}) != name) continue;
                std::vector<std::string> visibility = {"model","app"};
                if (tool.contains("_meta") && tool["_meta"].is_object() &&
                    tool["_meta"].contains("ui") && tool["_meta"]["ui"].is_object() &&
                    tool["_meta"]["ui"].contains("visibility")) {
                    visibility = tool["_meta"]["ui"]["visibility"].get<std::vector<std::string>>();
                }
                allowed = std::find(visibility.begin(), visibility.end(), "app") != visibility.end();
            }
        }
        if (!allowed) {
            if (message.contains("id")) error(message["id"], -32602, "Tool not available to the App");
            return;
        }
        auto result = client_.call_tool(name, params.value("arguments", nlohmann::json::object()));
        if (message.contains("id")) channel_.send({{"jsonrpc","2.0"},{"id",message["id"]},{"result",result}});
    }

    void resources_read(const nlohmann::json& message) {
        const auto uri = message.value("params", nlohmann::json::object())
                               .value("uri", std::string{});
        bool allowed = uri.rfind("ui://",0)==0;
        if (allowed) {
            allowed = std::find(policy_.resource_allow_list.begin(),
                                policy_.resource_allow_list.end(),uri) != policy_.resource_allow_list.end();
        }
        if (!allowed) {
            if (message.contains("id")) error(message["id"], -32602, "Resource URI denied");
            return;
        }
        auto result = client_.read_resource(uri);
        if (message.contains("id")) channel_.send({{"jsonrpc","2.0"},{"id",message["id"]},{"result",result}});
    }

    bool valid_link(const std::string& url) {
        if (url.find_first_of(" \t\r\n") != std::string::npos) return false;
        if (url.find("://") == std::string::npos) return false;
        if (url.rfind("http://",0)!=0 && url.rfind("https://",0)!=0) return false;
        if (url.find('@') != std::string::npos) return false;
        return true;
    }

    void open_link(const nlohmann::json& message) {
        const auto url = message.value("params", nlohmann::json::object())
                              .value("url", std::string{});
        const bool allowed = valid_link(url) && actions_.open_link(url);
        if (message.contains("id")) {
            if (allowed) channel_.send({{"jsonrpc","2.0"},{"id",message["id"]},{"result",nlohmann::json::object()}});
            else error(message["id"], -32602, "Open link denied");
        }
    }

    bool limited(const nlohmann::json& message) {
        const auto bytes = message.dump().size();
        if (bytes > policy_.max_message_bytes) return false;
        auto now = std::chrono::steady_clock::now();
        std::lock_guard lock(mutex_);
        if (now - rate_start_ >= policy_.message_rate_window) {
            rate_start_ = now;
            rate_count_ = 0;
        }
        if (++rate_count_ > policy_.message_rate_limit) return false;
        return true;
    }

    void limited_action(const nlohmann::json& message) {
        if (!limited(message)) {
            if (message.contains("id")) error(message["id"], -32602, "Message denied or rate limited");
            return;
        }
        bool allowed = message["method"]=="ui/message"
            ? actions_.send_message(message.value("params",nlohmann::json::object()))
            : actions_.update_model_context(message.value("params",nlohmann::json::object()));
        if (message.contains("id")) {
            if (allowed) channel_.send({{"jsonrpc","2.0"},{"id",message["id"]},{"result",nlohmann::json::object()}});
            else error(message["id"], -32602, "Action denied");
        }
    }

    void display_mode(const nlohmann::json& message) {
        const auto mode = message.value("params",nlohmann::json::object()).value("mode",std::string{});
        HostContext context;
        if (provider_) context = provider_->context();
        bool allowed = std::find(context.available_display_modes.begin(),
                                 context.available_display_modes.end(),mode) != context.available_display_modes.end();
        allowed = allowed && actions_.request_display_mode(mode);
        if (message.contains("id")) {
            if (allowed) channel_.send({{"jsonrpc","2.0"},{"id",message["id"]},{"result",{{"mode",mode}}}});
            else error(message["id"], -32602, "Display mode denied");
        }
    }

public:
    bool initialized() const noexcept { return initialized_; }
    void deliver_tool_input(const nlohmann::json& input,bool partial) {
        channel_.send({{"jsonrpc","2.0"},{"method",partial?"ui/notifications/tool-input-partial":"ui/notifications/tool-input"},{"params",input}});
    }
    void deliver_tool_result(const nlohmann::json& result) {
        channel_.send({{"jsonrpc","2.0"},{"method","ui/notifications/tool-result"},{"params",result}});
    }
    void deliver_tool_cancelled(const nlohmann::json& details) {
        channel_.send({{"jsonrpc","2.0"},{"method","ui/notifications/tool-cancelled"},{"params",details}});
    }
    void push_host_context_changed() {
        HostContext context;
        if (provider_) context=provider_->context();
        channel_.send({{"jsonrpc","2.0"},{"method","ui/notifications/host-context-changed"},{"params",{
            {"theme",context.theme},{"locale",context.locale},{"timeZone",context.time_zone},
            {"displayMode",context.display_mode},{"containerDimensions",context.container_dimensions},
            {"cssVariables",context.css_variables}}}});
    }
    void teardown() {
        std::lock_guard lock(mutex_);
        if (closed_) return;
        closed_=true;
        nlohmann::json request={{"jsonrpc","2.0"},{"id","teardown"},{"method","ui/resource-teardown"},{"params",nlohmann::json::object()}};
        channel_.send(request);
        channel_.close();
    }
};

AppBridge::AppBridge(Client& client, UiLaunch launch, IViewChannel& channel,
                     IHostActions& actions, HostPolicy policy,
                     HostContextProvider* context_provider,
                     IUiResourceReviewer* reviewer)
    : impl_(std::make_unique<Impl>(client,std::move(launch),channel,actions,
                                   std::move(policy),context_provider,reviewer)) {}
AppBridge::~AppBridge() { teardown(); }
void AppBridge::start() { impl_->start(); }
void AppBridge::deliver_tool_input(const nlohmann::json& input,bool partial) { impl_->deliver_tool_input(input,partial); }
void AppBridge::deliver_tool_result(const nlohmann::json& result) { impl_->deliver_tool_result(result); }
void AppBridge::deliver_tool_cancelled(const nlohmann::json& details) { impl_->deliver_tool_cancelled(details); }
void AppBridge::push_host_context_changed() { impl_->push_host_context_changed(); }
void AppBridge::teardown() { impl_->teardown(); }
bool AppBridge::initialized() const noexcept { return impl_->initialized(); }

}  // namespace cppmcp::apps
