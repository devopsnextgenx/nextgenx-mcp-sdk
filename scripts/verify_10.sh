#!/usr/bin/env bash
# scripts/verify_10.sh : executable acceptance gate for Phase 10 (documentation, templates, skill, release candidate, final acceptance).
# Usage: scripts/verify_10.sh [--slice N] [--sanitizers] [--all]
#   --all  also runs scripts/verify_all.sh (every earlier gate) at the end
# Env:   BUILD_DIR (default build), SKILL_CREATOR_DIR (optional path to the skill-creator skill for its validator), SKIP_BUILD=1
# Gate-owned helper: scripts/check_acceptance.py (do not edit; the owner commits it).
#
# ======================= CONTRACT =======================
# Scripts the agent provides (non-interactive, exit 0 on success, clean up after themselves):
#   scripts/build_docs.sh      Doxygen (warnings are errors; list in reports/doxygen-warnings.txt, must be empty) + `mkdocs build --strict` -> site/
#                              writes reports/doc-coverage.json {"documented":N,"total":N,"coverage":100.0}
#   scripts/doctest.py [--list] extracts fenced blocks from docs/**/*.md, README.md, tutorials/**/README.md, skill/**/*.md.
#        info-string attributes:  ```cpp {compile} (full TU) | {snippet} (wrapped in the standard prelude) | {run} (compile + run, `// expect:` lines)
#                                 ```cmake {configure} | ```json {validate} | ```bash {run} (executed with a timeout in a scratch dir)
#        compiles against the INSTALLED package; writes reports/doctest-summary.json
#        {"blocks","compiled","ran","configured","validated","failed","skipped","by_page":{"<path>":{"compiled":N,"ran":N}}}
#   scripts/gen_cli_ref.sh [--check]       docs/reference/cli-flags.md from the example binaries' --help
#   scripts/gen_cmake_options.sh [--check] docs/reference/cmake-options.md from the CMake cache/options
#   tutorials/run_all.sh                   builds and runs every tutorial against the installed package; prints `TUTORIAL <name> OK|FAILED`
#   scripts/new_mcp_project.py             stdlib-only generator; installed as <prefix>/bin/cppmcp-new with templates in <prefix>/share/cppmcp/templates/
#        flags: --list | --template NAME --name PROJECT --dir DIR [--package-manager cmake|vcpkg|conan] [--sdk-prefix PATH]
#        templates: server-stdio server-http server-http-oauth server-apps client server-full
#        generated server binaries: target and executable named PROJECT; HTTP servers take --port N --bind ADDR; stdio servers keep stdout clean;
#        server-http-oauth also takes --dev-token T (static dev verifier; 401 with resource_metadata challenge when missing);
#        the generated client takes --url URL and prints one `TOOL <name>` line per tool; each project has a unit test using the in-memory transport
#   scripts/verify_skill.sh                validates skill/cppmcp-sdk and runs skill/tests/walkthrough.sh (the skill's own commands in a temp dir)
#   scripts/gen_acceptance_matrix.py [--check]   docs/ACCEPTANCE_MATRIX.md from docs/acceptance/requirements.json
#   scripts/release_candidate.sh [--dry-run]     runs gates, builds docs and packages into dist/ (never pushes or creates tags; prints the tag commands)
# Required docs layout: see REQUIRED_DOCS below. Skill: skill/cppmcp-sdk/{SKILL.md,references/*.md}, skill/evals/evals.json (>= 8 evals).
# =========================================================
set -u

SLICE=4; SAN=0; ALL=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --slice) SLICE="$2"; shift 2 ;;
    --sanitizers) SAN=1; shift ;;
    --all) ALL=1; shift ;;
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
PIDS=()
cleanup() { for p in "${PIDS[@]:-}"; do [[ -n "$p" ]] && kill "$p" 2>/dev/null; done; wait 2>/dev/null; }
trap cleanup EXIT
mkdir -p reports

if [[ "${SKIP_BUILD:-0}" != 1 ]]; then
  echo "== build ($BUILD)"
  if cmake -S . -B "$BUILD" >"$LOG_DIR/cfg.log" 2>&1 && cmake --build "$BUILD" -j"$JOBS" >"$LOG_DIR/build.log" 2>&1; then ok "configure and build"
  else bad "configure and build (see $LOG_DIR/build.log)"; tail -20 "$LOG_DIR/build.log"; exit 1; fi
fi
PREFIX="$LOG_DIR/prefix"
cmake --install "$BUILD" --prefix "$PREFIX" >"$LOG_DIR/install.log" 2>&1 || { bad "install failed (see $LOG_DIR/install.log)"; exit 1; }
free_port() { python3 -c 'import socket;s=socket.socket();s.bind(("127.0.0.1",0));print(s.getsockname()[1])'; }
wait_port() { for _ in $(seq 1 80); do curl -s -m 2 -o /dev/null "http://127.0.0.1:$1/" && return 0; sleep 0.1; done; return 1; }

REQUIRED_DOCS=(
  docs/index.md docs/getting-started/install.md docs/getting-started/first-server.md docs/getting-started/first-client.md
  docs/concepts/protocol-versions.md docs/concepts/transports.md docs/concepts/capabilities.md docs/concepts/errors.md docs/concepts-from-other-sdks.md
  docs/guides/server/tools.md docs/guides/server/prompts.md docs/guides/server/resources.md docs/guides/server/subscriptions.md
  docs/guides/server/elicitation.md docs/guides/server/tasks.md docs/guides/server/sampling-roots.md docs/guides/server/apps.md docs/guides/server/progress-logging.md
  docs/guides/client/connect.md docs/guides/client/calling-tools.md docs/guides/client/mrtr.md docs/guides/client/tasks.md docs/guides/client/sampling.md
  docs/guides/client/subscriptions.md docs/guides/client/caching.md
  docs/guides/transports/stdio.md docs/guides/transports/streamable-http.md docs/guides/transports/legacy-sse.md docs/guides/transports/tls.md
  docs/guides/auth/resource-server.md docs/guides/auth/scopes.md docs/guides/auth/client-oauth.md docs/guides/auth/private-key-jwt.md docs/guides/auth/token-stores.md
  docs/guides/operations/deployment.md docs/guides/operations/reverse-proxy.md docs/guides/operations/containers.md docs/guides/operations/scaling.md
  docs/guides/operations/limits.md docs/guides/operations/observability.md docs/guides/operations/shutdown.md
  docs/guides/testing.md docs/guides/security-checklist.md docs/guides/performance.md docs/guides/packaging.md
  docs/compat/spec-matrix.md docs/compat/client-matrix.md docs/troubleshooting.md docs/faq.md
  docs/reference/cli-flags.md docs/reference/cmake-options.md docs/reference/error-codes.md docs/reference/limits.md
)

# ------------------------------------------------------------------ slice 1
echo "== slice 1: documentation site, API reference, doc tests"
for t in doxygen mkdocs; do command -v "$t" >/dev/null 2>&1 && ok "$t installed" || bad "$t not installed (add it to docker/Dockerfile and docs/guides/packaging.md)"; done
missing=(); for f in "${REQUIRED_DOCS[@]}"; do [[ -s "$f" ]] || missing+=("$f"); done
(( ${#missing[@]} == 0 )) && ok "all ${#REQUIRED_DOCS[@]} required documentation pages exist" || bad "${#missing[@]} required pages missing/empty (first: ${missing[*]:0:4})"
nomissnav=(); for f in "${REQUIRED_DOCS[@]}"; do rel="${f#docs/}"; grep -qF "$rel" mkdocs.yml 2>/dev/null || nomissnav+=("$rel"); done
(( ${#nomissnav[@]} == 0 )) && ok "mkdocs.yml navigation lists every required page" || bad "${#nomissnav[@]} pages absent from mkdocs.yml nav (first: ${nomissnav[*]:0:3})"
short=(); for f in "${REQUIRED_DOCS[@]}"; do [[ -s "$f" ]] && (( $(wc -w <"$f") < 150 )) && short+=("$f"); done
(( ${#short[@]} == 0 )) && ok "every required page has >= 150 words" || bad "${#short[@]} pages are stubs (< 150 words; first: ${short[*]:0:3})"
if scripts/build_docs.sh >"$LOG_DIR/docs.log" 2>&1; then ok "scripts/build_docs.sh succeeds (Doxygen + mkdocs --strict)"; else bad "build_docs failed (see $LOG_DIR/docs.log)"; tail -8 "$LOG_DIR/docs.log"; fi
check "site/index.html produced" test -s site/index.html
check "API reference present in the site" bash -c "ls site/api* site/reference 2>/dev/null | grep -q ."
check "Doxygen reports zero warnings" bash -c "[ -f reports/doxygen-warnings.txt ] && [ ! -s reports/doxygen-warnings.txt ]"
check "API documentation coverage is 100%" jq -e '.coverage==100 and .total>=300' reports/doc-coverage.json
if scripts/doctest.py >"$LOG_DIR/doctest.log" 2>&1; then ok "scripts/doctest.py: all documentation code verified"; else bad "doctest failed (see $LOG_DIR/doctest.log)"; tail -10 "$LOG_DIR/doctest.log"; fi
D=reports/doctest-summary.json
jq -e '.failed==0' "$D" >/dev/null 2>&1 && ok "doc tests: 0 failed" || bad "doc tests failed: $(jq -r '.failed' "$D" 2>/dev/null)"
jq -e '.compiled>=60 and .ran>=12 and .configured>=5 and .validated>=5' "$D" >/dev/null 2>&1 && ok "doc tests cover >= 60 compiled, 12 run, 5 configured, 5 validated blocks ($(jq -c '{compiled,ran,configured,validated}' "$D"))" || bad "doc test coverage too low ($(jq -c '{compiled,ran,configured,validated}' "$D" 2>/dev/null))"
jq -e '(.skipped*10) <= .blocks' "$D" >/dev/null 2>&1 && ok "<= 10% of code blocks skipped" || bad "too many skipped blocks"
for s in 'Features' 'Quick start' 'Documentation' 'Compatibility' 'License'; do grep -qiE "^#+ .*$s" README.md && ok "README has a '$s' section" || bad "README lacks a '$s' section"; done
for f in CONTRIBUTING.md CODE_OF_CONDUCT.md LICENSE SECURITY.md CHANGELOG.md; do check "$f present" test -s "$f"; done
check ".github/workflows/docs.yml builds and publishes the site" bash -c "grep -qiE 'mkdocs|build_docs' .github/workflows/docs.yml && grep -qiE 'pages' .github/workflows/docs.yml"
check "issue and PR templates present" bash -c "ls .github/ISSUE_TEMPLATE/*.md .github/ISSUE_TEMPLATE/*.yml 2>/dev/null | grep -q . && [ -s .github/PULL_REQUEST_TEMPLATE.md ]"

# ------------------------------------------------------------------ slice 2
if (( SLICE >= 2 )); then
  echo "== slice 2: guides, cookbook, tutorials, generated references"
  nc="$(ls docs/cookbook/*.md 2>/dev/null | grep -vc index)"; (( nc >= 15 )) && ok "cookbook has $nc recipes" || bad "cookbook has only $nc recipes (need >= 15)"
  nocomp=(); for f in docs/cookbook/*.md; do [[ "$f" == *index.md ]] && continue; jq -e --arg f "$f" '(.by_page[$f].compiled // 0) + (.by_page[$f].ran // 0) >= 1' "$D" >/dev/null 2>&1 || nocomp+=("$f"); done
  (( ${#nocomp[@]} == 0 )) && ok "every cookbook recipe has compile-tested code" || bad "${#nocomp[@]} recipes without compiled code (first: ${nocomp[*]:0:3})"
  for f in docs/getting-started/first-server.md docs/getting-started/first-client.md docs/guides/server/tools.md docs/guides/server/prompts.md docs/guides/server/resources.md docs/guides/server/tasks.md docs/guides/server/apps.md docs/guides/client/connect.md docs/guides/client/mrtr.md docs/guides/auth/resource-server.md docs/guides/auth/scopes.md docs/guides/auth/client-oauth.md docs/guides/testing.md; do
    jq -e --arg f "$f" '(.by_page[$f].compiled // 0) + (.by_page[$f].ran // 0) >= 1' "$D" >/dev/null 2>&1 && ok "compile-tested code in $f" || bad "no compile-tested code in $f"; done
  nt="$(ls -d tutorials/t0[1-7]* 2>/dev/null | wc -l)"; (( nt >= 7 )) && ok "$nt tutorial projects" || bad "need tutorials t01..t07 (found $nt)"
  for d in tutorials/t0[1-7]*; do [[ -s "$d/README.md" && -s "$d/expected-output.txt" && -s "$d/CMakeLists.txt" ]] && ok "$d has README, expected-output and CMakeLists" || bad "$d incomplete"; done
  if tutorials/run_all.sh >"$LOG_DIR/tut.log" 2>&1; then ok "tutorials/run_all.sh succeeds"; else bad "tutorials failed (see $LOG_DIR/tut.log)"; tail -8 "$LOG_DIR/tut.log"; fi
  n_ok="$(grep -c '^TUTORIAL .* OK' "$LOG_DIR/tut.log")"; n_bad="$(grep -c '^TUTORIAL .* FAILED' "$LOG_DIR/tut.log")"
  (( n_ok >= 7 && n_bad == 0 )) && ok "all $n_ok tutorials built, ran and matched expected output" || bad "tutorials: $n_ok OK, $n_bad FAILED"
  check "scripts/gen_cli_ref.sh --check (CLI reference in sync)" bash -c "scripts/gen_cli_ref.sh --check"
  check "scripts/gen_cmake_options.sh --check (CMake options reference in sync)" bash -c "scripts/gen_cmake_options.sh --check"
  hdr="$(git ls-files 'include/cppmcp/core/json_rpc.hpp' | head -n1)"
  if [[ -n "$hdr" ]]; then miss=""; for code in $(grep -oE '= -3[0-9]{4}' "$hdr" | tr -d '= '); do grep -q -- "$code" docs/reference/error-codes.md || miss="$miss $code"; done
    [[ -z "$miss" ]] && ok "error-codes reference lists every ErrorCode value" || bad "error-codes reference lacks:$miss"; else warn "json_rpc.hpp not found; error-code coverage skipped"; fi
  for v in 2024-11-05 2025-03-26 2025-06-18 2025-11-25 2026-07-28; do grep -q "$v" docs/compat/spec-matrix.md && ok "spec matrix covers $v" || bad "spec matrix lacks $v"; done
  for c in 'Claude Code' 'Claude Desktop' 'Inspector' 'TypeScript' 'Python'; do grep -qi "$c" docs/compat/client-matrix.md && ok "client matrix covers $c" || bad "client matrix lacks $c"; done
  check "client matrix distinguishes verified from untested entries" grep -qiE 'verified|tested|not tested|untested' docs/compat/client-matrix.md
  check "docs/reference/limits.md lists >= 25 limits" bash -c "[ \$(grep -cE '^\\|[^|]+\\|[^|]+\\|' docs/reference/limits.md) -ge 27 ]"
fi

# ------------------------------------------------------------------ slice 3
if (( SLICE >= 3 )); then
  echo "== slice 3: project templates and generator"
  GEN="$PREFIX/bin/cppmcp-new"
  [[ -x "$GEN" ]] && ok "cppmcp-new installed in the prefix" || bad "$PREFIX/bin/cppmcp-new missing or not executable"
  TPLS=(server-stdio server-http server-http-oauth server-apps client server-full)
  lst="$("$GEN" --list 2>&1)"; allt=1; for t in "${TPLS[@]}"; do echo "$lst" | grep -qw "$t" || allt=0; done
  (( allt )) && ok "installed generator lists all six templates (works without the repository)" || bad "generator --list incomplete: $lst"
  check "skill installed under share/cppmcp/skill" test -s "$PREFIX/share/cppmcp/skill/cppmcp-sdk/SKILL.md"
  W="$LOG_DIR/gen"; mkdir -p "$W"
  "$GEN" --template server-stdio --name x --dir "$W/nonempty" >/dev/null 2>&1; mkdir -p "$W/occupied"; echo hi >"$W/occupied/file"
  "$GEN" --template server-stdio --name demo --dir "$W/occupied" >/dev/null 2>&1; (( $? != 0 )) && ok "generator refuses a non-empty directory" || bad "generator overwrote a non-empty directory"
  for badname in '../evil' 'My Server' '' 'a;b' '-x'; do "$GEN" --template server-stdio --name "$badname" --dir "$W/bad" >/dev/null 2>&1; (( $? != 0 )) && ok "generator rejects name '$badname'" || bad "generator accepted name '$badname'"; rm -rf "$W/bad"; done
  "$GEN" --template server-stdio --name same --dir "$W/g1" >/dev/null 2>&1; "$GEN" --template server-stdio --name same --dir "$W/g2" >/dev/null 2>&1
  diff -r "$W/g1" "$W/g2" >/dev/null 2>&1 && ok "generation is deterministic" || bad "two generations differ"
  for pm in vcpkg conan; do "$GEN" --template server-http --name pm_$pm --dir "$W/pm_$pm" --package-manager "$pm" >/dev/null 2>&1; done
  jq -e '.dependencies|map(if type=="object" then .name else . end)|index("cppmcp")!=null' "$W/pm_vcpkg/vcpkg.json" >/dev/null 2>&1 && ok "vcpkg variant declares the cppmcp dependency" || bad "vcpkg variant wrong"
  ls "$W/pm_conan"/conanfile.* >/dev/null 2>&1 && ok "conan variant has a conanfile" || bad "conan variant lacks a conanfile"
  MCPMETA='"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientInfo":{"name":"smoke","version":"0"},"io.modelcontextprotocol/clientCapabilities":{}}'
  hmods=(-H "Content-Type: application/json" -H "Accept: application/json, text/event-stream" -H "MCP-Protocol-Version: 2026-07-28")
  rpc_http() { # rpc_http PORT METHOD [extra curl args]
    curl -sS -m 15 "${hmods[@]}" -H "Mcp-Method: $2" "${@:3}" -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"$2\",\"params\":{$MCPMETA}}" "http://127.0.0.1:$1/mcp"; }
  for t in "${TPLS[@]}"; do
    n="demo_${t//-/_}"; P="$W/$n"
    echo "-- template $t"
    "$GEN" --template "$t" --name "$n" --dir "$P" >"$LOG_DIR/gen-$t.log" 2>&1 && ok "$t: generated" || { bad "$t: generation failed ($(tail -2 "$LOG_DIR/gen-$t.log" | tr '\n' ' '))"; continue; }
    for f in .gitignore CMakePresets.json README.md CMakeLists.txt .github/workflows/ci.yml; do [[ -s "$P/$f" ]] || bad "$t: generated project lacks $f"; done
    case "$t" in server-http*|server-apps|server-full) [[ -s "$P/Dockerfile" ]] && grep -qE '^USER +[^ ]+' "$P/Dockerfile" && ! grep -qE '^USER +(root|0)\b' "$P/Dockerfile" && ok "$t: Dockerfile runs as a non-root user" || bad "$t: Dockerfile missing or runs as root";; esac
    if grep -rIl -e "$ROOT" -e '@[A-Z_]*@' -e '{{' -e 'TODO' -e 'FIXME' "$P" 2>/dev/null | grep -q .; then bad "$t: leaked absolute SDK paths, unsubstituted placeholders or TODO/FIXME ($(grep -rIl -e "$ROOT" -e '@[A-Z_]*@' -e '{{' -e 'TODO' -e 'FIXME' "$P" | head -2 | tr '\n' ' '))"; else ok "$t: no leaked paths, placeholders or TODOs"; fi
    if cmake -S "$P" -B "$P/build" -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$PREFIX" >"$LOG_DIR/cfg-$t.log" 2>&1 && cmake --build "$P/build" -j"$JOBS" >"$LOG_DIR/bld-$t.log" 2>&1; then ok "$t: configures and builds against the installed package"
    else bad "$t: configure/build failed (see $LOG_DIR/bld-$t.log)"; tail -6 "$LOG_DIR/bld-$t.log"; continue; fi
    ctest --test-dir "$P/build" --output-on-failure >"$LOG_DIR/ct-$t.log" 2>&1 && ok "$t: project tests pass" || bad "$t: project tests failed (see $LOG_DIR/ct-$t.log)"
    BIN="$(find "$P/build" -maxdepth 2 -type f -perm -u+x -name "$n" | head -n1)"; [[ -n "$BIN" ]] || { bad "$t: executable '$n' not found"; continue; }
    case "$t" in
      server-stdio)
        out="$(printf '%s\n' "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/list\",\"params\":{$MCPMETA}}" | timeout 10 "$BIN" 2>/dev/null | head -n1)"
        echo "$out" | jq -e '.result.tools|length>=1' >/dev/null 2>&1 && ok "$t: stdio tools/list smoke" || bad "$t: stdio smoke failed (${out:0:120})"
        nonjson="$(printf '%s\n' "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/list\",\"params\":{$MCPMETA}}" | timeout 10 "$BIN" 2>/dev/null | while read -r l; do echo "$l" | jq -e . >/dev/null 2>&1 || echo bad; done)"
        [[ -z "$nonjson" ]] && ok "$t: stdout carries only JSON-RPC" || bad "$t: stdout polluted" ;;
      server-http|server-http-oauth|server-apps|server-full)
        PT="$(free_port)"; EXTRA=(); [[ "$t" == server-http-oauth ]] && EXTRA=(--dev-token devtok)
        "$BIN" --port "$PT" --bind 127.0.0.1 "${EXTRA[@]}" >"$LOG_DIR/run-$t.log" 2>&1 & SP=$!; PIDS+=("$SP")
        if wait_port "$PT"; then
          if [[ "$t" == server-http-oauth ]]; then
            curl -s -m 10 -D "$LOG_DIR/h.hdr" -o /dev/null "${hmods[@]}" -H 'Mcp-Method: tools/list' -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/list\",\"params\":{$MCPMETA}}" "http://127.0.0.1:$PT/mcp"
            head -n1 "$LOG_DIR/h.hdr" | grep -q 401 && grep -qi 'resource_metadata' "$LOG_DIR/h.hdr" && ok "$t: 401 challenge with resource_metadata" || bad "$t: expected a 401 challenge"
            r="$(rpc_http "$PT" tools/list -H 'Authorization: Bearer devtok')"; echo "$r" | jq -e '.result.tools|length>=1' >/dev/null 2>&1 && ok "$t: authorized tools/list" || bad "$t: authorized call failed (${r:0:120})"
            curl -s -m 10 "http://127.0.0.1:$PT/.well-known/oauth-protected-resource/mcp" | jq -e '.authorization_servers|length>=1' >/dev/null 2>&1 && ok "$t: serves protected resource metadata" || bad "$t: no protected resource metadata"
          else
            r="$(rpc_http "$PT" tools/list)"; echo "$r" | jq -e '.result.tools|length>=1' >/dev/null 2>&1 && ok "$t: HTTP tools/list smoke" || bad "$t: HTTP smoke failed (${r:0:120})"
          fi
          if [[ "$t" == server-apps ]]; then
            r="$(curl -sS -m 15 "${hmods[@]}" -H 'Mcp-Method: resources/list' -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"resources/list\",\"params\":{$MCPMETA}}" "http://127.0.0.1:$PT/mcp")"
            echo "$r" | jq -e '[.result.resources[]|select(.mimeType=="text/html;profile=mcp-app")]|length>=1' >/dev/null 2>&1 && ok "$t: serves a ui:// resource" || bad "$t: no Apps resource"
          fi
          if [[ "$t" == server-full ]]; then
            for m in prompts/list resources/list; do r="$(rpc_http "$PT" "$m")"; echo "$r" | jq -e '.result|(.prompts // .resources)|length>=1' >/dev/null 2>&1 && ok "$t: $m non-empty" || bad "$t: $m empty"; done
          fi
          kill -TERM "$SP" 2>/dev/null; for _ in $(seq 1 40); do kill -0 "$SP" 2>/dev/null || break; sleep 0.2; done
          kill -0 "$SP" 2>/dev/null && { bad "$t: did not exit on SIGTERM"; kill -KILL "$SP" 2>/dev/null; } || ok "$t: exits on SIGTERM"
        else bad "$t: server did not start (see $LOG_DIR/run-$t.log)"; kill "$SP" 2>/dev/null; fi ;;
      client)
        PS="$(free_port)"; SRV="$(find "$W/demo_server_http/build" -maxdepth 2 -type f -perm -u+x -name demo_server_http 2>/dev/null | head -n1)"
        if [[ -n "$SRV" ]]; then "$SRV" --port "$PS" --bind 127.0.0.1 >"$LOG_DIR/run-cs.log" 2>&1 & SP=$!; PIDS+=("$SP")
          if wait_port "$PS"; then out="$(timeout 30 "$BIN" --url "http://127.0.0.1:$PS/mcp" </dev/null 2>&1)"; echo "$out" | grep -q '^TOOL ' && ok "$t: lists the server's tools" || bad "$t: client printed no TOOL lines (${out:0:120})"; fi
          kill "$SP" 2>/dev/null
        else bad "$t: no generated server_http to test against (template ordering)"; fi ;;
    esac
  done
fi

# ------------------------------------------------------------------ slice 4
if (( SLICE >= 4 )); then
  echo "== slice 4: skill, acceptance matrix, release candidate"
  SK=skill/cppmcp-sdk
  python3 - "$SK" >"$LOG_DIR/skill_check.out" 2>&1 <<'PY'
import os, re, sys
d = sys.argv[1]; p = os.path.join(d, "SKILL.md"); errs = []
t = open(p, encoding="utf-8").read()
m = re.match(r"^---\n(.*?)\n---\n", t, re.S)
if not m: print("FAIL no frontmatter"); sys.exit(1)
fm = {}
try:
    import yaml; fm = yaml.safe_load(m.group(1))
except Exception:
    for line in m.group(1).splitlines():
        k = re.match(r"^([A-Za-z][\w-]*):\s*(.*)$", line)
        if k: fm[k.group(1)] = k.group(2).strip().strip('"')
allowed = {"name", "description", "license", "allowed-tools", "metadata", "compatibility"}
if set(fm) - allowed: errs.append(f"unexpected keys {sorted(set(fm)-allowed)}")
name = str(fm.get("name", "")); desc = str(fm.get("description", ""))
if not re.match(r"^[a-z0-9]+(-[a-z0-9]+)*$", name) or len(name) > 64: errs.append("bad name")
if name != os.path.basename(os.path.abspath(d)): errs.append("name must equal the directory name")
if not (100 <= len(desc) <= 1024): errs.append(f"description length {len(desc)} not in 100..1024")
if "<" in desc or ">" in desc: errs.append("angle brackets in description")
body = t[m.end():]
if len(t.splitlines()) > 500: errs.append("SKILL.md exceeds 500 lines")
refdir = os.path.join(d, "references")
refs = sorted(os.listdir(refdir)) if os.path.isdir(refdir) else []
if len(refs) < 5: errs.append(f"need >= 5 reference files (found {len(refs)})")
for r in refs:
    if f"references/{r}" not in t: errs.append(f"references/{r} is not linked from SKILL.md")
for need in ("cppmcp-new", "find_package", "claude mcp add", "Mcp-Method", "stdout"):
    if need not in t: errs.append(f"SKILL.md should mention '{need}'")
print("\n".join("FAIL " + e for e in errs) or "OK"); sys.exit(1 if errs else 0)
PY
  [[ $? -eq 0 ]] && ok "skill structure: frontmatter, size, linked references, key topics" || { bad "skill structure checks failed"; cat "$LOG_DIR/skill_check.out"; }
  SCD="${SKILL_CREATOR_DIR:-/mnt/skills/examples/skill-creator}"
  if [[ -f "$SCD/scripts/quick_validate.py" ]]; then python3 "$SCD/scripts/quick_validate.py" "$SK" >"$LOG_DIR/qv.out" 2>&1 && ok "skill-creator quick_validate passes" || { bad "quick_validate failed"; cat "$LOG_DIR/qv.out"; }; else warn "skill-creator validator not found; inline checks only"; fi
  check "skill evals: >= 8 evals with prompts and expectations" jq -e '(.evals|length>=8) and ([.evals[]|select((.prompt|length>20) and ((.expectations // .expected_output)|length>0))]|length==(.evals|length))' skill/evals/evals.json
  if scripts/verify_skill.sh >"$LOG_DIR/vskill.log" 2>&1; then ok "scripts/verify_skill.sh (skill walkthrough builds and smoke-tests a project from the skill's own commands)"; else bad "verify_skill failed (see $LOG_DIR/vskill.log)"; tail -8 "$LOG_DIR/vskill.log"; fi
  check "skill code blocks are covered by doctest" bash -c "jq -e '[.by_page | keys[] | select(startswith(\"skill/\"))] | length >= 3' reports/doctest-summary.json"
  echo "-- acceptance matrix"
  ctest --test-dir "$BUILD" -N >"$LOG_DIR/ctest-list.txt" 2>&1
  if [[ -f scripts/check_acceptance.py ]]; then python3 scripts/check_acceptance.py --ctest-list "$LOG_DIR/ctest-list.txt" >"$LOG_DIR/acc.log" 2>&1 && ok "acceptance matrix valid ($(head -n1 "$LOG_DIR/acc.log"))" || { bad "acceptance matrix invalid"; grep -E '^(FAIL|WARN)' "$LOG_DIR/acc.log" | head -12; }
  else bad "scripts/check_acceptance.py missing (gate-owned helper: ask the owner to add it)"; fi
  check "ACCEPTANCE_MATRIX.md in sync with requirements.json" bash -c "scripts/gen_acceptance_matrix.py --check"
  check "owner-manual verifications listed with how_to_verify" jq -e '[.requirements[]|select(.status=="owner-manual")]|length>=3' docs/acceptance/requirements.json
  check "spec requirements extracted for every target spec area" bash -c "for a in transports authorization tools prompts resources tasks apps lifecycle; do jq -e --arg a \"\$a\" '[.requirements[]|select((.source // \"\")|test(\$a))]|length>=3' docs/acceptance/requirements.json >/dev/null || exit 1; done"
  check "docs/FINAL_REPORT.md and docs/10_EVIDENCE.md present" bash -c "test -s docs/FINAL_REPORT.md && test -s docs/10_EVIDENCE.md"
  check "no TODO/placeholder in final docs" bash -c "! grep -qiE 'TODO|TBD|placeholder' docs/10_EVIDENCE.md docs/FINAL_REPORT.md docs/ACCEPTANCE_MATRIX.md"
  lst="$(ctest --test-dir "$BUILD" -N 2>/dev/null)"; n="$(echo "$lst" | grep -c 'Test *#')"; (( n >= 660 )) && ok "ctest discovers $n tests" || bad "only $n tests discovered (need >= 660)"
  check "ctest passes" ctest --test-dir "$BUILD" --output-on-failure
  echo "-- release candidate"
  if scripts/release_candidate.sh >"$LOG_DIR/rc.log" 2>&1; then ok "scripts/release_candidate.sh completes"; else bad "release candidate failed (see $LOG_DIR/rc.log)"; tail -10 "$LOG_DIR/rc.log"; fi
  for f in SHA256SUMS RELEASE_NOTES.md sbom.spdx.json cppmcp-sdk.skill docs-site.tar.gz; do check "dist/$f present" test -s "dist/$f"; done
  check "dist has a source tarball and a binary package" bash -c "ls dist/*src*.tar.gz >/dev/null 2>&1 && ls dist/*.tar.gz dist/*.zip 2>/dev/null | grep -viE 'src|docs-site' | grep -q ."
  check "dist/templates archive present" bash -c "ls dist/*templates* >/dev/null 2>&1"
  check "sha256sum -c dist/SHA256SUMS" bash -c "cd dist && sha256sum -c SHA256SUMS"
  check "release version carries an -rc. suffix" bash -c "grep -qE '[0-9]+\\.[0-9]+\\.[0-9]+-rc\\.[0-9]+' dist/RELEASE_NOTES.md"
  check "skill archive contains SKILL.md and references" bash -c "python3 -m zipfile -l dist/cppmcp-sdk.skill | grep -q 'cppmcp-sdk/SKILL.md' && python3 -m zipfile -l dist/cppmcp-sdk.skill | grep -q 'references/'"
  check "SBOM in dist is valid SPDX JSON" jq -e '.spdxVersion|startswith("SPDX-2.")' dist/sbom.spdx.json
  check "the release candidate script did not create a git tag" bash -c "[ -z \"\$(git tag --points-at HEAD | grep -E 'rc')\" ]"
  check "CHANGELOG has the release candidate entry" grep -qE '^## \[[0-9]+\.[0-9]+\.[0-9]+-rc\.[0-9]+\]' CHANGELOG.md
  check "RELEASING.md lists the exact tag and push commands for the owner" bash -c "grep -qE 'git tag' RELEASING.md && grep -qE 'git push' RELEASING.md"
  check "scripts/verify_all.sh includes verify_10" grep -q verify_10 scripts/verify_all.sh
  if (( ALL == 1 )); then
    if timeout 14400 scripts/verify_all.sh >"$LOG_DIR/all.log" 2>&1; then ok "scripts/verify_all.sh: every gate passes"; else bad "verify_all failed (see $LOG_DIR/all.log)"; grep -E 'RESULT|FAIL' "$LOG_DIR/all.log" | tail -12; fi
  fi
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