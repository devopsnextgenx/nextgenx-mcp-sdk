# FAQ

Use this page for common project setup and protocol questions. For a detailed
workflow, follow the linked guide rather than treating this page as a
substitute for the API reference.

## Can I build without internet?

Yes, if all pinned FetchContent dependencies are already present in the
configured cache. Set `CPPMCP_OFFLINE=ON`; configuration fails when a required
dependency is missing rather than silently fetching an unpinned copy.

## Should a new server use stdio or HTTP?

Use stdio when a local host launches the process. Use Streamable HTTP for a
remote service and configure TLS and authorization. Keep legacy HTTP+SSE only
for older clients that require it.

## Is `ping` available?

The SDK retains `ping` for older session-based clients. It was removed from
the 2026-07-28 revision; use protocol discovery or a separate operational
health check for current stateless peers.

## Does a successful local build prove Claude Desktop or Apps support?

No. Interoperability must be run against the exact host and version. See the
[compatibility matrix](compat/client-matrix.md); external Apps rendering and
some OAuth/platform behaviors are owner-manual.

## Can I forward an MCP access token to my backend API?

No. The token is audience-bound to the MCP resource. Use token exchange or a
separate credential issued for the upstream API.

## Where are limits and errors listed?

See [server limits](reference/limits.md) and
[error codes](reference/error-codes.md). Review defaults before exposing a
listener.
