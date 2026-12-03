# MCP and protocol revisions

Use this page when one server must communicate with old and current MCP
clients. MCP messages use JSON-RPC and the protocol revision defines the
available methods, metadata, transport expectations, and lifecycle. The SDK
ships a current revision and a legacy compatibility layer; that does not mean
every old client or optional extension has been independently tested.

The server begins with discovery/initialization and selects behavior from the
request metadata and transport state. For current stateless requests the
protocol version appears in MCP metadata; older session-oriented clients use
legacy initialization and may carry a version header. The dual-mode HTTP
handler isolates these paths so that legacy version headers do not leak into
current requests. A server should advertise only the capabilities it actually
implements and a client should use negotiation rather than hard-coding
optional features.

`server/discover` reports server information and extension capabilities.
Legacy clients use `initialize` and then `notifications/initialized`. In the
2026-07-28 revision `ping` is removed; it remains available for legacy
sessions. Do not send a `ping` request to a current stateless peer simply
because older examples did so. The SDK returns an error for unsupported
versions and inconsistent HTTP mirrored metadata instead of silently
interpreting the request as another revision.

The compatibility status for each published revision is in the
[spec matrix](../compat/spec-matrix.md). See
[capability negotiation](capabilities.md) before enabling tasks, elicitation,
sampling, roots, or Apps.
