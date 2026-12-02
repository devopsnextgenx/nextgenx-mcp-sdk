// SPDX-License-Identifier: MIT
#include "cppmcp/client/tasks.hpp"

#include "cppmcp/client.hpp"

#include <algorithm>
#include <random>
#include <stdexcept>
#include <thread>

namespace cppmcp {

TaskHandle::TaskHandle(std::string id, Request request, InputHandler input_handler,
                       std::chrono::milliseconds poll_interval)
    : id_(std::move(id)), request_(std::move(request)),
      input_handler_(std::move(input_handler)),
      poll_interval_(std::clamp(poll_interval, std::chrono::milliseconds(25),
                                std::chrono::milliseconds(5000))) {}

const std::string& TaskHandle::id() const noexcept {
    return id_;
}

nlohmann::json TaskHandle::poll() const {
    return request_("tasks/get", {{"taskId", id_}});
}

nlohmann::json TaskHandle::update(const nlohmann::json& input_responses) const {
    if (!input_responses.is_object()) {
        throw std::invalid_argument("task inputResponses must be an object");
    }
    return request_("tasks/update",
                    {{"taskId", id_}, {"inputResponses", input_responses}});
}

nlohmann::json TaskHandle::cancel() const {
    return request_("tasks/cancel", {{"taskId", id_}});
}

nlohmann::json TaskHandle::wait(std::chrono::milliseconds timeout) const {
    if (timeout.count() <= 0) {
        throw std::invalid_argument("task wait timeout must be positive");
    }
    const auto deadline = std::chrono::steady_clock::now() + timeout;
    std::random_device seed;
    std::mt19937 generator(seed());
    std::uniform_real_distribution<double> jitter(0.8, 1.2);
    for (;;) {
        auto task = poll();
        const auto status = task.value("status", std::string{});
        if (status == "completed") {
            if (!task.contains("result")) throw std::runtime_error("Completed task has no result");
            return task["result"];
        }
        if (status == "failed") {
            throw std::runtime_error("Task failed: " +
                                     task.value("error", nlohmann::json::object()).dump());
        }
        if (status == "cancelled") throw std::runtime_error("Task was cancelled");
        if (status == "input_required") {
            if (!input_handler_) {
                throw std::runtime_error("Task requires input but no handler is registered");
            }
            const auto requests = task.value("inputRequests", nlohmann::json::object());
            if (!requests.is_object() || requests.empty()) {
                throw std::runtime_error("Task returned invalid inputRequests");
            }
            auto responses = nlohmann::json::object();
            for (auto item = requests.begin(); item != requests.end(); ++item) {
                responses[item.key()] = input_handler_(item.key(), item.value());
            }
            (void)update(responses);
            continue;
        }
        if (status != "working") throw std::runtime_error("Task returned an unknown status");
        const auto remaining = deadline - std::chrono::steady_clock::now();
        if (remaining <= std::chrono::steady_clock::duration::zero()) {
            throw std::runtime_error("Task wait timed out");
        }
        auto delay = std::chrono::milliseconds(
            static_cast<std::int64_t>(static_cast<double>(poll_interval_.count()) * jitter(generator)));
        delay = std::min(delay, std::chrono::duration_cast<std::chrono::milliseconds>(remaining));
        if (delay.count() > 0) std::this_thread::sleep_for(delay);
    }
}

}  // namespace cppmcp
