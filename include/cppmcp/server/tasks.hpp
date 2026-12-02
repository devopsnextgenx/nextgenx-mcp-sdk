// SPDX-License-Identifier: MIT
#pragma once

#include <chrono>
#include <cstddef>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include <nlohmann/json.hpp>

namespace cppmcp {

enum class TaskStatus {
    working,
    input_required,
    completed,
    failed,
    cancelled,
};

struct TaskRecord {
    std::string task_id;
    std::string principal;
    TaskStatus status = TaskStatus::working;
    std::optional<std::string> status_message;
    std::string created_at;
    std::string last_updated_at;
    std::optional<std::int64_t> ttl_ms;
    std::chrono::steady_clock::time_point expires_at;
    std::chrono::milliseconds poll_interval{250};
    nlohmann::json input_requests = nlohmann::json::object();
    nlohmann::json result;
    nlohmann::json error;
};

class ITaskStore {
public:
    virtual ~ITaskStore() = default;

    virtual bool create(TaskRecord task, std::size_t max_global,
                        std::size_t max_per_principal) = 0;
    virtual std::optional<TaskRecord> get(std::string_view task_id,
                                          std::string_view principal) = 0;
    virtual bool update(std::string_view task_id, std::string_view principal,
                        TaskStatus status,
                        std::optional<std::string> status_message = std::nullopt,
                        nlohmann::json input_requests = nlohmann::json::object(),
                        nlohmann::json result = nullptr,
                        nlohmann::json error = nullptr) = 0;
    virtual bool cancel(std::string_view task_id, std::string_view principal) = 0;
    virtual void expire() = 0;
};

class InMemoryTaskStore final : public ITaskStore {
public:
    bool create(TaskRecord task, std::size_t max_global,
                std::size_t max_per_principal) override;
    std::optional<TaskRecord> get(std::string_view task_id,
                                  std::string_view principal) override;
    bool update(std::string_view task_id, std::string_view principal,
                TaskStatus status,
                std::optional<std::string> status_message = std::nullopt,
                nlohmann::json input_requests = nlohmann::json::object(),
                nlohmann::json result = nullptr,
                nlohmann::json error = nullptr) override;
    bool cancel(std::string_view task_id, std::string_view principal) override;
    void expire() override;

private:
    static bool terminal(TaskStatus status) noexcept;
    static void touch(TaskRecord& task);

    std::mutex mutex_;
    std::vector<TaskRecord> tasks_;
};

enum class ToolTaskMode {
    never,
    optional,
    always,
};

[[nodiscard]] const char* task_status_name(TaskStatus status) noexcept;
[[nodiscard]] std::string task_timestamp_now();
[[nodiscard]] nlohmann::json task_record_json(const TaskRecord& task,
                                              bool include_result = true);

}  // namespace cppmcp
