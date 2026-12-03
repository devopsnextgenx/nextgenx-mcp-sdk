# Choose a transport

Use this page when deciding how a host and your MCP process should exchange
messages. The SDK provides stdio for locally spawned processes, Streamable
HTTP for networked deployments, and a deprecated HTTP+SSE compatibility
transport. Transport selection changes deployment boundaries and security
requirements; it does not change the tool or resource handler model.

Choose **stdio** for a local desktop/CLI host that launches one server process.
The process receives newline-delimited protocol messages and writes protocol
responses to stdout. This avoids opening a network listener, but stdout must
remain free of diagnostics and startup banners. Use file or environment
configuration for non-secret settings, and do not place secrets in host
registration arguments.

Choose **Streamable HTTP** for remote or multi-client deployments. Put TLS at
the SDK listener or at a trusted reverse proxy, authenticate before exposing
private tools, constrain origins and hosts, and size request/stream limits for
the expected workload. The bundled HTTP implementation supports request/response
and server event-stream paths; persistent state that matters across replicas
must use shared stores.

The legacy HTTP+SSE transport is for older clients that require a separate
event stream and message POST endpoint. It is deprecated and should not be the
default for new deployments. Use the compatibility handler only while
migrating clients. The dedicated guides cover
[stdio](../guides/transports/stdio.md),
[Streamable HTTP](../guides/transports/streamable-http.md), and
[legacy SSE](../guides/transports/legacy-sse.md).
