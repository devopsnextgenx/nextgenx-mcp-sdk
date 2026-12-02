#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
ran=0
if command -v cppcheck >/dev/null 2>&1; then
  ran=1
  cppcheck --enable=warning,performance,portability --error-exitcode=1 --suppress=missingIncludeSystem --inline-suppr -I include src >/tmp/cppmcp-cppcheck.log 2>&1 || {
    cat /tmp/cppmcp-cppcheck.log
    exit 1
  }
fi
if [[ "$ran" == 0 ]]; then echo "SKIP: clang-tidy/cppcheck not installed"; fi
