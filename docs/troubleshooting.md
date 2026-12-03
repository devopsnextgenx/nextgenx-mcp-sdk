# Troubleshooting

Use this page when a local server builds but a host or client cannot complete
an MCP request. Start with the exact transport and protocol revision, then
capture a sanitized request/response and server stderr. Do not troubleshoot
by disabling TLS verification, authentication, schema validation, or
resource limits.

| Symptom | Likely cause | Fix |
|---|---|---|
| `-32020` header mismatch | `Mcp-Method`, protocol-version, or mirrored parameter header disagrees with JSON-RPC body | Send the matching method/version and make body/header values identical. |
| `-32021` missing capability | Client did not declare elicitation, sampling, roots, or task support | Negotiate the capability or use a fallback that does not require it. |
| `-32022` unsupported version | Client and server have no selected revision in common | Query discovery and use a supported revision. |
| Host reports invalid JSON on stdio | Server printed a banner or debug line to stdout | Send diagnostics to stderr and keep stdout protocol-only. |
| 401 with `resource_metadata` | No valid bearer token was supplied | Follow the trusted metadata URL and complete the configured authorization flow. |
| 403 `insufficient_scope` | Token is valid but lacks a required scope | Request the union of required scopes once, then retry with the new token. |
| 404 for a legacy session | Session expired or belongs to a different principal | Reconnect using the legacy handshake; do not reuse the identifier. |
| SSE disconnects under load | Queue cap reached or proxy buffers/closes the stream | Disable proxy buffering and tune measured limits; keep slow-reader bounds. |
| `ping` returns method not found | Current stateless revision removed `ping` | Use discovery or an application health endpoint; use `ping` only with legacy peers. |
| Claude Code entry is connected but features are missing | Registration confirms health only, not every feature | Inspect host logs and test one method at a time; update the interop record. |

These are failure modes represented in the project's header, protocol,
transport, OAuth, and interop tests and evidence. When a new failure is
reproduced, add a focused regression test and update this table. See
[error codes](reference/error-codes.md), [HTTP transport](guides/transports/streamable-http.md),
and [client compatibility](compat/client-matrix.md).
