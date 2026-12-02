# Legacy HTTP+SSE transport

> **Deprecated.** The 2024-11-05 HTTP+SSE transport was superseded by
> Streamable HTTP in protocol 2025-03-26. Enable it only when interoperability
> with an older client or bridge requires it. Prefer Streamable HTTP for new
> deployments.

Compile it in or out with `CPPMCP_ENABLE_LEGACY_SSE_TRANSPORT` (default `ON`).
When enabled, `HttpHandlerOptions` can configure the SSE path, messages path,
session/queue limits and timeouts. The server opens `GET /sse` (configurable),
sends an `endpoint` event first, then accepts JSON-RPC `POST`s at the advertised
URI. The endpoint URI is relative in the SDK server; the client resolves it
against the SSE URL and refuses any different scheme, host, or port before
sending data or credentials. All server messages use SSE `message` events.

```sh
./build/cppmcp_http_server --legacy-sse
./build/cppmcp_http_client --url http://127.0.0.1:8000/mcp --mode legacy-sse
```

With the default `prefer_modern` client policy, negotiation tries modern
Streamable HTTP, legacy Streamable HTTP, then the legacy SSE compatibility
fallback. `--mode legacy-sse` selects the legacy SSE path explicitly.
`--legacy-sse-only` serves the old transport without accepting Streamable HTTP
POSTs on the main path.

The server validates Host and Origin, authenticates the stream open and every
message POST, binds each session to its authenticated principal, bounds session
and queue resources, and does not use a query-provided session ID as identity.
Treat this transport as legacy-only and migrate callers to Streamable HTTP;
see [`SECURITY.md`](SECURITY.md).
