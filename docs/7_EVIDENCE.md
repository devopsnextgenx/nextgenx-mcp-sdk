# Phase 7 Evidence

## Slice 1

Ran `timeout 300 scripts/verify_7.sh --slice 1 </dev/null`.

```text
RESULT: 50 passed, 0 failed, 0 warnings
```

## Slice 2

Ran `timeout 300 scripts/verify_7.sh --slice 2 </dev/null`.

```text
APP discovered tool=chart_demo ui=ui://demo/chart
APP resource mime=text/html;profile=mcp-app bytes=1747
APP csp default-src 'none'
APP view initialized
APP tool-input delivered
APP tool-result delivered
APP view tools/call chart_refresh allowed
APP view tools/call model_only denied
APP view open-link javascript denied
APP view resources/read denied
APP teardown ok
RESULT: 82 passed, 0 failed, 0 warnings
```

## Slice 3

Ran `timeout 1800 scripts/verify_7.sh --slice 3 --sanitizers --interop </dev/null`.

```text
ctest discovers 480 tests
ctest passes
sanitizer [address,undefined]: tests pass, zero findings
sanitizer [thread]: tests pass, zero findings
Inspector reads the ui:// resource
RESULT: 98 passed, 0 failed, 1 warnings
```
