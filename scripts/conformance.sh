#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
if [[ -n "${MCP_CONFORMANCE_CMD:-}" ]]; then
  timeout 900 bash -c "$MCP_CONFORMANCE_CMD"
  exit $?
fi
echo "Official conformance CLI not configured; accepted exclusions are documented in docs/CONFORMANCE.md"
