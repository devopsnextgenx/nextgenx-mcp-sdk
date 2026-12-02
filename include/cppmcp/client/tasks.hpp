// SPDX-License-Identifier: MIT
#pragma once

#include <chrono>
#include <functional>
#include <string>
#include <variant>

#include <nlohmann/json.hpp>

namespace cppmcp {

class Client;

class TaskHandle {
public:
    using Request = std::function<nlohmann::json(const std::string&,
                                                  const nlohmann::json&)>;
    using InputHandler =
        std::function<nlohmann::json(const std::string&, const nlohmann::json&)>;

    [[nodiscard]] const std::string& id() const noexcept;
    [[nodiscard]] nlohmann::json poll() const;
    [[nodiscard]] nlohmann::json wait(std::chrono::milliseconds timeout) const;
    [[nodiscard]] nlohmann::json update(const nlohmann::json& input_responses) const;
    [[nodiscard]] nlohmann::json cancel() const;

private:
    TaskHandle(std::string id, Request request, InputHandler input_handler,
               std::chrono::milliseconds poll_interval);

    std::string id_;
    Request request_;
    InputHandler input_handler_;
    std::chrono::milliseconds poll_interval_;

    friend class Client;
};

using ToolOutcome = std::variant<nlohmann::json, TaskHandle>;

}  // namespace cppmcp
