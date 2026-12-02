# Phase 8 evidence

## Phase 8 focused build and tests

Command:

```text
timeout 900 cmake --build build --parallel 4 </dev/null
timeout 300 ctest --test-dir build --output-on-failure -R 'cppmcp_(tasks_|task_notifications|phase8_|http_handler)' </dev/null
```

Observed build tail:

```text
[ 99%] Built target cppmcp_core_tests
[100%] Built target cppmcp_tasks_tests
```

Observed focused test result:

```text
100% tests passed, 0 tests failed out of 73
Total Test time (real) =   0.32 sec
```

The registered CTest inventory after the Phase 8 validation matrix was added:

```text
Total Tests: 562
```

This is the current registered suite count, not the historical Phase 7 baseline.
The Phase 7 baseline recorded by the phase instructions is 480.

## Slice 3 legacy SSE gate

Command:

```text
timeout 360 scripts/verify_8.sh --slice 3 </dev/null
```

Observed result from the completed Slice 3 run:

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

RESULT: 90 passed, 0 failed, 1 warnings
```

The warning is the declared deferral of optional 2025-11-25 experimental core
Tasks. No external Inspector-over-legacy-SSE or Claude Code Tasks result is
claimed here.

## Slice 4 final gate

Command:

```text
timeout 3600 scripts/verify_8.sh --slice 4 --sanitizers --interop </dev/null
```

Observed final output:

```text
  PASS: ctest discovers 562 tests
  PASS: ctest passes
  PASS: >= 19 fuzz targets
  PASS: Inspector over the legacy SSE transport
  WARN: If you have Claude Code's v2 runtime, test tasks against the example server and record it in docs/INTEROP.md
  PASS: sanitizer [address,undefined]: tests pass, zero findings
  PASS: sanitizer [thread]: tests pass, zero findings

RESULT: 111 passed, 0 failed, 2 warnings (logs: /tmp/tmp.Zo1Ah4MtkI)
```

The other warning is the documented deferral of optional legacy experimental
Tasks. The gate also passed all Tasks, sampling/roots, legacy SSE, documentation,
and installed-consumer checks. The external Claude Code Tasks run was not
performed.

## Prior-phase regression gates

Ran:

```text
timeout 7200 scripts/verify_all.sh </dev/null
```

The script completed with exit code 0. Its gate summaries were:

```text
verify_3b: RESULT: 42 passed, 0 failed
verify_3c: RESULT: 35 passed, 0 failed, 0 warnings
verify_3d: RESULT: 58 passed, 0 failed, 0 warnings
verify_4: RESULT: 70 passed, 0 failed, 0 warnings
verify_5: RESULT: 107 passed, 0 failed, 0 warnings
verify_5b: RESULT: 86 passed, 0 failed, 1 warnings
verify_6: RESULT: 131 passed, 0 failed, 0 warnings
verify_7: RESULT: 95 passed, 0 failed, 0 warnings
```

Phase 5B's informational warning says `CONFORMANCE_CMD` was not set, so that
external conformance command was not run by `verify_all.sh`.
