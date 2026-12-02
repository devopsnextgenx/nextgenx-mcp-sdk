// SPDX-License-Identifier: MIT
#pragma once

#include <atomic>
#include <chrono>
#include <functional>
#include <mutex>
#include <optional>
#include <string>
#include <vector>

#include <nlohmann/json.hpp>

#include "cppmcp/apps/apps.hpp"
#include "cppmcp/client.hpp"

namespace cppmcp::apps {

struct UiLaunch {
    nlohmann::json tool;
    std::string resource_uri;
    std::string html;
    UiResourceMeta ui_meta;
    std::string effective_csp;
    std::vector<std::string> visibility;
};

class IUiResourceReviewer {
public:
    virtual ~IUiResourceReviewer() = default;
    virtual bool review(const UiLaunch& launch) = 0;
};

class LintUiResourceReviewer : public IUiResourceReviewer {
public:
    explicit LintUiResourceReviewer(std::size_t max_bytes = 8 * 1024 * 1024);
    bool review(const UiLaunch& launch) override;
private:
    std::size_t max_bytes_;
};

class IViewChannel {
public:
    virtual ~IViewChannel() = default;
    virtual void send(const nlohmann::json& message) = 0;
    virtual void on_message(std::function<void(const nlohmann::json&)> callback) = 0;
    virtual void close() = 0;
};

class InMemoryViewChannel : public IViewChannel {
public:
    void send(const nlohmann::json& message) override;
    void on_message(std::function<void(const nlohmann::json&)> callback) override;
    void close() override;
    nlohmann::json receive_one();
private:
    std::mutex mutex_;
    std::vector<nlohmann::json> inbound_;
    std::vector<nlohmann::json> outbound_;
    std::function<void(const nlohmann::json&)> callback_;
};

class PipeViewChannel : public IViewChannel {
public:
    PipeViewChannel(int read_fd, int write_fd);
    ~PipeViewChannel() override;
    void send(const nlohmann::json& message) override;
    void on_message(std::function<void(const nlohmann::json&)> callback) override;
    void close() override;
private:
    int read_fd_;
    int write_fd_;
    bool closed_ = false;
};

struct HostContext {
    std::string theme = "light";
    std::string locale = "en-US";
    std::string time_zone;
    std::string display_mode = "inline";
    std::vector<std::string> available_display_modes = {"inline", "fullscreen"};
    nlohmann::json container_dimensions = nlohmann::json::object();
    std::string platform = "desktop";
    nlohmann::json css_variables = nlohmann::json::object();
};

class HostContextProvider {
public:
    virtual ~HostContextProvider() = default;
    virtual HostContext context() = 0;
};

class IHostActions {
public:
    virtual ~IHostActions() = default;
    virtual bool open_link(const std::string& url) = 0;
    virtual bool send_message(const nlohmann::json& message) = 0;
    virtual bool update_model_context(const nlohmann::json& context) = 0;
    virtual bool request_display_mode(const std::string& mode) = 0;
    virtual void on_size_changed(const nlohmann::json& size) = 0;
    virtual void log(const std::string& level, const nlohmann::json& data) = 0;
};

struct HostPolicy {
    std::string extra_csp;
    std::size_t max_message_bytes = 64 * 1024;
    std::size_t message_rate_limit = 60;
    std::chrono::milliseconds message_rate_window{1000};
    std::chrono::milliseconds teardown_timeout{1000};
    std::vector<std::string> resource_allow_list;
};

class AppBridge {
public:
    AppBridge(Client& client, UiLaunch launch, IViewChannel& channel,
              IHostActions& actions, HostPolicy policy = {},
              HostContextProvider* context_provider = nullptr,
              IUiResourceReviewer* reviewer = nullptr);
    ~AppBridge();
    void start();
    void deliver_tool_input(const nlohmann::json& input, bool partial = false);
    void deliver_tool_result(const nlohmann::json& result);
    void deliver_tool_cancelled(const nlohmann::json& details);
    void push_host_context_changed();
    void teardown();
    bool initialized() const noexcept;

private:
    class Impl;
    std::unique_ptr<Impl> impl_;
};

}  // namespace cppmcp::apps
