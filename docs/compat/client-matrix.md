# External client compatibility

Use this matrix when choosing a host or planning an interop test. A status of
`verified` means the listed interaction was run on the stated date and
version. `untested` means there is no result to report. `owner-manual` marks
checks that need a browser, interactive login, real Apps host, platform
hardware, or signing key. An SDK build or unit test is not a substitute for
those checks.

| Client | Version | Transport/behavior exercised | Status |
|---|---|---|---|
| Claude Code | CLI version not recorded in phase 3D; connection health only, 2026-10-18 | Dual-mode HTTP server, `claude mcp list` reports connected. Not an OAuth login or Tasks test. | `verified` for connection health only |
| Claude Code | Version not recorded, 2026-11-01 | Phase 4/5 registration and `mcp list`; tools/prompts/resources were not comprehensively tested in that run. | `verified` for the recorded smoke flow only |
| Claude Code OAuth login | Current installed version | Interactive authorization against the example OAuth server | `owner-manual` |
| Claude Code Tasks | Current installed version | Task polling, input approval, and cancellation | `owner-manual` |
| Claude Desktop | Not recorded | Local stdio registration and remote HTTP | `untested` |
| MCP Inspector CLI | 2.13.0, 2026-11-01 | Inspector CLI request flow against the local server, including listing and feature calls in phase evidence | `verified` for the recorded commands |
| TypeScript MCP SDK | Version not recorded, 2026-10-18 | TypeScript client connected to dual-mode server and listed tools | `verified` for `tools/list` |
| Python MCP SDK | Not recorded | No external Python SDK client run recorded | `untested` |
| Official ext-apps `basic-host` | Not recorded | Real Apps host rendering of the chart app | `owner-manual` |
| Windows host | CI result not captured in this run | Windows build, file sandbox, and keychain adapter | `owner-manual` |
| macOS host | CI result not captured in this run | macOS build and real keychain adapter | `owner-manual` |

The verified results above are drawn from [INTEROP.md](../INTEROP.md) and
phase evidence, not inferred from protocol support. Where the product version
or exact command was not recorded, the table states so rather than supplying
a guessed version. Re-run the listed flow on the target host before
production. Record its version, date, exact command, and result in
`docs/INTEROP.md`, then update this matrix and the acceptance evidence.

The owner checklist in the final report contains exact commands for the
remaining checks. The protocol revision table is in
[spec-matrix.md](spec-matrix.md).
