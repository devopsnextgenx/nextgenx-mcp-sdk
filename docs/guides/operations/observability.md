# Observe the server

Use structured observability to diagnose request latency and capacity
without collecting MCP content unnecessarily. The SDK offers logging and
observability interfaces; connect them to the application's metrics or
OpenTelemetry adapter at the process boundary. Record request method, result
class, transport, duration, and bounded counters, while excluding prompts,
resource bodies, tool arguments, tokens, private keys, and continuation state.

Track active HTTP connections and SSE streams, rejected requests by limit,
task count and age, subscription count, request-state verification failures,
OAuth verifier latency/cache behavior, and graceful shutdown duration.
Establish service-level objectives from observed workloads rather than
assuming an arbitrary throughput. Alert on repeated authentication failures
and sudden growth in slow-consumer disconnects.

Use a correlation identifier that is not derived from a secret. Do not trust
client-supplied trace context across a public boundary without validation.
The SDK may propagate supported W3C trace context, but exporters and
collection backends are deployment dependencies and need their own
configuration tests. Keep sampling rates bounded under load.

For stdio, keep diagnostics on stderr so the protocol stream remains valid.
For HTTP, redact authorization headers at the proxy and application layer.
See [security](../security-checklist.md), [progress and logging](../server/progress-logging.md),
and [shutdown](shutdown.md).
