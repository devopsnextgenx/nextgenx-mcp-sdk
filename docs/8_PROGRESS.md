# Phase 8 progress

## Status

Slices 1 (Tasks) and 2 (sampling and roots) pass their gates. Phase 7's
registered test baseline was 480. The Phase 8 gate and pre-existing fixtures
remain unmodified; only the three required Phase 8 response fixtures were
authored and added.

## Last gate

`timeout 600s scripts/verify_8.sh --slice 2 </dev/null`

```text
  PASS: client handles sampling (modern)
  PASS: denied sampling does not reach the model result (modern)
  PASS: client clamps maxTokens to its cap (modern)
  PASS: client provides roots (modern)
  PASS: client handles sampling (legacy)
  PASS: denied sampling does not reach the model result (legacy)
  PASS: client clamps maxTokens to its cap (legacy)
  PASS: client provides roots (legacy)
  PASS: client without a sampling handler fails cleanly (no silent approval)
  PASS: ctest has sampling_modern_mrtr
  PASS: ctest has sampling_legacy
  PASS: ctest has sampling_approval
  PASS: ctest has sampling_limits
  PASS: ctest has roots_modern
  PASS: ctest has roots_legacy

RESULT: 61 passed, 0 failed, 1 warnings
```

## Completed

- Phase 7 CSP, legacy elicitation, interop note, and baseline follow-ups.
- Tasks server API, task store, polling/update/cancel dispatch, client handles,
  HTTP/stdio examples, security checks, and focused lifecycle tests.
- Sampling and roots continuation APIs, validation, client human approval,
  limits, roots provider, legacy server-request compatibility, examples,
  fixtures, and focused tests.
- Spec notes record deprecated-feature status, current MRTR requirements, and
  the request-state metadata binding decision.
- Legacy experimental tasks are deferred; see `DECISIONS.md`.

## Next action

Implement the deprecated 2024-11-05 HTTP+SSE transport and same-origin client
fallback, then run `scripts/verify_8.sh --slice 3`.
