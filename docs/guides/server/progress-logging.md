# Report progress and logs

Use progress notifications when a request has measurable intermediate work,
such as records processed or stages completed. A context-aware handler can
call `ToolContext::report_progress(value, total, message)` or emit a supported
event. Report monotonic progress where possible, use a stable progress token
from the request metadata, and keep update frequency bounded. Cancellation
should be checked between expensive operations.

```cpp {compile}
#include <cppmcp/server.hpp>
#include <stdexcept>

int main() {
    cppmcp::ToolContext context;
    context.report_progress(1.0, 1.0, "finished");
    if (context.cancelled()) {
        throw std::runtime_error("request cancelled");
    }
    return 0;
}
```

The client can install an `on_progress` callback in
`Client::CallToolOptions`. Progress is best-effort telemetry, not a transaction
record: clients may disconnect and miss updates. Do not rely on it for durable
task status; use the task extension for a pollable long-running operation.

Legacy MCP logging is deprecated in revision 2026-07-28. If supporting older
clients, gate protocol logging on the negotiated revision and keep sensitive
fields redacted. For current deployments prefer stderr diagnostics or an
observability adapter. Never write non-protocol output to stdout in a stdio
server. See [observability](../operations/observability.md) and
[shutdown](../operations/shutdown.md) for flushing behavior.
