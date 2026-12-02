# Threat Model

This model uses STRIDE: Spoofing, Tampering, Repudiation, Information Disclosure, Denial of Service, and Elevation of Privilege.

## Assets and Trust Boundaries

Assets include access and refresh tokens, client private keys, OAuth registrations, JSON-RPC messages, tasks, sampling approvals, roots, MCP Apps UI resources, file-provider data, session/requestState state, JWKS and introspection responses, and telemetry.

```mermaid
flowchart LR
  C[Untrusted MCP client] -->|stdio or HTTP/SSE| S[cppmcp server]
  S -->|JWT/JWKS/introspection| AS[Authorization server]
  S --> F[File provider / OS]
  S --> T[Task and requestState stores]
  S --> A[AppBridge / embedded host]
  CL[OAuth client] --> LB[Loopback listener]
  CL --> AS
  CL -->|OS keychain or file token store| KS[Token store]
```

## Threats and Mitigations

| Surface | STRIDE | Threat | Mitigation | Test/Gate |
|---|---|---|---|---|
| stdio | Tampering/DoS | Malformed or oversized messages | Length checks, JSON-RPC validation, request limits | limits_http; fuzz/sanitizers |
| Streamable HTTP | Spoofing/DoS | Header smuggling, slowloris, oversized bodies | Header/body/target bounds, timeouts, host/origin validation | http_server_*; limits_http |
| legacy SSE / HTTP+SSE | DoS | Session floods and queue growth | Session, stream, queue and timeout limits | legacy_sse_*; limits_sessions |
| OAuth resource server | Spoofing/Tampering | Forged JWT, weak issuer/audience checks | Exact issuer/audience, JWKS pinning, replay-resistant controls | jwt_*; jwks_* |
| OAuth client | Information Disclosure/Spoofing | Loopback hijack or key/log leakage | Loopback-only validation, private_key_jwt, redaction | private_key_jwt_*; logger_redaction |
| JWKS/introspection | Spoofing/DoS | Poisoned or oversized metadata | Size/cache bounds, refresh and failure limits | jwks_*; limits_auth |
| token stores | Information Disclosure | Plaintext or over-broad key storage | AES-GCM file fallback and OS keychain adapters | keychain_store_mock_* |
| file provider | Elevation/Tampering | Traversal, symlinks, junctions and Windows aliases | Component walking, handle verification and reserved-name rejection | file_sandbox; file_sandbox_windows_* |
| URI templates/cursors/requestState | Tampering/DoS | Ambiguous templates and cursor forgery | Strict matching, signed codecs, size/depth limits | uri_template_*; cursor_* |
| tasks | Repudiation/DoS | Cross-principal access or quota exhaustion | Principal binding, quotas, TTL and result-size limits | tasks_*; limits_tasks |
| sampling/roots | Elevation/DoS | Excessive approvals or URI scope | Iteration/root/message bounds and approval checks | sampling_*; roots_* |
| MCP Apps/AppBridge | Tampering/Information Disclosure | Arbitrary links, CSP bypass or oversized messages | CSP validation, link policy, message/rate limits | appbridge_* |
| JSON-RPC/SSE/parsers | Tampering/DoS | Parser differentials and malformed frames | Strict framing, UTF-8 checks and fuzz/regression suites | sse_*; jsonrpc_*; fuzz_all |
| denial of service | DoS | Resource exhaustion across all surfaces | Consolidated ServerLimits, fail-closed defaults and quotas | limits_* |

Residual risks include real cloud keychain availability, host/browser implementation behavior, and protocol deployments where operators weaken strict presets.
