// SPDX-License-Identifier: MIT
#include "cppmcp/server/tasks.hpp"

#include <algorithm>
#include <ctime>
#include <iomanip>
#include <sstream>

namespace cppmcp {
namespace {

std::string utc_timestamp() {
    const auto now = std::chrono::system_clock::now();
    const auto seconds = std::chrono::system_clock::to_time_t(now);
    std::tm value{};
#if defined(_WIN32)
    gmtime_s(&value, &seconds);
#else
    gmtime_r(&seconds, &value);
#endif
    std::ostringstream output;
    output << std::put_time(&value, "%Y-%m-%dT%H:%M:%SZ");
    return output.str();
}

bool active(TaskStatus status) {
    return status == TaskStatus::working || status == TaskStatus::input_required;
}

}  // namespace

std::string task_timestamp_now() {
    return utc_timestamp();
}

const char* task_status_name(TaskStatus status) noexcept {
    switch (status) {
        case TaskStatus::working: return "working";
        case TaskStatus::input_required: return "input_required";
        case TaskStatus::completed: return "completed";
        case TaskStatus::failed: return "failed";
        case TaskStatus::cancelled: return "cancelled";
    }
    return "failed";
}

nlohmann::json task_record_json(const TaskRecord& task, bool include_result) {
    nlohmann::json value = {
        {"resultType", "complete"},
        {"taskId", task.task_id},
        {"status", task_status_name(task.status)},
        {"createdAt", task.created_at},
        {"lastUpdatedAt", task.last_updated_at},
        {"ttlMs", task.ttl_ms ? nlohmann::json(*task.ttl_ms) : nlohmann::json(nullptr)},
        {"pollIntervalMs", task.poll_interval.count()},
    };
    if (task.status_message) value["statusMessage"] = *task.status_message;
    if (task.status == TaskStatus::input_required) value["inputRequests"] = task.input_requests;
    if (include_result && task.status == TaskStatus::completed) value["result"] = task.result;
    if (include_result && task.status == TaskStatus::failed) value["error"] = task.error;
    return value;
}

bool InMemoryTaskStore::terminal(TaskStatus status) noexcept {
    return !active(status);
}

void InMemoryTaskStore::touch(TaskRecord& task) {
    task.last_updated_at = task_timestamp_now();
}

bool InMemoryTaskStore::create(TaskRecord task, std::size_t max_global,
                               std::size_t max_per_principal) {
    std::lock_guard lock(mutex_);
    const auto now = std::chrono::steady_clock::now();
    std::erase_if(tasks_, [now](const TaskRecord& item) { return item.expires_at <= now; });
    const auto total = tasks_.size();
    const auto owned = static_cast<std::size_t>(
        std::count_if(tasks_.begin(), tasks_.end(), [&](const TaskRecord& item) {
            return item.principal == task.principal && active(item.status);
        }));
    if (total >= max_global || owned >= max_per_principal ||
        std::any_of(tasks_.begin(), tasks_.end(), [&](const TaskRecord& item) {
            return item.task_id == task.task_id;
        })) {
        return false;
    }
    tasks_.push_back(std::move(task));
    return true;
}

std::optional<TaskRecord> InMemoryTaskStore::get(std::string_view task_id,
                                                 std::string_view principal) {
    std::lock_guard lock(mutex_);
    const auto now = std::chrono::steady_clock::now();
    std::erase_if(tasks_, [now](const TaskRecord& item) { return item.expires_at <= now; });
    const auto found = std::find_if(tasks_.begin(), tasks_.end(), [&](const TaskRecord& item) {
        return item.task_id == task_id && item.principal == principal;
    });
    if (found == tasks_.end()) return std::nullopt;
    return *found;
}

bool InMemoryTaskStore::update(std::string_view task_id, std::string_view principal,
                               TaskStatus status,
                               std::optional<std::string> status_message,
                               nlohmann::json input_requests,
                               nlohmann::json result, nlohmann::json error) {
    std::lock_guard lock(mutex_);
    const auto now = std::chrono::steady_clock::now();
    std::erase_if(tasks_, [now](const TaskRecord& item) { return item.expires_at <= now; });
    const auto found = std::find_if(tasks_.begin(), tasks_.end(), [&](const TaskRecord& item) {
        return item.task_id == task_id && item.principal == principal;
    });
    if (found == tasks_.end() || terminal(found->status) ||
        (status != TaskStatus::working && status != TaskStatus::input_required &&
         !terminal(status))) {
        return false;
    }
    if (found->status == TaskStatus::input_required && status == TaskStatus::working &&
        input_requests.is_object() && input_requests.empty()) {
        found->input_requests = nlohmann::json::object();
    } else if (status == TaskStatus::input_required) {
        found->input_requests = std::move(input_requests);
    }
    found->status = status;
    found->status_message = std::move(status_message);
    if (status == TaskStatus::completed) found->result = std::move(result);
    if (status == TaskStatus::failed) found->error = std::move(error);
    touch(*found);
    return true;
}

bool InMemoryTaskStore::cancel(std::string_view task_id, std::string_view principal) {
    std::lock_guard lock(mutex_);
    const auto now = std::chrono::steady_clock::now();
    std::erase_if(tasks_, [now](const TaskRecord& item) { return item.expires_at <= now; });
    const auto found = std::find_if(tasks_.begin(), tasks_.end(), [&](const TaskRecord& item) {
        return item.task_id == task_id && item.principal == principal;
    });
    if (found == tasks_.end()) return false;
    if (active(found->status)) {
        found->status = TaskStatus::cancelled;
        found->input_requests = nlohmann::json::object();
        found->status_message.reset();
        touch(*found);
    }
    return true;
}

void InMemoryTaskStore::expire() {
    std::lock_guard lock(mutex_);
    const auto now = std::chrono::steady_clock::now();
    std::erase_if(tasks_, [now](const TaskRecord& item) { return item.expires_at <= now; });
}

}  // namespace cppmcp
