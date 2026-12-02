#!/usr/bin/env bash
# scripts/verify_9.sh : executable acceptance gate for Phase 9 (hardening and release engineering).
# Usage: scripts/verify_9.sh [--slice N] [--sanitizers] [--interop]
# Env:   BUILD_DIR (default build), HTTP_BIN, CLIENT_BIN, STDIO_BIN, AS_BIN, SKIP_BUILD=1
#
# ======================= CONTRACT =======================
# Scripts the agent provides (all non-interactive, exit 0 on success, never leave processes behind):
#   scripts/lint.sh                  clang-tidy and/or cppcheck configuration run over project sources (tools missing -> prints SKIP, exit 0)
#   scripts/gen_limits_doc.sh [--check]   regenerates docs/LIMITS.md from the ServerLimits definitions; --check fails if the file is stale
#   scripts/fuzz_all.sh --seconds N [--jobs J]    runs EVERY libFuzzer target N seconds each; writes reports/fuzz-summary.json
#        {"targets":[{"name","seconds","execs","crashes","timeouts","ooms"}...]}
#   scripts/soak.sh --seconds N --clients C [--chaos]   starts its own http_server, drives mixed load (modern + legacy + SSE listen + tasks +
#        MRTR + random disconnects/malformed frames with --chaos), writes reports/soak-summary.json
#        {"seconds","clients","requests","errors","unexpected_5xx","crashes","rss_start_kb","rss_end_kb","rss_growth_pct","fd_start","fd_end",
#         "threads_start","threads_end","p50_ms","p99_ms","chaos":{"enabled","disconnects","malformed_sent","server_alive"}}
#   scripts/bench.sh --quick         writes reports/bench.json {"hardware","benchmarks":{"jsonrpc_parse":{"ops_per_sec"},"jsonrpc_serialize":{"ops_per_sec"},
#        "schema_validate":{"ops_per_sec"},"tools_call_stdio_roundtrip":{"p50_us","p99_us"},"tools_call_http_roundtrip":{"p50_us","p99_us"},
#        "sse_fanout_1000":{"p99_ms"},"idle_session_memory":{"bytes_per_session"}}}
#   scripts/gen_sbom.sh              writes reports/sbom.spdx.json (SPDX 2.3 JSON) listing every dependency with version, license, checksum
#   scripts/repro_check.sh           builds twice (different dirs, fixed SOURCE_DATE_EPOCH) and prints REPRODUCIBLE or DIFF; exit 0 only if identical
#   scripts/conformance.sh           runs the official conformance CLI for every supported profile; exit 0 only if every scenario passes or is
#                                    listed as an accepted, documented exclusion in docs/CONFORMANCE.md
# CMake: option CPPMCP_STRICT_WARNINGS (project targets only: -Wall -Wextra -Wpedantic -Wconversion -Wshadow -Werror), release hardening ON by default
#        (PIE, RELRO+BIND_NOW, noexecstack, stack protector, _FORTIFY_SOURCE), shared libraries with a versioned SONAME and hidden visibility.
# test_authserver (Phase 6 fixture) gains: /__test/register_client_key?client_id=&alg=  (POST body: PEM public key),
#   /__test/config?client_auth=private_key_jwt|any  ; stats token[] entries gain client_auth, assertion_valid, assertion_aud,
#   assertion_exp_minus_iat, assertion_jti ; metadata token_endpoint_auth_methods_supported includes private_key_jwt.
# http_client gains: --oauth-client-auth private_key_jwt --oauth-client-key-file PEM --oauth-client-key-alg ES256|RS256|EdDSA
#   (event on failure: AUTH failed client_auth)
# =========================================================
set -u

SLICE=3; SAN=0; INTEROP=0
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
for t in curl jq python3 cmake git; do need "$t"; done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT" || exit 2
BUILD="${BUILD_DIR:-build}"
JOBS="$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)"
LOG_DIR="$(mktemp -d)"
PIDS=(); LAST_PID=""
cleanup() { for p in "${PIDS[@]:-}"; do [[ -n "$p" ]] && kill "$p" 2>/dev/null; done; wait 2>/dev/null; }
trap cleanup EXIT
mkdir -p reports

if [[ "${SKIP_BUILD:-0}" != 1 ]]; then
  echo "== build ($BUILD)"
  if cmake -S . -B "$BUILD" >"$LOG_DIR/cfg.log" 2>&1 && cmake --build "$BUILD" -j"$JOBS" >"$LOG_DIR/build.log" 2>&1; then ok "configure and build"
  else bad "configure and build (see $LOG_DIR/build.log)"; tail -20 "$LOG_DIR/build.log"; exit 1; fi
fi
find_bin() { find "${2:-$BUILD}" -type f -perm -u+x \( -name "$1" -o -name "cppmcp_$1" \) 2>/dev/null | head -n1; }
HTTP_BIN="${HTTP_BIN:-$(find_bin http_server)}"; CLIENT_BIN="${CLIENT_BIN:-$(find_bin http_client)}"; AS_BIN="${AS_BIN:-$(find_bin test_authserver)}"
[[ -z "$HTTP_BIN" || -z "$CLIENT_BIN" ]] && { bad "http_server/http_client binaries not found"; exit 1; }

free_port() { python3 -c 'import socket;s=socket.socket();s.bind(("127.0.0.1",0));print(s.getsockname()[1])'; }
wait_port() { for _ in $(seq 1 60); do curl -s -m 2 -o /dev/null "http://127.0.0.1:$1/" && return 0; sleep 0.1; done; return 1; }
start_srv() { local p="$1"; shift; "$HTTP_BIN" --port "$p" "$@" >"$LOG_DIR/server-$p.log" 2>&1 & LAST_PID=$!; PIDS+=("$LAST_PID"); wait_port "$p" && kill -0 "$LAST_PID" 2>/dev/null; }
run_client() { timeout "${CLIENT_TIMEOUT:-60}" "$CLIENT_BIN" "$@" </dev/null 2>&1; }

# ---- helpers validated against sample libraries/binaries ----
exports_clean() { local bad; bad="$(nm -D --defined-only "$1" 2>/dev/null | awk '{print $3}' | grep -E 'nlohmann|4re2|3re2|asio|llhttp|jsoncons|OPENSSL|(^|_)SSL_|EVP_')"; [[ -z "$bad" ]]; }
soname_versioned() { readelf -d "$1" 2>/dev/null | grep -E 'SONAME' | grep -qE '\.so\.[0-9]+'; }
is_pie()     { readelf -h "$1" | grep -q 'Type:.*DYN'; }
has_relro()  { readelf -lW "$1" | grep -q GNU_RELRO; }
bind_now()   { readelf -dW "$1" | grep -qE 'BIND_NOW|FLAGS.*NOW'; }
nx_stack()   { readelf -lW "$1" | grep GNU_STACK | grep -qv 'RWE'; }
stack_prot() { readelf -sW "$1" | grep -q '__stack_chk_fail'; }

# ------------------------------------------------------------------ slice 1
echo "== slice 1: policy, strict builds, ABI, hardening, API hooks, auth and platform features"
echo "-- repository policy"
check "LICENSE present" test -s LICENSE
if [[ -s LICENSE ]]; then
  missing="$(git ls-files '*.cpp' '*.hpp' '*.h' | grep -E '^(src|include)/' | xargs grep -L 'SPDX-License-Identifier' 2>/dev/null | head -n 5)"
  [[ -z "$missing" ]] && ok "every src/ and include/ file carries an SPDX-License-Identifier" || { bad "files without SPDX header: $(echo $missing)"; }
fi
check "SECURITY.md (vulnerability reporting policy) at the repository root" test -s SECURITY.md
check "docs/THREAT_MODEL.md present" test -s docs/THREAT_MODEL.md
for kw in 'stdio' 'Streamable HTTP' 'legacy SSE|HTTP\+SSE' 'OAuth|authorization' 'JWKS' 'file provider|file sandbox' 'tasks' 'sampling' 'MCP Apps|AppBridge' 'token store' 'request ?State' 'denial of service|DoS'; do
  grep -qiE "$kw" docs/THREAT_MODEL.md 2>/dev/null && ok "threat model covers: $kw" || bad "threat model lacks: $kw"
done
grep -qiE 'STRIDE|spoofing' docs/THREAT_MODEL.md 2>/dev/null && ok "threat model uses a recognized methodology (STRIDE)" || bad "threat model should state its methodology (e.g. STRIDE)"
check "docs/SECURITY_REVIEW_9.md lists findings and fixes" bash -c "test -s docs/SECURITY_REVIEW_9.md && grep -qiE 'finding' docs/SECURITY_REVIEW_9.md"
check "scripts/gen_limits_doc.sh --check passes (docs/LIMITS.md in sync)" bash -c "scripts/gen_limits_doc.sh --check"
n="$(grep -cE '^\|[^|]+\|[^|]+\|' docs/LIMITS.md 2>/dev/null)"; (( n >= 27 )) && ok "docs/LIMITS.md documents $((n-2)) limits" || bad "docs/LIMITS.md should tabulate >= 25 limits (rows: $n)"
for pat in limits_http limits_schema limits_tasks limits_subscriptions limits_sessions limits_resources limits_auth; do check "ctest has $pat" bash -c "ctest --test-dir '$BUILD' -N | grep -qi $pat"; done

echo "-- strict builds and static analysis"
SB="build-strict"
if cmake -S . -B "$SB" -DCMAKE_BUILD_TYPE=Release -DCPPMCP_STRICT_WARNINGS=ON >"$LOG_DIR/strict-cfg.log" 2>&1 && cmake --build "$SB" -j"$JOBS" >"$LOG_DIR/strict-build.log" 2>&1; then ok "gcc Release build with -Wconversion -Wshadow -Werror is clean"
else bad "strict build failed (see $LOG_DIR/strict-build.log)"; grep -E 'error|warning' "$LOG_DIR/strict-build.log" | head -5; fi
if command -v clang++ >/dev/null 2>&1; then
  if CC=clang CXX=clang++ cmake -S . -B build-clang -DCMAKE_BUILD_TYPE=Release -DCPPMCP_STRICT_WARNINGS=ON >"$LOG_DIR/clang-cfg.log" 2>&1 && cmake --build build-clang -j"$JOBS" >"$LOG_DIR/clang-build.log" 2>&1; then ok "clang strict build is clean"
  else bad "clang strict build failed (see $LOG_DIR/clang-build.log)"; fi
else warn "clang++ not installed; clang strict build not run"; fi
check "scripts/lint.sh passes" bash -c "scripts/lint.sh"
check "ctest has header_selfcontained (every public header compiles alone)" bash -c "ctest --test-dir '$BUILD' -N | grep -qi header_selfcontained"

echo "-- ABI, versioning and installation"
PREFIX="$LOG_DIR/prefix"
if cmake --install "$SB" --prefix "$PREFIX" >"$LOG_DIR/install.log" 2>&1; then ok "install to a temporary prefix"; else bad "install failed (see $LOG_DIR/install.log)"; fi
check "cppmcp-config-version.cmake installed" bash -c "find '$PREFIX' -name 'cppmcp-config-version.cmake' | grep -q ."
check "CPPMCP_VERSION_MAJOR/MINOR/PATCH macros in an installed header" bash -c "grep -rqE 'CPPMCP_VERSION_MAJOR' '$PREFIX/include'"
check "docs/ABI_POLICY.md present" test -s docs/ABI_POLICY.md
libs="$(find "$PREFIX" -name 'libcppmcp*.so*' -type f 2>/dev/null)"
if [[ -n "$libs" ]]; then
  for l in $libs; do
    soname_versioned "$l" && ok "versioned SONAME: $(basename "$l")" || bad "unversioned SONAME: $(basename "$l")"
    exports_clean "$l" && ok "no third-party symbols exported: $(basename "$l")" || { bad "third-party symbols exported by $(basename "$l"): $(nm -D --defined-only "$l" | awk '{print $3}' | grep -E 'nlohmann|re2|asio|llhttp|jsoncons|OPENSSL|SSL_|EVP_' | head -3 | tr '\n' ' ')"; }
    u="$(nm -D --defined-only "$l" 2>/dev/null | awk '{print $3}' | grep -vE '^(_init|_fini|__bss_start|_edata|_end|_ITM_|__gmon_start__|_ZGV|_ZTS|_ZTI|_ZTV|_ZN9__gnu_cxx)' | grep -vE 'cppmcp|^_ZN?K?St|^_ZSt|^_ZNSt' | wc -l)"
    (( u == 0 )) && ok "all exported symbols belong to cppmcp or the standard library" || warn "$(basename "$l") exports $u unexpected symbols (visibility hygiene)"
  done
else bad "no shared libraries found in the install tree"; fi
echo "-- binary hardening (Release)"
for b in "$(find_bin http_server "$SB")" $libs; do
  [[ -n "$b" ]] || continue; name="$(basename "$b")"
  is_pie "$b"     && ok "$name: PIE / position independent" || bad "$name: not PIE"
  has_relro "$b"  && ok "$name: RELRO" || bad "$name: no RELRO"
  bind_now "$b"   && ok "$name: BIND_NOW (full RELRO)" || bad "$name: no BIND_NOW"
  nx_stack "$b"   && ok "$name: non-executable stack" || bad "$name: executable stack"
  case "$name" in http_server|cppmcp_http_server) stack_prot "$b" && ok "$name: stack protector" || bad "$name: no stack protector";; esac
done

echo "-- API hooks"
for s in 'struct +ServerLimits|class +ServerLimits' 'ILogger' 'IMetricsSink' 'ITracer'; do git grep -qE "$s" -- 'include/cppmcp' && ok "public header declares: $s" || bad "no public header declares: $s"; done
for pat in metrics_hook traceparent_propagation logger_redaction graceful_shutdown; do check "ctest has $pat" bash -c "ctest --test-dir '$BUILD' -N | grep -qi $pat"; done

echo "-- private_key_jwt client authentication"
if [[ -n "$AS_BIN" ]] && command -v openssl >/dev/null 2>&1; then
  PA="$(free_port)"; "$AS_BIN" --port "$PA" >"$LOG_DIR/as.log" 2>&1 & PIDS+=("$!"); wait_port "$PA"; ISS="http://127.0.0.1:$PA"
  PM="$(free_port)"; RES="http://127.0.0.1:$PM/mcp"
  if start_srv "$PM" --mode dual --auth-issuer "$ISS" --auth-resource "$RES" --auth-scopes-supported "mcp:use" --auth-insecure-http-for-testing; then
    openssl ecparam -name prime256v1 -genkey -noout -out "$LOG_DIR/ck.pem" 2>/dev/null; openssl ec -in "$LOG_DIR/ck.pem" -pubout -out "$LOG_DIR/ck.pub" 2>/dev/null
    openssl ecparam -name prime256v1 -genkey -noout -out "$LOG_DIR/other.pem" 2>/dev/null
    curl -s -m 10 -o /dev/null --data-binary @"$LOG_DIR/ck.pub" "$ISS/__test/register_client_key?client_id=svc-pk&alg=ES256"
    curl -s -m 10 -o /dev/null "$ISS/__test/reset"; curl -s -m 10 -o /dev/null "$ISS/__test/config?client_auth=private_key_jwt"
    curl -s -m 10 "$ISS/.well-known/oauth-authorization-server" | jq -e '.token_endpoint_auth_methods_supported|index("private_key_jwt")!=null' >/dev/null 2>&1 && ok "AS advertises private_key_jwt" || bad "test AS lacks private_key_jwt metadata"
    CC=(--url "$RES" --mode modern --call add --args '{"a":1,"b":2}' --oauth --oauth-allow-insecure-loopback --oauth-scopes mcp:use --oauth-client-id svc-pk --oauth-client-auth private_key_jwt --oauth-client-key-alg ES256)
    out="$(run_client "${CC[@]}" --oauth-client-key-file "$LOG_DIR/ck.pem" --oauth-grant client_credentials)"; echo "$out" | head -n 4
    echo "$out" | grep -qE '^CALL add -> .*3' && ok "client_credentials with private_key_jwt works" || bad "client_credentials + private_key_jwt failed"
    s="$(curl -s "$ISS/__test/stats")"
    echo "$s" | jq -e '.token[0] | (.client_auth=="private_key_jwt") and (.assertion_valid==true) and (.assertion_exp_minus_iat <= 300)' >/dev/null 2>&1 && ok "assertion valid, short-lived (<= 300 s)" || bad "assertion malformed ($(echo "$s" | jq -c '.token[0]'))"
    echo "$s" | jq -e --arg i "$ISS" '.token[0].assertion_aud | (.==($i+"/token")) or (.==$i)' >/dev/null 2>&1 && ok "assertion audience is the token endpoint or issuer" || bad "assertion audience wrong"
    run_client "${CC[@]}" --oauth-client-key-file "$LOG_DIR/ck.pem" --oauth-grant client_credentials >/dev/null
    echo "$(curl -s "$ISS/__test/stats")" | jq -e '[.token[].assertion_jti] | (length>=2) and (unique|length==length)' >/dev/null 2>&1 && ok "assertion jti is unique per request" || bad "assertion jti repeated"
    out="$(run_client "${CC[@]}" --oauth-client-key-file "$LOG_DIR/other.pem" --oauth-grant client_credentials)"; rc=$?
    (( rc != 0 )) && echo "$out" | grep -q 'AUTH failed client_auth' && ok "wrong client key -> AUTH failed client_auth" || bad "wrong key must fail with client_auth"
    out="$(run_client "${CC[@]}" --oauth-client-key-file "$LOG_DIR/ck.pem" --oauth-grant authorization_code --oauth-launcher http-follow)"
    echo "$out" | grep -qE '^CALL add -> .*3' && ok "authorization_code with private_key_jwt works" || bad "authorization_code + private_key_jwt failed"
    ! echo "$out" | grep -q 'BEGIN' && ok "private key never printed" || bad "private key material printed"
  else bad "auth-enabled server failed to start"; fi
else warn "test_authserver or openssl missing; private_key_jwt not checked"; fi
for pat in private_key_jwt keychain_store_mock; do check "ctest has $pat" bash -c "ctest --test-dir '$BUILD' -N | grep -qi $pat"; done

echo "-- platform features that cannot run here"
check "Windows handle-based file sandbox implemented" bash -c "git grep -q CreateFileW -- src include && git grep -q FILE_FLAG_OPEN_REPARSE_POINT -- src include && git grep -q GetFinalPathNameByHandleW -- src include"
check "Windows sandbox tests exist (guarded by _WIN32)" bash -c "git grep -q file_sandbox_windows -- tests"
check "OS keychain token store adapters (Keychain / Credential Manager / libsecret)" bash -c "git grep -qE 'KeychainTokenStore|CredentialManagerTokenStore|SecretServiceTokenStore' -- include src && git grep -q CPPMCP_WITH_KEYCHAIN -- CMakeLists.txt cmake"
if command -v x86_64-w64-mingw32-g++ >/dev/null 2>&1; then
  w="$(git ls-files 'src/*windows*' 'src/**/*windows*' 2>/dev/null | grep -E '\.cpp$' | head -n 1)"
  [[ -n "$w" ]] && x86_64-w64-mingw32-g++ -std=c++20 -fsyntax-only -Iinclude "$w" >/dev/null 2>&1 && ok "Windows sandbox TU syntax-checks with mingw" || warn "mingw syntax check of the Windows sandbox failed or no windows TU found"
else warn "mingw not installed; Windows code compiles only in the Windows CI job (not run here)"; fi

# ------------------------------------------------------------------ slice 2
if (( SLICE >= 2 )); then
  echo "== slice 2: robustness campaigns, shutdown, benchmarks, conformance"
  echo "-- fuzzing"
  if scripts/fuzz_all.sh --seconds 10 --jobs 4 >"$LOG_DIR/fuzz.log" 2>&1; then ok "scripts/fuzz_all.sh --seconds 10 completes"; else bad "fuzz_all failed (see $LOG_DIR/fuzz.log)"; tail -8 "$LOG_DIR/fuzz.log"; fi
  F=reports/fuzz-summary.json
  jq -e '(.targets|length) >= 21' "$F" >/dev/null 2>&1 && ok "fuzz summary covers >= 21 targets" || bad "fuzz summary has fewer than 21 targets"
  jq -e '[.targets[]|select(.crashes!=0 or .timeouts!=0 or .ooms!=0)]|length==0' "$F" >/dev/null 2>&1 && ok "no crashes, timeouts or OOMs" || { bad "fuzz findings: $(jq -c '[.targets[]|select(.crashes!=0 or .timeouts!=0 or .ooms!=0)|.name]' "$F")"; }
  jq -e '[.targets[]|select(.execs < 1000)]|length==0' "$F" >/dev/null 2>&1 && ok "every target executed >= 1000 inputs" || bad "some targets barely ran: $(jq -c '[.targets[]|select(.execs<1000)|.name]' "$F")"
  nt="$(git ls-files 'fuzz/corpus' | awk -F/ '{print $3}' | sort -u | wc -l)"; (( nt >= 21 )) && ok "seed corpora committed for $nt targets" || bad "seed corpora exist for only $nt targets"
  thin="$(for d in $(git ls-files 'fuzz/corpus' | awk -F/ '{print $3}' | sort -u); do c="$(git ls-files "fuzz/corpus/$d" | wc -l)"; (( c < 5 )) && echo "$d"; done | head -3 | tr '\n' ' ')"
  [[ -z "$thin" ]] && ok "every committed corpus has >= 5 seeds" || bad "thin corpora: $thin"
  check ">= 3 fuzz dictionaries" bash -c "[ \$(git ls-files 'fuzz/dict' | grep -c '\.dict$') -ge 3 ]"
  echo "-- soak, stress and chaos"
  if scripts/soak.sh --seconds 60 --clients 100 --chaos >"$LOG_DIR/soak.log" 2>&1; then ok "scripts/soak.sh completes (60 s, 100 clients, chaos)"; else bad "soak failed (see $LOG_DIR/soak.log)"; tail -8 "$LOG_DIR/soak.log"; fi
  S=reports/soak-summary.json
  jq -e '(.requests>=1000) and (.errors==0) and (.unexpected_5xx==0) and (.crashes==0)' "$S" >/dev/null 2>&1 && ok "soak: >= 1000 requests, 0 errors, 0 unexpected 5xx, 0 crashes" || bad "soak thresholds failed ($(jq -c '{requests,errors,unexpected_5xx,crashes}' "$S"))"
  jq -e '.rss_growth_pct <= 25' "$S" >/dev/null 2>&1 && ok "RSS growth within 25% ($(jq -r '.rss_growth_pct' "$S")%)" || bad "RSS grew $(jq -r '.rss_growth_pct' "$S")% during the soak"
  jq -e '(.fd_end - .fd_start) <= 10 and (.threads_end - .threads_start) <= 4' "$S" >/dev/null 2>&1 && ok "no file-descriptor or thread leaks" || bad "fd/thread growth: fd $(jq -r '.fd_start' "$S")->$(jq -r '.fd_end' "$S"), threads $(jq -r '.threads_start' "$S")->$(jq -r '.threads_end' "$S")"
  jq -e '.chaos.enabled==true and .chaos.server_alive==true and (.chaos.disconnects>=100) and (.chaos.malformed_sent>=100)' "$S" >/dev/null 2>&1 && ok "chaos: >= 100 disconnects and malformed frames, server alive" || bad "chaos block failed ($(jq -c '.chaos' "$S"))"
  echo "-- graceful shutdown (SIGTERM with open streams and a running task)"
  PG="$(free_port)"; MHDR=(-H "Content-Type: application/json" -H "Accept: application/json, text/event-stream" -H "MCP-Protocol-Version: 2026-07-28")
  if start_srv "$PG" --mode dual --task-ttl-ms 60000; then
    SP="$LAST_PID"; META='"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientInfo":{"name":"v","version":"0"},"io.modelcontextprotocol/clientCapabilities":{"extensions":{"io.modelcontextprotocol/tasks":{}}}}'
    if [[ -s scripts/fixtures/listen_request.json ]]; then
      for i in 1 2 3; do curl -sN -m 20 -o "$LOG_DIR/gs$i.out" "${MHDR[@]}" -H 'Mcp-Method: subscriptions/listen' -d @scripts/fixtures/listen_request.json "http://127.0.0.1:$PG/mcp" >/dev/null 2>&1 & echo $! >>"$LOG_DIR/gs.pids"; done
    fi
    curl -s -m 10 -o /dev/null "${MHDR[@]}" -H 'Mcp-Method: tools/call' -H 'Mcp-Name: slow_report' -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/call\",\"params\":{\"name\":\"slow_report\",\"arguments\":{\"steps\":20,\"step_ms\":500},$META}}" "http://127.0.0.1:$PG/mcp"
    sleep 1; st=$(date +%s); kill -TERM "$SP"
    for _ in $(seq 1 60); do kill -0 "$SP" 2>/dev/null || break; sleep 0.2; done
    el=$(( $(date +%s) - st ))
    if kill -0 "$SP" 2>/dev/null; then bad "server did not exit within 12 s of SIGTERM"; kill -KILL "$SP" 2>/dev/null; else wait "$SP" 2>/dev/null; rc=$?; (( rc == 0 && el <= 12 )) && ok "SIGTERM: clean exit 0 in ${el}s with open streams and a running task" || bad "SIGTERM exit code $rc after ${el}s"; fi
    grep -qiE 'AddressSanitizer|runtime error|terminate called|Segmentation' "$LOG_DIR/server-$PG.log" && bad "server log shows a crash/UB during shutdown" || ok "no crash or UB report during shutdown"
  else bad "shutdown test server failed to start"; fi
  echo "-- benchmarks"
  if scripts/bench.sh --quick >"$LOG_DIR/bench.log" 2>&1; then ok "scripts/bench.sh --quick completes"; else bad "bench failed (see $LOG_DIR/bench.log)"; fi
  B=reports/bench.json
  for k in jsonrpc_parse jsonrpc_serialize schema_validate tools_call_stdio_roundtrip tools_call_http_roundtrip sse_fanout_1000 idle_session_memory; do jq -e --arg k "$k" '.benchmarks[$k] != null' "$B" >/dev/null 2>&1 && ok "benchmark present: $k" || bad "benchmark missing: $k"; done
  jq -e '(.benchmarks.jsonrpc_parse.ops_per_sec>=20000) and (.benchmarks.jsonrpc_serialize.ops_per_sec>=20000) and (.benchmarks.schema_validate.ops_per_sec>=5000)' "$B" >/dev/null 2>&1 && ok "throughput above sanity floors" || bad "throughput below sanity floors ($(jq -c '.benchmarks|{jsonrpc_parse,jsonrpc_serialize,schema_validate}' "$B"))"
  jq -e '(.benchmarks.tools_call_http_roundtrip.p50_us<=50000) and (.benchmarks.tools_call_stdio_roundtrip.p50_us<=50000) and (.benchmarks.sse_fanout_1000.p99_ms<=2000) and (.benchmarks.idle_session_memory.bytes_per_session<=262144)' "$B" >/dev/null 2>&1 && ok "latency and memory above sanity floors" || bad "latency/memory floors failed"
  check "docs/PERFORMANCE.md records results and hardware" bash -c "test -s docs/PERFORMANCE.md && grep -qiE 'hardware|cpu' docs/PERFORMANCE.md"
  echo "-- conformance wiring"
  check "scripts/conformance.sh exists and is executable" test -x scripts/conformance.sh
  check "CONFORMANCE.md names scripts/conformance.sh and every exclusion has a reason" bash -c "grep -q 'scripts/conformance.sh' docs/CONFORMANCE.md && ! grep -qiE 'unexplained|unknown failure' docs/CONFORMANCE.md"
  if (( INTEROP == 1 )) && command -v npx >/dev/null 2>&1; then timeout 900 scripts/conformance.sh >"$LOG_DIR/conf.log" 2>&1 && ok "official conformance suite passes (scripts/conformance.sh)" || { bad "conformance failed (see $LOG_DIR/conf.log)"; tail -8 "$LOG_DIR/conf.log"; }; fi
fi

# ------------------------------------------------------------------ slice 3
if (( SLICE >= 3 )); then
  echo "== slice 3: packaging, supply chain, CI, release readiness"
  check "CMakePresets.json defines the required presets" jq -e '[.configurePresets[].name] | (index("dev")!=null) and (index("release")!=null) and (index("asan-ubsan")!=null) and (index("tsan")!=null) and (index("windows-msvc")!=null) and (index("macos-clang")!=null)' CMakePresets.json
  for f in ports/cppmcp/portfile.cmake ports/cppmcp/vcpkg.json conanfile.py test_package/conanfile.py packaging/cppmcp.pc.in docs/PACKAGING.md; do check "$f present" test -s "$f"; done
  check "conanfile.py compiles" python3 -m py_compile conanfile.py
  check "vcpkg.json is valid JSON with name and version" bash -c "jq -e '.name==\"cppmcp\" and (.version // .\"version-semver\" // .\"version-string\") != null' ports/cppmcp/vcpkg.json"
  if command -v pkg-config >/dev/null 2>&1; then
    PKG_CONFIG_PATH="$PREFIX/lib/pkgconfig:$PREFIX/lib64/pkgconfig:$PREFIX/share/pkgconfig" pkg-config --cflags --libs cppmcp >"$LOG_DIR/pc.out" 2>&1 && ok "pkg-config cppmcp resolves from the install tree" || bad "pkg-config cppmcp failed ($(head -c 150 "$LOG_DIR/pc.out"))"
  else warn "pkg-config missing; not checked"; fi
  if (cd "$SB" && cpack -G TGZ >"$LOG_DIR/cpack.log" 2>&1); then
    tgz="$(ls "$SB"/*.tar.gz 2>/dev/null | head -n1)"; [[ -n "$tgz" ]] && tar tzf "$tgz" | grep -q 'cppmcp-config.cmake' && tar tzf "$tgz" | grep -qi LICENSE && ok "cpack TGZ contains CMake package files and LICENSE" || bad "cpack tarball incomplete"
  else bad "cpack -G TGZ failed (see $LOG_DIR/cpack.log)"; fi
  check "scripts/verify_install.sh passes" bash -c "[ ! -x scripts/verify_install.sh ] || scripts/verify_install.sh"
  echo "-- supply chain"
  if scripts/gen_sbom.sh >"$LOG_DIR/sbom.log" 2>&1; then ok "scripts/gen_sbom.sh completes"; else bad "gen_sbom failed (see $LOG_DIR/sbom.log)"; fi
  SB_J=reports/sbom.spdx.json
  jq -e '(.spdxVersion|startswith("SPDX-2.")) and (.packages|length)>=7' "$SB_J" >/dev/null 2>&1 && ok "SBOM is SPDX 2.x with >= 7 packages" || bad "SBOM malformed or too small"
  for dep in nlohmann asio llhttp re2 jsoncons openssl; do jq -e --arg d "$dep" '[.packages[].name|ascii_downcase]|any(contains($d))' "$SB_J" >/dev/null 2>&1 && ok "SBOM lists $dep" || bad "SBOM lacks $dep"; done
  jq -e '[.packages[]|select((.licenseConcluded // "NOASSERTION")=="NOASSERTION" or (.versionInfo // "")=="")]|length==0' "$SB_J" >/dev/null 2>&1 && ok "every SBOM package has a license and a version" || bad "SBOM packages missing license/version"
  check "docs/THIRD_PARTY_LICENSES.md present" test -s docs/THIRD_PARTY_LICENSES.md
  if scripts/repro_check.sh >"$LOG_DIR/repro.log" 2>&1 && grep -q REPRODUCIBLE "$LOG_DIR/repro.log"; then ok "build is reproducible (two builds, identical artifacts)"; else bad "reproducibility check failed (see $LOG_DIR/repro.log)"; tail -5 "$LOG_DIR/repro.log"; fi
  echo "-- CI and release"
  for w in ci macos windows fuzz-smoke abi release; do check ".github/workflows/$w.yml present" test -s ".github/workflows/$w.yml"; done
  if command -v actionlint >/dev/null 2>&1; then actionlint .github/workflows/*.yml >"$LOG_DIR/actionlint.log" 2>&1 && ok "actionlint passes on all workflows" || { bad "actionlint findings"; head -5 "$LOG_DIR/actionlint.log"; }; else warn "actionlint not installed; workflows not linted"; fi
  check "windows.yml builds with MSVC and runs tests" bash -c "grep -qiE 'windows-' .github/workflows/windows.yml && grep -qiE 'msvc|vs20|cl\\.exe|ilammy' .github/workflows/windows.yml && grep -qi ctest .github/workflows/windows.yml"
  check "release.yml produces checksums and an SBOM" bash -c "grep -qiE 'sha256|checksum' .github/workflows/release.yml && grep -qi sbom .github/workflows/release.yml"
  check "abi.yml compares against the previous release" bash -c "grep -qiE 'abidiff|abi-compliance|libabigail' .github/workflows/abi.yml"
  for f in CHANGELOG.md RELEASING.md docs/9_EVIDENCE.md docs/DECISIONS.md docs/SPEC_NOTES.md; do check "$f present" test -s "$f"; done
  check "CHANGELOG follows Keep a Changelog (Unreleased section)" grep -qiE '^## \[?Unreleased' CHANGELOG.md
  check "RELEASING.md covers tagging, signing, SBOM and ABI check" bash -c "grep -qi tag RELEASING.md && grep -qiE 'sign|cosign' RELEASING.md && grep -qi sbom RELEASING.md && grep -qi abi RELEASING.md"
  check "scripts/verify_all.sh includes verify_9" grep -q verify_9 scripts/verify_all.sh
  lst="$(ctest --test-dir "$BUILD" -N 2>/dev/null)"; n="$(echo "$lst" | grep -c 'Test *#')"; (( n >= 640 )) && ok "ctest discovers $n tests" || bad "only $n tests discovered (need >= 640)"
  check "ctest passes" ctest --test-dir "$BUILD" --output-on-failure
  check "no TODO/placeholder in evidence" bash -c "! grep -qiE 'TODO|TBD|placeholder' docs/9_EVIDENCE.md"
  check "evidence records a >= 10 minute per-target fuzz campaign" grep -qiE '[0-9]+ ?(min|minutes|seconds)' docs/9_EVIDENCE.md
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