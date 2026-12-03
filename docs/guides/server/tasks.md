# Expose long-running tools as tasks

Use tasks when an operation can outlast an ordinary request or must be
polled, cancelled, or resumed through task status. Mark a tool's task mode as
optional or always with `ToolBuilder::task_mode`, then have its context
handler check cancellation and publish useful status updates. Use optional
mode when the client may choose task execution; use always mode only when the
operation cannot reasonably complete synchronously.

```cpp {compile}
#include <cppmcp/server.hpp>

int main() {
    cppmcp::ToolDefinition definition;
    definition.name = "rebuild_index";
    definition.description = "Rebuild the local search index.";
    definition.handler = [](const nlohmann::json&, const nlohmann::json&) {
        return cppmcp::ToolResult::text("done");
    };
    cppmcp::Server server;
    server.add_tool(cppmcp::ToolBuilder(std::move(definition))
                        .task_mode(cppmcp::ToolTaskMode::optional));
}
```

Task execution remains subject to configured per-principal and global quotas,
TTL, result-size and status-message bounds. The default task store is
in-memory; it does not survive process restart or coordinate replicas. Use a
shared `ITaskStore` implementation for multi-instance deployments, and bind
task access to the authenticated principal. Do not put credentials in task
status.

Task-enabled clients must negotiate support, poll according to the returned
poll interval, and handle terminal states, input requests, and cancellation.
Test task expiry, cancellation, quota exhaustion, and reconnect behavior. The
SDK's task extension behavior is described in
[TASKS.md](../../TASKS.md) and the [client task guide](../client/tasks.md).
