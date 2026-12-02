# Phase 8 progress

## Status

In progress. The Phase 8 gate script is present and owner-managed; it has not
been modified. Phase 7's registered test baseline is 480.

## Last gate

`timeout 600s scripts/verify_8.sh --slice 1 </dev/null`

```text
== build (build)
  PASS: configure and build
  FAIL: server failed to start
http_server: unknown or incomplete option: --legacy-sse
```

## Completed

- Updated the Apps host CSP defaults to support inline script/style content in
  a single HTML View while keeping undeclared external origins blocked.
- Added `appbridge_csp_inline_view` coverage.
- Recorded ext-apps CSP rationale and the pending real `basic-host` manual run.

## Next action

Implement Tasks support in the library, then rerun the slice 1 gate. Legacy SSE
must be available for the gate's server startup and will be completed under
slice 3.
