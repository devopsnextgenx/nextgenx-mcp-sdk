#!/usr/bin/env bash
# scripts/verify_8.sh : executable acceptance gate for Phase 8.
# Scope: tasks extension (io.modelcontextprotocol/tasks), sampling + roots (MRTR and legacy layer), legacy 2024-11-05 HTTP+SSE transport.
# Usage: scripts/verify_8.sh [--slice N] [--sanitizers] [--interop]
# Env:   BUILD_DIR (default build), HTTP_BIN, CLIENT_BIN, STDIO_BIN, AS_BIN, SKIP_BUILD=1
#
# ======================= CONTRACT (examples implemented through the PUBLIC API) =======================
# http_server flags (new): --legacy-sse (also serve the 2024-11-05 transport) | --legacy-sse-only (ONLY that transport)
#                          --legacy-sse-endpoint-origin URL (TEST ONLY: advertise the messages endpoint on this origin)
#                          --task-ttl-ms N (default 60000)  --task-max-per-principal N (default 16)
#   (existing flags unchanged, incl. auth flags from Phase 6 and --mode modern|legacy|dual)
# Tools registered in BOTH http_server and stdio_server:
#   slow_report {steps:integer 1..20, step_ms:integer 0..1000}  task mode OPTIONAL: when the request declares the tasks extension the server
#        returns resultType "task" and finishes in the background; otherwise it runs synchronously. Final text "report done".
#        While working it updates statusMessage ("step i of n"). Requires scope mcp:use under auth.
#   task_confirm {}  task mode ALWAYS (needs the tasks extension, otherwise isError): asks via elicitation (form) for {confirm:boolean};
#        accept+confirm=true -> text "confirmed"; otherwise "not confirmed". The task goes to input_required with inputRequests.
#   summarize_with_llm {text}  uses SAMPLING: asks the client for a completion (messages non-empty, maxTokens 1000) and returns
#        "Summary: <model text>"
#   list_my_roots {}           uses ROOTS: returns the root URIs, one per line
# Fixtures authored by the agent from the specs (scripts/fixtures/), each containing the placeholder key __KEY__:
#   task_accept_response.json   inputResponses accepting the task_confirm elicitation with {confirm:true}
#   sampling_response.json      inputResponses answering the sampling request: assistant text "SUMMARY", model "test-model", stopReason "endTurn"
#   roots_response.json         inputResponses answering roots/list with a single root file:///workspace (name "ws")
# http_client flags (new): --tasks (declare the tasks extension and wait for completion)  --task-cancel-after-ms N
#     --sampling-reply TEXT --sampling-approve auto|deny --sampling-max-tokens-cap N   --roots URI (repeatable)
#   stdout events: TASK created id=<id> | TASK status <status> | TASK cancelled | SAMPLING requested max_tokens=<n> | SAMPLING approved|denied
#                  ROOTS provided <n> ; MODE legacy-sse (negotiated 2024-11-05 transport) ; RESULT <json> as before
# ======================================================================================================
set -u

SLICE=4; SAN=0; INTEROP=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --slice) SLICE="$2"; shift 2 ;;
    --sanitizers) SAN=1; shift ;;
    --interop) INTEROP=1; shift ;;
    *) echo "unknown argument: $1"; exit 2 ;;
  esac
done

PASS=0; FAIL=0; WARN=0
ok()   { echo "  PASS: $1"; PASS=$((PASS+1)); }
bad()  { echo "  FAIL: $1"; FAIL=$((FAIL+1)); }
warn() { echo "  WARN: $1"; WARN=$((WARN+1)); }
check() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$d"; else bad "$d"; fi; }
need() { command -v "$1" >/dev/null 2>&1 || { echo "missing required tool: $1"; exit 2; }; }
for t in curl jq python3; do need "$t"; done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT" || exit 2
BUILD="${BUILD_DIR:-build}"
JOBS="$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)"
LOG_DIR="$(mktemp -d)"
PIDS=(); LAST_PID=""
cleanup() { for p in "${PIDS[@]:-}"; do [[ -n "$p" ]] && kill "$p" 2>/dev/null; done; wait 2>/dev/null; }
trap cleanup EXIT

if [[ "${SKIP_BUILD:-0}" != 1 ]]; then
  need cmake; need git
  echo "== build ($BUILD)"
  if cmake -S . -B "$BUILD" >"$LOG_DIR/cfg.log" 2>&1 && cmake --build "$BUILD" -j"$JOBS" >"$LOG_DIR/build.log" 2>&1; then ok "configure and build"
  else bad "configure and build (see $LOG_DIR/build.log)"; tail -20 "$LOG_DIR/build.log"; exit 1; fi
fi
find_bin() { find "$BUILD" -type f -perm -u+x \( -name "$1" -o -name "cppmcp_$1" \) 2>/dev/null | head -n1; }
HTTP_BIN="${HTTP_BIN:-$(find_bin http_server)}"; CLIENT_BIN="${CLIENT_BIN:-$(find_bin http_client)}"
STDIO_BIN="${STDIO_BIN:-$(find_bin stdio_server)}"; AS_BIN="${AS_BIN:-$(find_bin test_authserver)}"
[[ -z "$HTTP_BIN" ]]   && { bad "http_server binary not found"; exit 1; }
[[ -z "$CLIENT_BIN" ]] && { bad "http_client binary not found"; exit 1; }

free_port() { python3 -c 'import socket;s=socket.socket();s.bind(("127.0.0.1",0));print(s.getsockname()[1])'; }
wait_port() { for _ in $(seq 1 60); do curl -s -m 2 -o /dev/null "http://127.0.0.1:$1/" && return 0; sleep 0.1; done; return 1; }
start_srv() { local p="$1"; shift; "$HTTP_BIN" --port "$p" "$@" >"$LOG_DIR/server-$p.log" 2>&1 & LAST_PID=$!; PIDS+=("$LAST_PID"); wait_port "$p" && kill -0 "$LAST_PID" 2>/dev/null; }
run_client() { timeout "${CLIENT_TIMEOUT:-60}" "$CLIENT_BIN" "$@" </dev/null 2>&1; }

KEY="00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff"
PORT="$(free_port)"; BASE="http://127.0.0.1:$PORT"; URL="$BASE/mcp"
start_srv "$PORT" --mode dual --legacy-sse --request-state-key "$KEY" --task-ttl-ms 3000 --task-max-per-principal 3 \
  || { bad "server failed to start"; cat "$LOG_DIR/server-$PORT.log"; exit 1; }
ok "server running on :$PORT (dual + legacy-sse, task ttl 3s, max 3 tasks)"

MH=(-H "Content-Type: application/json" -H "Accept: application/json, text/event-stream" -H "MCP-Protocol-Version: 2026-07-28")
TASKCAP='{"extensions":{"io.modelcontextprotocol/tasks":{}}}'
CAPS='{}'
mbody() { jq -nc --arg m "$1" --argjson p "$2" --argjson caps "$CAPS" '{jsonrpc:"2.0",id:1,method:$m,params:($p + {_meta:{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientInfo":{name:"verify",version:"0"},"io.modelcontextprotocol/clientCapabilities":$caps}})}'; }
# mreq URL METHOD NAME PARAMS [AUTH_TOKEN]
mreq() {
  local extra=(-H "Mcp-Method: $2"); [[ -n "$3" ]] && extra+=(-H "Mcp-Name: $3"); [[ -n "${5:-}" ]] && extra+=(-H "Authorization: Bearer $5")
  curl -sS -m 30 -D "$LOG_DIR/m.hdr" -o "$LOG_DIR/m.body" "${MH[@]}" "${extra[@]}" -d "$(mbody "$2" "$4")" "$1" >/dev/null 2>&1
  if grep -qi '^content-type: *text/event-stream' "$LOG_DIR/m.hdr"; then grep '^data:' "$LOG_DIR/m.body" | sed 's/^data: *//' | jq -c 'select(has("result") or has("error"))' | tail -n1; else cat "$LOG_DIR/m.body"; fi
}
tcall() { mreq "$URL" tools/call "$1" "$(jq -nc --arg n "$1" --argjson a "$2" '{name:$n,arguments:$a}')" "${3:-}"; }
tget()  { mreq "$URL" tasks/get "" "$(jq -nc --arg t "$1" '{taskId:$t}')" "${2:-}"; }
wait_status() { # wait_status TASKID WANT [TOKEN] [TIMEOUT_S] -> prints last tasks/get
  local want="$2" end=$(( $(date +%s) + ${4:-10} )) r=""
  while (( $(date +%s) < end )); do r="$(tget "$1" "${3:-}")"; [[ "$(echo "$r" | jq -r '.result.status // empty')" == "$want" ]] && { echo "$r"; return 0; }; sleep 0.3; done
  echo "$r"; return 1
}

echo "== slice 1: tasks extension"
CAPS='{}'; r="$(mreq "$URL" server/discover "" '{}')"
echo "$r" | jq -e '(.result.capabilities.extensions["io.modelcontextprotocol/tasks"]|type=="object") and (.result.capabilities|has("tasks")|not)' >/dev/null 2>&1 \
  && ok "tasks advertised under capabilities.extensions (no top-level capabilities.tasks)" || bad "tasks capability advertisement wrong (${r:0:200})"
CAPS='{}'; r="$(tcall slow_report '{"steps":2,"step_ms":50}')"
echo "$r" | jq -e '(.result.resultType != "task") and (.result|tostring|test("report done"))' >/dev/null 2>&1 && ok "no tasks extension declared: synchronous result" || bad "must run synchronously without the extension (${r:0:200})"
CAPS="$TASKCAP"; r="$(tcall slow_report '{"steps":4,"step_ms":150}')"; echo "-- task created: ${r:0:300}"
echo "$r" | jq -e '(.result.resultType=="task") and (.result.taskId|type=="string") and (.result.status=="working") and (.result.pollIntervalMs|type=="number") and (.result|has("ttlMs")) and (.result.createdAt|type=="string")' >/dev/null 2>&1 \
  && ok "extension declared: CreateTaskResult (taskId, status, pollIntervalMs, ttlMs, createdAt)" || bad "CreateTaskResult malformed"
TID="$(echo "$r" | jq -r '.result.taskId // empty')"
(( ${#TID} >= 22 )) && ok "taskId is long enough to be unguessable (${#TID} chars)" || bad "taskId too short (${#TID})"
r="$(tget "$TID")"; echo "$r" | jq -e '(.result.resultType=="complete") and (.result.taskId==$t) and (.result.status|IN("working","input_required","completed"))' --arg t "$TID" >/dev/null 2>&1 && ok "tasks/get returns the task (resultType complete)" || bad "tasks/get shape wrong (${r:0:200})"
seen_msg=0; for i in 1 2 3 4; do r="$(tget "$TID")"; [[ -n "$(echo "$r" | jq -r '.result.statusMessage // empty')" ]] && seen_msg=1; sleep 0.1; done
(( seen_msg )) && ok "statusMessage reported while working" || warn "no statusMessage observed (timing-dependent)"
r="$(wait_status "$TID" completed)"; echo "-- completed: ${r:0:300}"
echo "$r" | jq -e '.result.status=="completed" and (.result|tostring|test("report done"))' >/dev/null 2>&1 && ok "terminal tasks/get carries the result inline" || bad "task did not complete with the result inline"
for gone in tasks/list tasks/result; do r="$(mreq "$URL" "$gone" "" '{}')"; echo "$r" | jq -e '.error.code==-32601' >/dev/null 2>&1 && ok "$gone removed -> -32601" || bad "$gone must be -32601"; done
r="$(tget "nope-nope-nope-nope-nope-nope")"; echo "$r" | jq -e '.error.code==-32602' >/dev/null 2>&1 && ok "unknown taskId -> -32602" || bad "unknown taskId should be -32602"
r="$(mreq "$URL" tasks/get "" '{}')"; echo "$r" | jq -e '.error.code==-32602' >/dev/null 2>&1 && ok "missing taskId -> -32602" || bad "missing taskId should be -32602"
# cancel
CAPS="$TASKCAP"; r="$(tcall slow_report '{"steps":20,"step_ms":300}')"; CT="$(echo "$r" | jq -r '.result.taskId // empty')"
r="$(mreq "$URL" tasks/cancel "" "$(jq -nc --arg t "$CT" '{taskId:$t}')")"; echo "$r" | jq -e '.result.resultType=="complete"' >/dev/null 2>&1 && ok "tasks/cancel acknowledged" || bad "tasks/cancel failed (${r:0:160})"
r="$(wait_status "$CT" cancelled "" 5)" && ok "cancelled task reaches status cancelled promptly" || bad "task did not become cancelled"
# input_required
CAPS='{"extensions":{"io.modelcontextprotocol/tasks":{}},"elicitation":{"form":{}}}'; r="$(tcall task_confirm '{}')"; IT="$(echo "$r" | jq -r '.result.taskId // empty')"
r="$(wait_status "$IT" input_required "" 6)"; echo "-- input_required: ${r:0:300}"
echo "$r" | jq -e '(.result.status=="input_required") and (.result.inputRequests|length>=1)' >/dev/null 2>&1 && ok "task goes to input_required with inputRequests" || bad "task_confirm must reach input_required"
K="$(echo "$r" | jq -r '((.result.inputRequests // {}) | keys[0]) // empty')"
if [[ -n "$K" && -s scripts/fixtures/task_accept_response.json ]]; then
  A="$(sed "s/__KEY__/$K/g" scripts/fixtures/task_accept_response.json)"
  r="$(mreq "$URL" tasks/update "" "$(jq -nc --arg t "$IT" --argjson ir "$A" '{taskId:$t,inputResponses:$ir}')")"; echo "$r" | jq -e '.result.resultType=="complete"' >/dev/null 2>&1 && ok "tasks/update acknowledged" || bad "tasks/update failed (${r:0:160})"
  r="$(wait_status "$IT" completed "" 8)"; echo "$r" | jq -e '.result|tostring|test("confirmed")' >/dev/null 2>&1 && ok "task resumes and completes after the input response" || bad "task did not complete after tasks/update"
else bad "no inputRequests key or scripts/fixtures/task_accept_response.json missing"; fi
CAPS='{}'; r="$(tcall task_confirm '{}')"; echo "$r" | jq -e '(.result.isError==true) or (.error != null)' >/dev/null 2>&1 && ok "always-task tool without the extension is refused cleanly" || bad "task_confirm without the extension must fail cleanly"
# TTL and quota
CAPS="$TASKCAP"; r="$(tcall slow_report '{"steps":1,"step_ms":0}')"; XT="$(echo "$r" | jq -r '.result.taskId // empty')"; wait_status "$XT" completed "" 5 >/dev/null; sleep 4
r="$(tget "$XT")"; echo "$r" | jq -e '.error.code==-32602' >/dev/null 2>&1 && ok "expired task (ttl 3s) is gone -> -32602" || bad "task should expire after its TTL"
ids=(); for i in 1 2 3 4; do r="$(tcall slow_report '{"steps":20,"step_ms":500}')"; ids+=("$(echo "$r" | jq -r '.result.taskId // empty')"); last="$r"; done
echo "$last" | jq -e '(.error != null) or (.result.resultType != "task")' >/dev/null 2>&1 && ok "per-principal task quota enforced (4th concurrent task refused)" || bad "task quota not enforced"
for t in "${ids[@]}"; do [[ -n "$t" ]] && mreq "$URL" tasks/cancel "" "$(jq -nc --arg t "$t" '{taskId:$t}')" >/dev/null; done
d="$(printf '%s\n' "${ids[@]}" | grep -v '^$' | sort -u | wc -l)"; (( d >= 3 )) && ok "task IDs are distinct" || bad "task IDs repeated"

echo "-- principal binding (auth enabled)"
if [[ -n "$AS_BIN" ]]; then
  PA="$(free_port)"; "$AS_BIN" --port "$PA" >"$LOG_DIR/as.log" 2>&1 & PIDS+=("$!"); wait_port "$PA"
  ISS="http://127.0.0.1:$PA"; PM="$(free_port)"; RES="http://127.0.0.1:$PM/mcp"
  if start_srv "$PM" --mode dual --auth-issuer "$ISS" --auth-resource "$RES" --auth-scopes-supported "mcp:use" --auth-insecure-http-for-testing; then
    mint() { local q="${1// /%20}"; curl -s -m 10 "$ISS/__test/mint?$q" | jq -r '.access_token // empty'; }
    ta="$(mint "sub=alice&scope=mcp:use&aud=$RES&client_id=c1")"; tb="$(mint "sub=bob&scope=mcp:use&aud=$RES&client_id=c2")"
    URL_SAVE="$URL"; URL="$RES"; CAPS="$TASKCAP"
    r="$(tcall slow_report '{"steps":3,"step_ms":100}' "$ta")"; AT="$(echo "$r" | jq -r '.result.taskId // empty')"
    [[ -n "$AT" ]] && ok "alice creates a task under auth" || bad "task creation under auth failed (${r:0:160})"
    r="$(tget "$AT" "$tb")"; echo "$r" | jq -e '.error.code==-32602' >/dev/null 2>&1 && ok "bob cannot read alice's task (not found)" || bad "task visible to another principal (${r:0:160})"
    r="$(mreq "$URL" tasks/cancel "" "$(jq -nc --arg t "$AT" '{taskId:$t}')" "$tb")"; echo "$r" | jq -e '.error != null' >/dev/null 2>&1 && ok "bob cannot cancel alice's task" || bad "task cancellable by another principal"
    r="$(wait_status "$AT" completed "$ta" 6)" && ok "alice can read her task" || bad "owner could not read her task"
    r="$(tget "$AT" "")"; [[ "$(cat "$LOG_DIR/m.hdr" | head -n1)" == *401* ]] && ok "tasks/get without a token -> 401" || bad "tasks/get without a token should be 401"
    URL="$URL_SAVE"
  else bad "auth-enabled server failed to start"; fi
else warn "test_authserver not found; principal binding not checked"; fi

echo "-- client and stdio"
CAPS='{}'
out="$(run_client --url "$URL" --mode modern --call slow_report --args '{"steps":3,"step_ms":100}' --tasks)"; echo "$out" | head -n 8
echo "$out" | grep -qE '^TASK created id=' && echo "$out" | grep -q '^TASK status completed' && echo "$out" | grep -q 'report done' && ok "client creates, polls and collects a task" || bad "client task flow failed"
out="$(run_client --url "$URL" --mode modern --call slow_report --args '{"steps":20,"step_ms":300}' --tasks --task-cancel-after-ms 500)"
echo "$out" | grep -q '^TASK cancelled' && ok "client cancels a task" || bad "client cancel failed"
out="$(run_client --url "$URL" --mode modern --call task_confirm --args '{}' --tasks --elicit accept --elicit-content '{"confirm":true}')"
echo "$out" | grep -q 'confirmed' && ok "client answers a task's input request" || bad "client could not complete task_confirm"
out="$(run_client --url "$URL" --mode modern --call slow_report --args '{"steps":2,"step_ms":50}')"; echo "$out" | grep -q 'report done' && ! echo "$out" | grep -q '^TASK' && ok "client without --tasks gets the synchronous result" || bad "client without --tasks must not create tasks"
if [[ -n "$STDIO_BIN" ]]; then
  META='"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientInfo":{"name":"v","version":"0"},"io.modelcontextprotocol/clientCapabilities":{"extensions":{"io.modelcontextprotocol/tasks":{}}}}'
  { printf '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"slow_report","arguments":{"steps":1,"step_ms":10},%s}}\n' "$META"; sleep 1; } | timeout 10 "$STDIO_BIN" 2>/dev/null | head -n1 >"$LOG_DIR/stdio_task.json"
  jq -e '.result.resultType=="task"' "$LOG_DIR/stdio_task.json" >/dev/null 2>&1 && ok "stdio server creates tasks too" || bad "stdio task creation failed"
fi
for pat in tasks_get_polling tasks_cancel tasks_input_required tasks_owner_binding tasks_ttl tasks_store_two_instance tasks_removed_methods; do
  check "ctest has $pat" bash -c "ctest --test-dir '$BUILD' -N | grep -qi $pat"; done
ctest --test-dir "$BUILD" -N 2>/dev/null | grep -qi legacy_tasks && ok "legacy (2025-11-25) tasks tests present" || warn "no legacy_tasks tests: record the decision to skip legacy tasks in DECISIONS.md"

# ------------------------------------------------------------------ slice 2
if (( SLICE >= 2 )); then
  echo "== slice 2: sampling and roots"
  CAPS='{}'; r="$(tcall summarize_with_llm '{"text":"hello world"}')"; echo "$r" | jq -e '.error.code==-32021' >/dev/null 2>&1 && ok "no sampling capability -> -32021" || bad "missing sampling capability should be -32021 (${r:0:160})"
  CAPS='{"sampling":{}}'; r="$(tcall summarize_with_llm '{"text":"hello world"}')"; echo "-- sampling round 1: ${r:0:400}"
  echo "$r" | jq -e '(.result.resultType=="input_required") and ([.result.inputRequests[]|select(.method=="sampling/createMessage")]|length==1) and ([.result.inputRequests[]|.params.messages|length>0]|all) and ([.result.inputRequests[]|.params.maxTokens]|all(.!=null))' >/dev/null 2>&1 \
    && ok "modern: tool returns input_required with a sampling/createMessage request" || bad "sampling must surface as an input request"
  K="$(echo "$r" | jq -r '((.result.inputRequests // {}) | keys[0]) // empty')"; S="$(echo "$r" | jq -r '.result.requestState // empty')"
  if [[ -n "$K" && -s scripts/fixtures/sampling_response.json ]]; then
    A="$(sed "s/__KEY__/$K/g" scripts/fixtures/sampling_response.json)"
    body="$(jq -nc --arg s "$S" --argjson ir "$A" --argjson caps "$CAPS" '{jsonrpc:"2.0",id:2,method:"tools/call",params:{name:"summarize_with_llm",arguments:{text:"hello world"},inputResponses:$ir,requestState:$s,_meta:{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientInfo":{name:"v",version:"0"},"io.modelcontextprotocol/clientCapabilities":$caps}}}')"
    out="$(curl -s -m 20 "${MH[@]}" -H 'Mcp-Method: tools/call' -H 'Mcp-Name: summarize_with_llm' -d "$body" "$URL")"; echo "$out" | grep -q 'Summary: SUMMARY' && ok "retry with the sampling result completes the tool" || bad "sampling retry failed (${out:0:200})"
    T="${S%?}X"; [[ "$T" == "$S" ]] && T="${S%?}Y"; body2="$(echo "$body" | jq -c --arg s "$T" '.params.requestState=$s')"
    out="$(curl -s -m 20 "${MH[@]}" -H 'Mcp-Method: tools/call' -H 'Mcp-Name: summarize_with_llm' -d "$body2" "$URL")"; echo "$out" | grep -q 'Summary: SUMMARY' && bad "tampered requestState accepted for sampling" || ok "tampered requestState rejected for sampling"
    junk="$(echo "$body" | jq -c --arg k "$K" '.params.inputResponses[$k].content={"type":"text","text":"x"} | .params.inputResponses[$k].role="user"')"
    out="$(curl -s -m 20 "${MH[@]}" -H 'Mcp-Method: tools/call' -H 'Mcp-Name: summarize_with_llm' -d "$junk" "$URL")"; echo "$out" | grep -q 'Summary: x' && bad "invalid sampling result (role user) was accepted" || ok "invalid CreateMessageResult is not trusted blindly"
  else bad "missing sampling_response.json or inputRequests key"; fi
  CAPS='{"roots":{}}'; r="$(tcall list_my_roots '{}')"
  echo "$r" | jq -e '(.result.resultType=="input_required") and ([.result.inputRequests[]|select(.method=="roots/list")]|length==1)' >/dev/null 2>&1 && ok "roots/list surfaces as an input request" || bad "roots must surface as an input request"
  K="$(echo "$r" | jq -r '((.result.inputRequests // {}) | keys[0]) // empty')"; S="$(echo "$r" | jq -r '.result.requestState // empty')"
  if [[ -n "$K" && -s scripts/fixtures/roots_response.json ]]; then
    A="$(sed "s/__KEY__/$K/g" scripts/fixtures/roots_response.json)"
    body="$(jq -nc --arg s "$S" --argjson ir "$A" --argjson caps "$CAPS" '{jsonrpc:"2.0",id:2,method:"tools/call",params:{name:"list_my_roots",arguments:{},inputResponses:$ir,requestState:$s,_meta:{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientInfo":{name:"v",version:"0"},"io.modelcontextprotocol/clientCapabilities":$caps}}}')"
    out="$(curl -s -m 20 "${MH[@]}" -H 'Mcp-Method: tools/call' -H 'Mcp-Name: list_my_roots' -d "$body" "$URL")"; echo "$out" | grep -q 'file:///workspace' && ok "roots result reaches the handler" || bad "roots retry failed (${out:0:200})"
  else bad "missing roots_response.json or inputRequests key"; fi
  for mode in modern legacy; do
    out="$(run_client --url "$URL" --mode "$mode" --call summarize_with_llm --args '{"text":"hello world"}' --sampling-reply SUMMARY --sampling-approve auto)"; echo "-- client $mode sampling:"; echo "$out" | head -n 4
    echo "$out" | grep -q '^SAMPLING requested' && echo "$out" | grep -q '^SAMPLING approved' && echo "$out" | grep -q 'Summary: SUMMARY' && ok "client handles sampling ($mode)" || bad "client sampling failed ($mode)"
    out="$(run_client --url "$URL" --mode "$mode" --call summarize_with_llm --args '{"text":"hello world"}' --sampling-reply SUMMARY --sampling-approve deny)"
    echo "$out" | grep -q '^SAMPLING denied' && ! echo "$out" | grep -q 'Summary: SUMMARY' && ok "denied sampling does not reach the model result ($mode)" || bad "deny path failed ($mode)"
    out="$(run_client --url "$URL" --mode "$mode" --call summarize_with_llm --args '{"text":"hello world"}' --sampling-reply SUMMARY --sampling-approve auto --sampling-max-tokens-cap 50)"
    echo "$out" | grep -q 'max_tokens=50' && ok "client clamps maxTokens to its cap ($mode)" || bad "maxTokens cap not applied ($mode)"
    out="$(run_client --url "$URL" --mode "$mode" --call list_my_roots --args '{}' --roots file:///workspace --roots file:///data)"
    echo "$out" | grep -q 'ROOTS provided 2' && echo "$out" | grep -q 'file:///workspace' && ok "client provides roots ($mode)" || bad "client roots failed ($mode)"
  done
  out="$(run_client --url "$URL" --mode modern --call summarize_with_llm --args '{"text":"x"}')"; rc=$?; (( rc != 0 )) && ok "client without a sampling handler fails cleanly (no silent approval)" || bad "client auto-handled sampling with no handler configured"
  for pat in sampling_modern_mrtr sampling_legacy sampling_approval sampling_limits roots_modern roots_legacy; do check "ctest has $pat" bash -c "ctest --test-dir '$BUILD' -N | grep -qi $pat"; done
fi

# ------------------------------------------------------------------ slice 3
if (( SLICE >= 3 )); then
  echo "== slice 3: legacy 2024-11-05 HTTP+SSE transport"
  sse_session() { # sse_session BASE [extra curl args]; leaves $LOG_DIR/sse.out, sets EPURL
    rm -f "$LOG_DIR/sse.out"; curl -sN -m 9 -D "$LOG_DIR/sse.hdr" -o "$LOG_DIR/sse.out" "${@:2}" -H 'Accept: text/event-stream' "$1/sse" >/dev/null 2>&1 &
    SSEPID=$!; PIDS+=("$SSEPID")
    for _ in $(seq 1 40); do grep -q '^event: endpoint' "$LOG_DIR/sse.out" 2>/dev/null && break; sleep 0.15; done
    local ep; ep="$(grep -A1 '^event: endpoint' "$LOG_DIR/sse.out" 2>/dev/null | grep '^data:' | head -n1 | sed 's/^data: *//' | tr -d '\r')"
    EP="$ep"; case "$ep" in http*) EPURL="$ep" ;; /*) EPURL="$1$ep" ;; *) EPURL="" ;; esac
  }
  sse_session "$BASE"; ep="$EP"; echo "-- endpoint event data: $ep"
  grep -qi '^content-type: *text/event-stream' "$LOG_DIR/sse.hdr" && ok "GET /sse is an SSE stream" || bad "GET /sse is not text/event-stream"
  [[ -n "$EPURL" && "$ep" == *sessionId=* ]] && ok "first event 'endpoint' carries a message URI with sessionId" || bad "endpoint event missing or malformed"
  sid="${ep##*sessionId=}"; (( ${#sid} >= 22 )) && ok "sessionId is long enough to be unguessable (${#sid})" || bad "sessionId too short (${#sid})"
  post() { curl -s -o /dev/null -w '%{http_code}' -m 10 -H 'Content-Type: application/json' -d "$1" "${2:-$EPURL}"; }
  c="$(post '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"verify","version":"0"}}}')"; [[ "$c" == 202 ]] && ok "POST initialize -> 202 Accepted" || bad "initialize POST should be 202 (got $c)"
  sleep 0.6
  grep '^data: *{' "$LOG_DIR/sse.out" | sed 's/^data: *//' | jq -e 'select(.id==1) | .result.protocolVersion != null' >/dev/null 2>&1 && ok "initialize result arrives on the SSE stream" || bad "no initialize result on the SSE stream"
  grep -B1 -m1 '"id":1' "$LOG_DIR/sse.out" | grep -q '^event: message' && ok "responses use event: message" || warn "response event name is not 'message'"
  post '{"jsonrpc":"2.0","method":"notifications/initialized"}' >/dev/null
  c="$(post '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}')"; sleep 0.6
  [[ "$c" == 202 ]] && grep '^data: *{' "$LOG_DIR/sse.out" | sed 's/^data: *//' | jq -e 'select(.id==2) | .result.tools|length>0' >/dev/null 2>&1 && ok "tools/list works over the legacy SSE transport" || bad "tools/list over legacy SSE failed"
  c="$(post '{"jsonrpc":"2.0","id":3,"method":"ping"}')"; sleep 0.4; grep '^data: *{' "$LOG_DIR/sse.out" | sed 's/^data: *//' | jq -e 'select(.id==3) | .result != null' >/dev/null 2>&1 && ok "ping works" || bad "ping failed"
  c="$(post '{"jsonrpc":"2.0","id":4,"method":"tools/list"}' "$BASE/messages?sessionId=bogus-bogus-bogus-bogus")"; [[ "$c" == 404 || "$c" == 400 ]] && ok "unknown sessionId -> $c" || bad "unknown sessionId should be 400/404 (got $c)"
  c="$(post '{"jsonrpc":"2.0","id":4,"method":"tools/list"}' "$BASE/messages")"; [[ "$c" == 400 ]] && ok "missing sessionId -> 400" || bad "missing sessionId should be 400 (got $c)"
  c="$(curl -s -o /dev/null -w '%{http_code}' -m 10 -H 'Origin: https://evil.example' -H 'Accept: text/event-stream' "$BASE/sse")"; [[ "$c" == 403 ]] && ok "foreign Origin on /sse -> 403" || bad "foreign Origin should be 403 (got $c)"
  c="$(curl -s -o /dev/null -w '%{http_code}' -m 10 -H 'Host: evil.example' -H 'Accept: text/event-stream' "$BASE/sse")"; [[ "$c" == 403 ]] && ok "foreign Host on /sse -> 403" || bad "foreign Host should be 403 (got $c)"
  sse_session "$BASE"; c="$(post '{"jsonrpc":"2.0","id":9,"method":"tools/list"}' "$EPURL")"; [[ "$c" == 202 || "$c" == 400 ]] && ok "request before initialize is handled without crashing ($c)" || bad "pre-initialize request mishandled ($c)"
  kill -0 "$LAST_PID" 2>/dev/null && ok "server healthy after legacy SSE probes" || bad "server died during legacy SSE probes"
  # legacy-sse-only server and client fallback
  PL="$(free_port)"
  if start_srv "$PL" --legacy-sse-only; then
    out="$(run_client --url "http://127.0.0.1:$PL/mcp" --mode auto --call add --args '{"a":1,"b":2}')"; echo "$out" | head -n 5
    echo "$out" | grep -q '^MODE legacy-sse' && echo "$out" | grep -qE '^CALL add -> .*3' && ok "client falls back to the legacy SSE transport (modern and Streamable HTTP both fail)" || bad "client fallback to legacy SSE failed"
    c="$(curl -s -o /dev/null -w '%{http_code}' -m 10 "${MH[@]}" -H 'Mcp-Method: tools/list' -d "$(mbody tools/list '{}')" "http://127.0.0.1:$PL/mcp")"; [[ "$c" =~ ^4 ]] && ok "legacy-sse-only server rejects Streamable HTTP ($c)" || bad "legacy-sse-only must not serve Streamable HTTP (got $c)"
    out="$(run_client --url "http://127.0.0.1:$PL/sse" --mode legacy-sse --call add --args '{"a":2,"b":3}')"; echo "$out" | grep -qE '^CALL add -> .*5' && ok "explicit --mode legacy-sse works against /sse" || bad "explicit legacy-sse mode failed"
  else bad "legacy-sse-only server failed to start"; fi
  PE="$(free_port)"
  if start_srv "$PE" --legacy-sse-only --legacy-sse-endpoint-origin "http://evil.example"; then
    out="$(CLIENT_TIMEOUT=20 run_client --url "http://127.0.0.1:$PE/sse" --mode legacy-sse --call add --args '{"a":1,"b":2}')"; rc=$?
    (( rc != 0 )) && echo "$out" | grep -qi 'origin' && ok "client rejects an endpoint event pointing at another origin (no token/data leak)" || bad "client followed a cross-origin SSE endpoint (rc=$rc)"
  else bad "endpoint-origin test server failed to start"; fi
  if [[ -n "$AS_BIN" ]]; then
    PA2="$(free_port)"; "$AS_BIN" --port "$PA2" >"$LOG_DIR/as2.log" 2>&1 & PIDS+=("$!"); wait_port "$PA2"; ISS2="http://127.0.0.1:$PA2"; PM2="$(free_port)"; RES2="http://127.0.0.1:$PM2/mcp"
    if start_srv "$PM2" --legacy-sse --auth-issuer "$ISS2" --auth-resource "$RES2" --auth-scopes-supported "mcp:use" --auth-insecure-http-for-testing; then
      B2="http://127.0.0.1:$PM2"; t="$(curl -s "$ISS2/__test/mint?sub=alice&scope=mcp:use&aud=$RES2&client_id=c1" | jq -r '.access_token')"
      c="$(curl -s -o /dev/null -w '%{http_code}' -m 10 -H 'Accept: text/event-stream' "$B2/sse")"; [[ "$c" == 401 ]] && ok "legacy SSE requires a token (GET /sse -> 401)" || bad "GET /sse without token should be 401 (got $c)"
      sse_session "$B2" -H "Authorization: Bearer $t"
      c="$(post '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"v","version":"0"}}}' "$EPURL")"; [[ "$c" == 401 ]] && ok "message POST without a token -> 401 (token required on every request)" || bad "message POST without token should be 401 (got $c)"
      tb="$(curl -s "$ISS2/__test/mint?sub=bob&scope=mcp:use&aud=$RES2&client_id=c2" | jq -r '.access_token')"
      c="$(curl -s -o /dev/null -w '%{http_code}' -m 10 -H "Authorization: Bearer $tb" -H 'Content-Type: application/json' -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}' "$EPURL")"; [[ "$c" == 404 || "$c" == 403 ]] && ok "another principal cannot post to alice's SSE session ($c)" || bad "SSE session hijack possible (got $c)"
      c="$(curl -s -o /dev/null -w '%{http_code}' -m 10 -H "Authorization: Bearer $t" -H 'Content-Type: application/json' -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}' "$EPURL")"; [[ "$c" == 202 ]] && ok "owner can post with a token" || bad "owner post failed (got $c)"
    else bad "legacy-SSE auth server failed to start"; fi
  fi
  for pat in legacy_sse_session legacy_sse_origin legacy_sse_fallback legacy_sse_endpoint_origin legacy_sse_auth legacy_sse_limits; do check "ctest has $pat" bash -c "ctest --test-dir '$BUILD' -N | grep -qi $pat"; done
  check "legacy SSE is behind CPPMCP_ENABLE_LEGACY_SSE_TRANSPORT" bash -c "git grep -q CPPMCP_ENABLE_LEGACY_SSE_TRANSPORT -- CMakeLists.txt cmake"
fi

# ------------------------------------------------------------------ slice 4
if (( SLICE >= 4 )); then
  echo "== slice 4: tests, docs, evidence"
  lst="$(ctest --test-dir "$BUILD" -N 2>/dev/null)"; n="$(echo "$lst" | grep -c 'Test *#')"
  (( n >= 560 )) && ok "ctest discovers $n tests" || bad "only $n tests discovered (need >= 560)"
  check "ctest passes" ctest --test-dir "$BUILD" --output-on-failure
  for f in docs/TASKS.md docs/SAMPLING_ROOTS.md docs/LEGACY_SSE.md docs/SECURITY.md docs/8_EVIDENCE.md docs/DECISIONS.md docs/SPEC_NOTES.md docs/INTEROP.md; do check "$f present" test -s "$f"; done
  check "SECURITY.md covers task ownership" bash -c "grep -qiE 'task' docs/SECURITY.md && grep -qiE 'owner|principal' docs/SECURITY.md"
  check "SECURITY.md covers sampling approval" grep -qiE 'sampling.*(approval|human)|human.in.the.loop' docs/SECURITY.md
  check "SECURITY.md covers SSE endpoint origin" grep -qiE 'endpoint.*origin|origin.*endpoint' docs/SECURITY.md
  check "LEGACY_SSE.md marks the transport deprecated" grep -qi 'deprecated' docs/LEGACY_SSE.md
  check ">= 19 fuzz targets" bash -c "[ \$(git grep -l LLVMFuzzerTestOneInput | wc -l) -ge 19 ]"
  check "no TODO/placeholder in evidence" bash -c "! grep -qiE 'TODO|TBD|placeholder' docs/8_EVIDENCE.md"
  check "CSP/inline-script question resolved in SPEC_NOTES" grep -qiE 'script-src|inline' docs/SPEC_NOTES.md
  check "installed-consumer verification passes" bash -c "[ ! -x scripts/verify_install.sh ] || scripts/verify_install.sh"
fi

if (( INTEROP == 1 )) && command -v npx >/dev/null 2>&1; then
  echo "== interop (informational)"
  out="$(timeout 90 npx -y @modelcontextprotocol/inspector --cli "$BASE/sse" --transport sse --method tools/list 2>/dev/null </dev/null)"
  echo "$out" | grep -q '"add"' && ok "Inspector over the legacy SSE transport" || warn "Inspector SSE check failed (flags may differ)"
  warn "If you have Claude Code's v2 runtime, test tasks against the example server and record it in docs/INTEROP.md"
fi

if (( SAN == 1 )); then
  echo "== sanitizers"
  for cfg in "address,undefined" "thread"; do
    d="build-san-${cfg//,/-}"; flags="-fsanitize=$cfg -fno-omit-frame-pointer -g"
    if cmake -S . -B "$d" -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_CXX_FLAGS="$flags" -DCMAKE_EXE_LINKER_FLAGS="-fsanitize=$cfg" >"$LOG_DIR/$d.cfg" 2>&1 \
       && cmake --build "$d" -j"$JOBS" >"$LOG_DIR/$d.build" 2>&1; then
      ctest --test-dir "$d" --output-on-failure --timeout 300 >"$LOG_DIR/$d.test" 2>&1; rc=$?
      if (( rc == 0 )) && ! grep -qE 'ERROR: (Address|Leak)Sanitizer|WARNING: ThreadSanitizer|runtime error:' "$LOG_DIR/$d.test"; then ok "sanitizer [$cfg]: tests pass, zero findings"
      else bad "sanitizer [$cfg]: failures or findings (see $LOG_DIR/$d.test)"; fi
    else bad "sanitizer [$cfg]: build failed (see $LOG_DIR/$d.build)"; fi
  done
fi

echo
echo "RESULT: $PASS passed, $FAIL failed, $WARN warnings (logs: $LOG_DIR)"
(( FAIL == 0 ))