#include "cppmcp/transport/http.hpp"

#include <iostream>
#include <stdexcept>

namespace {

void require(bool condition, const char* message) {
    if (!condition) throw std::runtime_error(message);
}

void notifications_are_filtered_and_complete() {
    cppmcp::transport::SubscriptionRegistry registry;
    cppmcp::transport::SubscriptionFilter filter;
    filter.task_ids = {"task-owned"};
    const auto subscription = registry.subscribe("peer", 7, std::move(filter));
    const nlohmann::json task{
        {"taskId", "task-owned"},
        {"status", "completed"},
        {"createdAt", "2026-07-28T10:00:00Z"},
        {"lastUpdatedAt", "2026-07-28T10:01:00Z"},
        {"ttlMs", 60000},
        {"result", {{"content", nlohmann::json::array()}}},
    };

    registry.notify_task_updated({
        {"taskId", "another-task"}, {"status", "working"}});
    nlohmann::json event;
    require(registry.next(subscription, event, std::chrono::milliseconds(0)) ==
                cppmcp::transport::SubscriptionReadStatus::timeout,
            "unsubscribed task notification was delivered");

    registry.notify_task_updated(task);
    require(registry.next(subscription, event, std::chrono::milliseconds(50)) ==
                cppmcp::transport::SubscriptionReadStatus::event,
            "subscribed task notification was not delivered");
    require(event["method"] == "notifications/tasks",
            "task notification used the wrong method");
    const auto& params = event["params"];
    require(params["taskId"] == task["taskId"] &&
                params["status"] == task["status"] &&
                params["result"] == task["result"],
            "task notification omitted the full task state");
    require(params["_meta"]["io.modelcontextprotocol/subscriptionId"] == 7,
            "task notification omitted subscription metadata");
    registry.unsubscribe(subscription);
}

}  // namespace

int main() {
    try {
        notifications_are_filtered_and_complete();
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
