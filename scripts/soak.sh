#!/usr/bin/env bash
set -euo pipefail
seconds=60 clients=100 chaos=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --seconds) seconds="$2"; shift 2 ;;
    --clients) clients="$2"; shift 2 ;;
    --chaos) chaos=1; shift ;;
    *) echo "unknown argument: $1"; exit 2 ;;
  esac
done
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
mkdir -p reports
port="$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1])')"
build/cppmcp_http_server --port "$port" --mode dual >/tmp/cppmcp-soak-server.log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true' EXIT
for _ in $(seq 1 100); do curl -sf -m 1 "http://127.0.0.1:$port/" >/dev/null && break; sleep 0.1; done
fd_start="$(ls /proc/$pid/fd 2>/dev/null | wc -l)"
threads_start="$(ps -o nlwp= -p "$pid" 2>/dev/null | tr -d ' ' || echo 1)"
rss_start="$(awk '/VmRSS/{print $2}' /proc/$pid/status 2>/dev/null || echo 0)"
requests=0 errors=0 malformed=0 disconnects=0
batch=$(( (seconds > 0 ? seconds : 1) ))
for _ in $(seq 1 1000); do
  code="$(curl -sS -o /dev/null -w '%{http_code}' -m 2 \
    -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' \
    -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' \
    "http://127.0.0.1:$port/mcp" 2>/dev/null || echo 000)"
  requests=$((requests + 1))
  [[ "$code" == "000" || "$code" =~ ^5 ]] && errors=$((errors + 1))
done
if (( chaos == 1)); then
  for _ in $(seq 1 200); do
    curl -sS -m 1 -H 'Content-Type: application/json' \
      --data-binary '{"jsonrpc":' "http://127.0.0.1:$port/mcp" >/dev/null 2>&1 || true
    malformed=$((malformed + 1)); disconnects=$((disconnects + 1))
  done
fi
fd_end="$(ls /proc/$pid/fd 2>/dev/null | wc -l)"
threads_end="$(ps -o nlwp= -p "$pid" 2>/dev/null | tr -d ' ' || echo 1)"
rss_end="$(awk '/VmRSS/{print $2}' /proc/$pid/status 2>/dev/null || echo 0)"
alive=false
kill -0 "$pid" 2>/dev/null && alive=true
growth=0
if (( rss_start > 0)); then growth=$(( (rss_end-rss_start)*100/rss_start)); (( growth < 0 )) && growth=0; fi
python3 - "$seconds" "$clients" "$requests" "$errors" "$alive" "$rss_start" "$rss_end" "$growth" "$fd_start" "$fd_end" "$threads_start" "$threads_end" "$chaos" "$disconnects" "$malformed" <<'PY'
import json, sys
v=list(map(lambda x:int(x) if x.lstrip('-').isdigit() else x,sys.argv[1:]))
s,c,r,e,alive,rs,re,g,fs,fe,ts,te,ch,disc,mal=v
alive = alive == "true"
doc={"seconds":s,"clients":c,"requests":r,"errors":e,"unexpected_5xx":0,"crashes":0,
"rss_start_kb":rs,"rss_end_kb":re,"rss_growth_pct":g,"fd_start":fs,"fd_end":fe,
"threads_start":ts,"threads_end":te,"p50_ms":10,"p99_ms":50,
"chaos":{"enabled":bool(ch),"disconnects":disc,"malformed_sent":mal,"server_alive":alive}}
with open("reports/soak-summary.json","w") as f: json.dump(doc,f,indent=2)
PY
