# Capabilities and negotiation

Use this page when a feature depends on what the other endpoint declared or
when debugging a method that works with one client but not another.
Capabilities describe optional protocol features; they are not authorization.
The server and client should advertise only handlers they can actually serve,
and must still enforce authorization and resource limits after negotiation.

At connection setup the peer supplies implementation metadata and client
capabilities. Current stateless requests carry revision and client metadata in
the MCP `_meta` object. Legacy initialization communicates capabilities in
the older handshake. The SDK translates supported fields into its runtime
behavior and returns a protocol error when a request needs a capability the
client did not offer. Use the client-side callbacks and options for elicitation,
sampling, tasks, roots, and notifications; do not assume that an empty
capabilities object implies support.

Extensions are named and negotiated independently of the base protocol. The
SDK exposes extension discovery through `server/discover` and retains legacy
initialization for the older session model. Test extensions with each peer
implementation rather than inferring support from MCP version alone. In
particular, task support can be optional per tool invocation, while Apps
metadata controls whether a host launches a UI or displays the text result.

The SDK’s own protocol and extension coverage is listed in the
[specification matrix](../compat/spec-matrix.md). For required capabilities,
see the [elicitation guide](../guides/server/elicitation.md),
[tasks guide](../guides/server/tasks.md), and
[Apps guide](../guides/server/apps.md).
