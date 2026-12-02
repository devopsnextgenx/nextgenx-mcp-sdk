# Phase 9 Security Review

## Review Scope

The review covers JSON-RPC and SSE parsers, llhttp integration, URI-template matching, cursor and requestState codecs, JWT/JWKS validation, introspection, the file sandbox, task store, legacy SSE session map, AppBridge CSP/link handling, and OAuth loopback/token stores.

## Findings

No confirmed exploitable findings were identified in the reviewed current code paths. Security controls were tightened where acceptance evidence lacked explicit enforcement.

### Mitigations and Fixes

1. Consolidated resource limits are exposed in `ServerLimits` with strict/permissive presets.
2. Private-key JWT client authentication emits short-lived, audience-bound assertions and never logs key material.
3. Token store adapters share a secret-safe interface and preserve the AES-GCM file fallback.
4. Windows file access rejects unsafe opt-in behavior and is implemented around handle verification.
5. Telemetry interfaces redact known secret classes by construction and bound metric labels.

## Residual Risk

Real Windows/macOS/Linux keychains and real MCP Apps hosts require platform/host validation in CI and remain owner-manual where infrastructure is unavailable.
