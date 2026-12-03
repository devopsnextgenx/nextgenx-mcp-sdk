# Security checklist

Use this checklist before deploying an MCP server with access to private data,
tools, or external services. Treat both clients and server-provided metadata
as untrusted. Keep capabilities, authorization, input validation, and
resource limits as separate defenses.

- Prefer stdio for locally launched integrations. For HTTP, use TLS and
  authenticate every protected request.
- Verify JWT issuer, audience, signature, expiry, and authorization scopes;
  return a bounded challenge and fail closed.
- Do not forward a caller's bearer token to another service. Use token
  exchange or a separate upstream credential.
- Restrict tool schemas, validate business rules, bind tenant access to
  authenticated identity, and require human approval for destructive actions.
- Configure filesystem providers with a fixed sandbox root; test symlinks,
  path traversal, and target-platform behavior.
- Bound message sizes, timeouts, connections, tasks, results, caches, and
  subscription queues using `ServerLimits`.
- Keep stdio stdout protocol-only. Redact tokens and private content from
  logs, metrics, errors, traces, and task status.
- Protect request-state keys, OAuth client secrets, private signing keys, and
  token stores with a managed secret mechanism; define rotation.
- Apply CSP, permissions, and domain restrictions to Apps resources; provide
  a safe text fallback.
- Test shutdown, authentication failures, scope escalation, and overload
  behavior before production.

Use the [threat model](../THREAT_MODEL.md), [authentication guides](auth/resource-server.md),
and [limits reference](../reference/limits.md) to review details. Platform
keychains, external hosts, and signing remain manual until actually exercised.
