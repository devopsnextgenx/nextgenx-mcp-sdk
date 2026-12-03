# Run Streamable HTTP

Use Streamable HTTP for a networked server or a client that connects to a
remote MCP endpoint. Start an HTTP server with configured bind address, port,
TLS policy, authentication, and `ServerLimits`. The transport accepts JSON-RPC
requests and can return a direct JSON response or a server-sent event stream
for streaming and notifications. Use the `Mcp-Method` header to identify the
request method when required by the HTTP adapter; it must agree with the
JSON-RPC body method. Mirrored parameter headers must also agree with the body.

Put a public deployment behind TLS, whether TLS terminates in cppmcp or a
trusted proxy. Restrict `Host` and `Origin`, authenticate before serving
private operations, and set explicit connection, header, body, idle, and SSE
queue limits. Do not expose a listener on all interfaces in a local
development example unless the host firewall and authentication are
configured.

Clients should send the protocol revision and method headers expected by
their negotiated era, accept JSON and event-stream responses, and process
HTTP authentication challenges instead of blindly retrying. Keep HTTP
request handling bounded and shut down the server handle gracefully to drain
streams.

Test both direct responses and SSE, including reconnect and slow-consumer
cases. For TLS and proxies see [TLS](tls.md) and
[reverse proxy deployment](../operations/reverse-proxy.md).
