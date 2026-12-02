# Phase 8 progress

## Status

Slices 1 (Tasks), 2 (sampling and roots), and 3 (legacy HTTP+SSE) pass their
gates. Phase 7's registered test baseline was 480. The Phase 8 gate and
pre-existing fixtures remain unmodified; only the three required Phase 8
response fixtures were authored and added.

## Last gate

`timeout 360 scripts/verify_8.sh --slice 3 </dev/null`

```text
  PASS: legacy-sse-only server rejects Streamable HTTP (404)
  PASS: explicit --mode legacy-sse works against /sse
  PASS: client rejects an endpoint event pointing at another origin (no token/data leak)
  PASS: legacy SSE requires a token (GET /sse -> 401)
  PASS: message POST without a token -> 401 (token required on every request)
  PASS: another principal cannot post to alice's SSE session (404)
  PASS: owner can post with a token
  PASS: ctest has legacy_sse_session
  PASS: ctest has legacy_sse_origin
  PASS: ctest has legacy_sse_fallback
  PASS: ctest has legacy_sse_endpoint_origin
  PASS: ctest has legacy_sse_auth
  PASS: ctest has legacy_sse_limits
  PASS: legacy SSE is behind CPPMCP_ENABLE_LEGACY_SSE_TRANSPORT

RESULT: 90 passed, 0 failed, 1 warnings (logs: /tmp/tmp.BzfjTet1ul)
```

## Completed

- Phase 7 CSP, legacy elicitation, interop note, and baseline follow-ups.
- Tasks server API, task store, polling/update/cancel dispatch, client handles,
  HTTP/stdio examples, security checks, and focused lifecycle tests.
- Sampling and roots continuation APIs, validation, client human approval,
  limits, roots provider, legacy server-request compatibility, examples,
  fixtures, and focused tests.
- Deprecated 2024-11-05 HTTP+SSE sessions, endpoint and message events,
  per-request authorization/principal binding, bounded queues and request
  limits, explicit client mode and ordered fallback, endpoint-origin checks,
  and focused CTests.
- Spec notes record deprecated-feature status, current MRTR requirements, and
  the request-state metadata binding decision.
- Legacy experimental tasks are deferred; see `DECISIONS.md`.

## Next action

Finish slice 4: fuzz targets, remaining security and usage documentation,
evidence, sanitizer/interop validation, then run the Phase 6, Phase 7, and
all-phase regression gates.
