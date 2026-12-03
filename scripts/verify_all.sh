#!/usr/bin/env bash
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 2
extra=()
[[ "${1:-}" == "--sanitizers" ]] && extra+=(--sanitizers)
gates=(verify_3b verify_3c verify_3d verify_4 verify_5 verify_5b verify_6 verify_7 verify_8 verify_9)
for gate in "${gates[@]}"; do
  if [[ ! -x "scripts/$gate.sh" ]]; then
    echo "SKIP scripts/$gate.sh"
    continue
  fi
  echo "== $gate"
  if [[ "$gate" == verify_7 ]]; then
    scripts/verify_7.sh --slice 3 "${extra[@]}"
  elif [[ "$gate" == verify_9 ]]; then
    scripts/verify_9.sh --slice 3 "${extra[@]}"
  else
    scripts/"$gate.sh"
  fi
  rc=$?
  echo "$gate rc=$rc"
  (( rc == 0 )) || exit "$rc"
done
