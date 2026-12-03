# Drive task-enabled calls

Use the task APIs when the server declares a tool may or must execute as a
task. Enable task support in client options, then call the tool and inspect
whether the outcome is immediate, pending, or waiting for additional input.
Poll using the interval returned by the server, stop at a deadline, and
handle terminal states and cancellation explicitly.

The client API includes `call_tool_outcome`, `call_tool_and_wait`, and task
request helpers. `call_tool_and_wait` is convenient for bounded foreground
work; a user-facing application should usually display progress and let the
user cancel or leave the operation running. Network retries must be safe with
the task identifier and protocol semantics; do not blindly repeat the
original tool call after a timeout because it may start duplicate work.

Task access may be bound to the identity that created the task. Reconnect
with the same authenticated principal, persist only the opaque task ID that
the server documents as safe, and avoid logging private task results. In
current protocol revisions, generic `ping` is not a task-health mechanism.

The server controls task TTL, quota, and result sizes. Test expired tasks,
server restart behavior, lost notifications, and cancellation on the
deployment transport. See the [server tasks guide](../server/tasks.md) and
[scaling](../operations/scaling.md); the built-in store is in-memory unless
replaced.
