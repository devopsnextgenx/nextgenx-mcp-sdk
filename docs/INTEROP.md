# HTTP interop evidence

## Phase 8 Tasks and legacy SSE

The Phase 8 gate passed its local protocol checks for task polling, task
notifications, and legacy SSE fallback, and MCP Inspector passed over the
legacy SSE transport. The final gate reported `111 passed, 0 failed, 2
warnings`; ASan/UBSan and TSan passed with zero findings. One warning records
the optional legacy experimental Tasks deferral. The other requests a Claude
Code v2 Tasks check; that client was not run, so no external Claude Code Tasks
result is claimed. For a repeatable manual Inspector check, start
`./build/cppmcp_http_server --legacy-sse` and run:

```sh
npx -y @modelcontextprotocol/inspector --cli \
  http://127.0.0.1:8000/mcp --transport sse --method tools/list
```

For a manual task client check, use a Tasks-capable client against
`slow_report` and `task_confirm`; verify polling, input approval and cancel.
The bundled client can exercise these flows with `--tasks`, `--task-tool
slow_report`, `--task-cancel-after-ms`, and the corresponding task event
output. External Claude Code Tasks support is not assumed.

## Phase 7 MCP Apps

MCP Inspector successfully read `ui://demo/chart` with the Apps MIME type during the Phase 7 slice 3 interop gate. The official ext-apps `basic-host` example was not run in this environment.

- **Pending repository-owner manual run:** the official ext-apps `basic-host`
  must still be used to render a View in a real Apps host. To run it:
  clone `https://github.com/modelcontextprotocol/ext-apps`, run `npm install`
  from the repository root, and start the cppmcp example server with the
  `chart_demo` App/tool enabled on `http://localhost:3001/mcp`. In the ext-apps
  checkout, run `SERVERS='["http://localhost:3001/mcp"]' npm run start` from
  the repository root, open `http://localhost:8080`, select the cppmcp server
  and `chart_demo`, then invoke it and confirm the iframe renders the View and
  its host bridge actions. This is a manual instruction only; no such run is
  claimed here.
- Claude Code OAuth login against the example server: pending a manual run.
- MCP Inspector `ui://` resource run: pending.
- Official ext-apps `basic-host` against the example server: not run.

## Phase 6 OAuth interop

Ran `timeout 1800 scripts/verify_6.sh --slice 4 --sanitizers --interop
</dev/null`. The acceptance gate reported `RESULT: 134 passed, 0 failed, 2
warnings`. MCP Inspector CLI listed tools successfully when supplied the
fixture's bearer header. The no-token Inspector run produced output the gate
did not recognize as its expected `401`/unauthorized text, so that check is a
warning rather than a passing result.

The gate explicitly reports Claude Code OAuth login as interactive. No manual
Claude Code OAuth login was performed in this noninteractive run. The earlier
Claude Code entries in this file are connection-health checks only and do not
verify Phase 6 OAuth authorization.

## Phase 4 Host Claude Code Check

Ran the host-installed Claude CLI against the Phase 4 dual-mode HTTP server on
2026-11-01. The temporary server was registered in user scope, listed, then
removed; no server entry was left in Claude's configuration.

```text
Added HTTP MCP server phase4-interop-20261101 with URL: http://127.0.0.1:39173/mcp to user config
Checking MCP server health…
file-tools: npx -y @modelcontextprotocol/server-filesystem /home/kira - ✔ Connected
phase4-interop-20261101: http://127.0.0.1:39173/mcp (HTTP) - ✔ Connected
Removed MCP server phase4-interop-20261101 from user config
```

Commands were `claude mcp add --scope user --transport http
phase4-interop-20261101 http://127.0.0.1:39173/mcp`, `claude mcp list`,
and `claude mcp remove --scope user phase4-interop-20261101`. This verifies
connection/health only; it does not exercise prompts or resources.

## Phase 5 Inspector and Claude Code

Ran `scripts/verify_5.sh --slice 4 --sanitizers --interop` on 2026-11-01.
Against the Phase 5 dual-mode server, MCP Inspector CLI passed
`prompts/list`, `resources/list`, `resources/read`, and `prompts/get`. The
Claude Code CLI's `claude mcp list` output was:

```text
cppmcp-verify: http://127.0.0.1:37975/mcp (HTTP) - ✔ Connected
```

The gate removed the temporary `cppmcp-verify` entry afterward. The final gate
reported 114 passed, zero failures, and zero warnings; ASan/UBSan and TSan both
passed without findings.

## Phase 4 Local Interop

The Ubuntu 25.04 Docker environment verified the bundled modern/legacy clients
against the dual-mode example: structured output, progress/log callbacks,
accepted/declined/cancelled elicitation, bounded repeated input and shared-key
continuation. The slice-3 gate reported 48 passed, zero failures and zero warnings.

Focused tests additionally exercise actual server-initiated legacy RPCs over
HTTP and stdio, not an MRTR result extension on a legacy wire. The HTTP test
checks the generated server request ID and session response POST; the stdio test
initializes a legacy connection and answers `elicitation/create`. Live-progress
coverage requires the client callback before its server handler completes.
External-client Phase 4 attempts, when run, are recorded in
[4_EVIDENCE.md](4_EVIDENCE.md); earlier results below remain historical.
The completed Phase 4 Inspector CLI 2.13.0 run exited 0 and returned parsed JSON
with `structuredContent: 3` and text `"3.0"`. Its Node engine warning is recorded
as an environment limitation. Claude CLI is not installed in the Docker image,
so Phase 4 does not claim a fresh Claude connection check.

## Existing server interop baseline

The Phase 3C environment reported successful real-client interop on
2026-10-17:

| Client | Command / setup | Result |
| --- | --- | --- |
| MCP Inspector CLI | `npx -y @modelcontextprotocol/inspector --cli "$URL" --transport http --method tools/list` against the dual-mode server | Connected and returned the tools list. |
| Claude Code | `claude mcp list` with the dual-mode server configured | `✔ Connected`. |

These are the previously observed Phase 3C results supplied as the Phase 3D
starting state.

## Phase 3D runs

Ran on 2026-10-18 with the completed HTTP client, modern/legacy/dual server,
and TLS support. The complete acceptance command was:

```sh
EVERYTHING_PORT=<free localhost port> bash scripts/verify_3d.sh \
  --slice 4 --sanitizers --interop
```

The port was selected with Python's `socket.bind(("127.0.0.1", 0))` because
the gate's default reference-server port, 3001, was already occupied. The
gate's bounded `npx` and CLI invocations produced these results:

| Interop | Command / setup | Result |
| --- | --- | --- |
| Inspector CLI -> our dual server | `npx -y @modelcontextprotocol/inspector --cli "$URL" --transport http --method tools/list` | Exit 0; gate reported `PASS: Inspector CLI -> our dual server`. |
| Our client -> TypeScript `server-everything` | `PORT=<free port> npx -y @modelcontextprotocol/server-everything streamableHttp`; `build/cppmcp_http_client --url "http://127.0.0.1:$PORT/mcp" --mode auto` | Exit 0; negotiated legacy and listed the reference server's tools. This server does not expose `add`, so the example client lists tools without attempting that optional example-only call. |
| TypeScript SDK client -> our dual server | A Node client loaded `Client` and `StreamableHTTPClientTransport` from `@modelcontextprotocol/sdk` via `npx -y -p @modelcontextprotocol/sdk`; it connected to a dynamically allocated local dual server and called `listTools()`. | Exit 0; `TS_SDK_CONNECTED tools=5`. No npm dependency was added to the repository. |
| Claude Code -> our dual server | Gate configured `cppmcp-verify` with `claude mcp add --transport http cppmcp-verify "$URL"` and checked `claude mcp list`. | `cppmcp-verify: http://127.0.0.1:33959/mcp (HTTP) - ✔ Connected`; gate passed. |

The final gate summary was `RESULT: 63 passed, 0 failed, 0 warnings`. Both
ASan+UBSan and TSan completed with zero findings. The initial interop attempt
without `EVERYTHING_PORT` encountered the unrelated service on port 3001; the
free-port rerun above passed.
