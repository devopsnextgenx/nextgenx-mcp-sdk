# Error model

Use this page when handling failed requests or diagnosing a rejected transport
message. The SDK separates JSON-RPC failures from MCP tool results and HTTP
status codes. A protocol error is represented by an error response with a
numeric code and message; handler failures should not be converted into
success-shaped empty objects. Catch exceptions at process boundaries, log
redacted context to stderr or the configured logger, and return a protocol
error appropriate to the request.

JSON-RPC standard codes are `-32700` parse error, `-32600` invalid request,
`-32601` method not found, `-32602` invalid params, and `-32603` internal
error. The SDK-specific codes are `-32020` header mismatch,
`-32021` missing required client capability, and `-32022` unsupported
protocol version. HTTP adapters can additionally return status errors such
as 400 for malformed requests, 401 with OAuth resource metadata when
authentication is required, 403 for insufficient scope, 404 for an unknown
route or expired legacy session, 413 for a request exceeding configured
bounds, and 431 for oversized headers. Exact mapping depends on the transport
and request phase.

Tool execution errors belong in the tool result's `isError` response field;
they are not JSON-RPC transport errors. The authoritative table is the
[error-code reference](../reference/error-codes.md). See
[HTTP authentication](../guides/auth/resource-server.md) for challenge
handling and [troubleshooting](../troubleshooting.md) for header mismatch
causes.
