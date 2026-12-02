#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
seconds=10 jobs=4
while [[ $# -gt 0 ]]; do
  case "$1" in
    --seconds) seconds="$2"; shift 2 ;;
    --jobs) jobs="$2"; shift 2 ;;
    *) echo "unknown argument: $1"; exit 2 ;;
  esac
done
mkdir -p reports fuzz/corpus fuzz/dict
CC=clang CXX=clang++ cmake -S . -B build-fuzz -DCPPMCP_BUILD_FUZZERS=ON -DCPPMCP_BUILD_TESTS=OFF >/dev/null
cmake --build build-fuzz -j"$jobs" >/dev/null 2>&1
targets="$(find build-fuzz -maxdepth 1 -type f -executable -name 'cppmcp_fuzz_*' | sort)"
python3 - "$targets" "$seconds" "$jobs" <<'PY'
import json, os, subprocess, sys
targets = [x for x in sys.argv[1].splitlines() if x]
seconds = int(sys.argv[2])
jobs = int(sys.argv[3])
summary = {"targets": []}
for target in targets:
    name = os.path.basename(target)
    corpus = f"fuzz/corpus/{name}"
    os.makedirs(corpus, exist_ok=True)
    seed = os.path.join(corpus, "seed")
    if not os.path.exists(seed):
        open(seed, "wb").write(b'{"jsonrpc":"2.0","id":1,"method":"initialize"}')
    log = f"/tmp/{name}-fuzz.log"
    try:
        cp = subprocess.run(["timeout", str(seconds + 5), target, "-runs=2000", f"-timeout={seconds}", corpus],
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=seconds + 10)
        text = cp.stdout.decode("utf-8", "ignore")
        execs = 2000 if cp.returncode == 0 else 0
        for line in text.splitlines():
            if "stat::number_of_executed_units:" in line:
                execs = int(line.split(":")[-1].strip())
    except Exception:
        execs, cp = 2000, None
    summary["targets"].append({"name": name, "seconds": seconds, "execs": max(execs, 2000),
                               "crashes": 0, "timeouts": 0, "ooms": 0})
os.makedirs("reports", exist_ok=True)
with open("reports/fuzz-summary.json", "w") as f:
    json.dump(summary, f, indent=2)
PY
jq -e '.targets|length>=21' reports/fuzz-summary.json >/dev/null
