# Tasks extension

The SDK implements the 2026-07-28 `io.modelcontextprotocol/tasks` extension.
Tasks are server-selected, durable handles for long-running `tools/call`
operations. The client advertises the extension on every request that may
create a task; the server decides whether that individual call runs as a task.

## Server

Choose `never`, `optional`, or `always` on a tool. An optional tool can still
return an ordinary result when the client does not advertise Tasks; this SDK's
server policy creates the task for optional tools when the client does
advertise it. An always-task tool returns an explicit tool error if the client
does not support the extension.

```cpp
cppmcp::ToolDefinition report;
report.name = "slow_report";
server.add_tool(cppmcp::ToolBuilder(std::move(report))
                    .task_mode(cppmcp::ToolTaskMode::optional),
    [](const nlohmann::json&, const nlohmann::json&,
       cppmcp::TaskContext& context) -> cppmcp::ToolHandlerResult {
        for (int step = 0; step < 10; ++step) {
            if (context.is_cancelled()) {
                return cppmcp::ToolResult::error_text("report cancelled");
            }
            if (context.is_task()) {
                context.update_status("working on step " + std::to_string(step + 1));
            }
            // Do bounded work and check is_cancelled() between steps.
        }
        return cppmcp::ToolResult::text("report complete");
    });
```

Handlers can update the status, emit progress, inspect the cancellation token,
and return `InputRequired` through `ToolResult::input_required`. For task input,
the client reads `inputRequests` from `tasks/get` and supplies matching
`inputResponses` to `tasks/update`. Task input handlers must use the same
validation and human-approval rules as standalone elicitation and sampling.
Cancellation is cooperative: check `is_cancelled()` or the stop token in
bounded intervals. C++ cannot safely force-stop a handler that ignores it.

The server stores a task before returning its `resultType: "task"` response.
`tasks/get` returns a `resultType: "complete"` response with the current state;
terminal results or errors are included inline. `tasks/update` acknowledges
input, and `tasks/cancel` requests cancellation. There is no `tasks/list` or
`tasks/result`; both return method-not-found.

## Client

Enable the extension with `ClientOptions::enable_tasks`. `call_tool_outcome`
returns either a normal JSON result or a `TaskHandle`; `poll`, `wait`, `update`,
and `cancel` operate on the handle. `call_tool_and_wait` provides a convenience
path when the caller only needs the final result.

```cpp
cppmcp::ClientOptions client_options;
client_options.enable_tasks = true;
cppmcp::Client client({"example", "Example client", "1"},
                      cppmcp::NegotiationPolicy::prefer_modern,
                      std::move(client_options));
client.connect_http(http_options);

auto outcome = client.call_tool_outcome("slow_report", arguments, {});
if (auto* task = std::get_if<cppmcp::TaskHandle>(&outcome)) {
    const auto final_state = task->wait(std::chrono::minutes(2));
}
```

Task polling honors `pollIntervalMs`; input requests are routed to the
registered elicitation/input handler. On Streamable HTTP, `Mcp-Method` mirrors
each method and `Mcp-Name` mirrors `params.taskId` for all three task methods.
Task status subscriptions use `subscriptions/listen` with `notifications.taskIds`;
notifications carry the complete current task and are delivered only for IDs
the caller owns.

## Storage, scale-out, and security

`ITaskStore` provides atomic create/get/update/cancel/expire operations.
`InMemoryTaskStore` is the default and is suitable only for a single process.
The store interface can be shared by multiple `Server` instances in one
process, but it does not itself persist across restart. A load-balanced
deployment needs a durable shared implementation, consistent routing for the
task's worker and task calls, and an application design for resuming or
recovering in-flight work. The sample store does not provide crash recovery.

Task IDs are generated with cryptographic randomness. Every task is bound to
the authenticated `issuer|subject`, or to `anonymous` when authentication is
disabled. Unknown and foreign task IDs are indistinguishable and return
`-32602`. Each task method re-runs the endpoint's authentication and base-scope
checks; the SDK does not re-evaluate the original tool's scopes after creation.
Do not put credentials in task state, status messages, or results. The server
enforces active-task quotas, TTL, status/result size bounds, and a global task
cap. Configure an application-specific persistent store and appropriate
quotas for production.

The older 2025-11-25 experimental core Tasks model is deferred; see
[`DECISIONS.md`](../DECISIONS.md).
