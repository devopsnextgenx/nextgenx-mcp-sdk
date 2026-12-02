# Phase 8 progress

## Status

Slice 1 (Tasks extension) passes its gate. Phase 7's registered test baseline
was 480. The Phase 8 gate and pre-existing fixtures remain unmodified; the
task acceptance fixture was added for the gate contract.

## Last gate

`timeout 600s scripts/verify_8.sh --slice 1 </dev/null`

```text
  PASS: client creates, polls and collects a task
  PASS: client cancels a task
  PASS: client answers a task's input request
  PASS: client without --tasks gets the synchronous result
  PASS: stdio server creates tasks too
  PASS: ctest has tasks_get_polling
  PASS: ctest has tasks_cancel
  PASS: ctest has tasks_input_required
  PASS: ctest has tasks_owner_binding
  PASS: ctest has tasks_ttl
  PASS: ctest has tasks_store_two_instance
  PASS: ctest has tasks_removed_methods
  WARN: no legacy_tasks tests: record the decision to skip legacy tasks in DECISIONS.md

RESULT: 39 passed, 0 failed, 1 warnings
```

## Completed

- Phase 7 CSP, legacy elicitation, interop note, and baseline follow-ups.
- Tasks server API, task store, polling/update/cancel dispatch, client handles,
  HTTP/stdio examples, security checks, and focused lifecycle tests.
- Task IDs use OpenSSL CSPRNG output; tasks are persisted before the create
  response and are principal-bound in the store.
- Legacy experimental tasks are deferred; see `DECISIONS.md`.

## Next action

Implement sampling and roots in the modern input-request flow and the legacy
server-request compatibility flow, then run `scripts/verify_8.sh --slice 2`.
