#include <cstddef>
#include <cstdint>
#include <string>

#include <nlohmann/json.hpp>

#include "cppmcp/server/tasks.hpp"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data,
                                      std::size_t size) {
    if (size > 4 * 1024 * 1024) return 0;
    try {
        const auto value = nlohmann::json::parse(data, data + size);
        if (!value.is_object()) return 0;
        cppmcp::TaskRecord task;
        if (value.contains("taskId") && value["taskId"].is_string()) {
            task.task_id = value["taskId"].get<std::string>();
        }
        if (value.contains("principal") && value["principal"].is_string()) {
            task.principal = value["principal"].get<std::string>();
        }
        if (value.contains("status") && value["status"].is_string()) {
            const auto status = value["status"].get<std::string>();
            if (status == "input_required") task.status = cppmcp::TaskStatus::input_required;
            else if (status == "completed") task.status = cppmcp::TaskStatus::completed;
            else if (status == "failed") task.status = cppmcp::TaskStatus::failed;
            else if (status == "cancelled") task.status = cppmcp::TaskStatus::cancelled;
        }
        if (value.contains("statusMessage") && value["statusMessage"].is_string()) {
            task.status_message = value["statusMessage"].get<std::string>();
        }
        if (value.contains("ttlMs") && value["ttlMs"].is_number_integer()) {
            task.ttl_ms = value["ttlMs"].get<std::int64_t>();
        }
        if (value.contains("inputRequests")) task.input_requests = value["inputRequests"];
        if (value.contains("result")) task.result = value["result"];
        if (value.contains("error")) task.error = value["error"];
        if (value.contains("pollIntervalMs") &&
            value["pollIntervalMs"].is_number_integer()) {
            task.poll_interval = std::chrono::milliseconds(
                value["pollIntervalMs"].get<std::int64_t>());
        }
        task.created_at = value.value("createdAt", std::string{});
        task.last_updated_at = value.value("lastUpdatedAt", std::string{});
        (void)cppmcp::task_record_json(task);
    } catch (const std::exception&) {
    }
    return 0;
}
