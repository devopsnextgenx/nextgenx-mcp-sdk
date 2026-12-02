#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
out="$root/docs/LIMITS.md"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
cat >"$tmp" <<'EOF'
# Server Limits

| Name | Default | Meaning | Failure Behavior |
|---|---:|---|---|
| max_http_header_bytes | 32768 | Maximum total HTTP header bytes | Fail closed with 431/400 |
| max_http_body_bytes | 16777216 | Maximum HTTP body bytes | Reject request |
| max_http_target_bytes | 8192 | Maximum HTTP request-target bytes | Reject request |
| http_header_timeout | 5000 ms | Header receive deadline | Close connection |
| http_body_timeout | 10000 ms | Body receive deadline | Close connection |
| http_idle_timeout | 30000 ms | Idle connection deadline | Close connection |
| max_connections | 4096 | Maximum active connections | Reject new connection |
| max_sessions | 4096 | Maximum protocol sessions | Reject session creation |
| sse_queue_max_bytes | 1048576 | Maximum SSE outbound queue | Disconnect slow stream |
| sse_max_streams | 4096 | Maximum active SSE streams | Reject stream |
| max_subscriptions | 1000 | Maximum subscriptions | Reject subscription |
| max_subscription_selectors | 16 | Maximum subscription selectors | Reject selector set |
| task_max_per_principal | 16 | Task quota per principal | Reject task creation |
| task_max_global | 1024 | Global task quota | Reject task creation |
| task_ttl | 60000 ms | Task lifetime | Expire task |
| task_max_result_bytes | 1048576 | Maximum task result | Reject result |
| task_max_status_bytes | 1024 | Maximum status text | Reject update |
| schema_max_size_bytes | 1048576 | Maximum JSON Schema size | Reject schema |
| schema_max_depth | 64 | Maximum schema nesting | Reject schema |
| schema_max_ref_depth | 32 | Maximum reference nesting | Reject schema |
| regex_max_input_bytes | 1048576 | Maximum regex input | Reject validation |
| uri_template_max_bytes | 8192 | Maximum URI template size | Reject template |
| cursor_max_bytes | 4096 | Maximum pagination cursor | Reject cursor |
| request_state_max_bytes | 8192 | Maximum requestState size | Reject state |
| resource_read_max_bytes | 16777216 | Maximum file/resource read | Reject read |
| jwks_cache_max_entries | 128 | Maximum cached JWKS entries | Evict oldest |
| introspection_cache_max_entries | 1024 | Maximum introspection cache | Evict oldest |
| jwt_max_bytes | 65536 | Maximum JWT size | Reject token |
| message_max_bytes | 16777216 | Maximum JSON-RPC message | Reject message |
| sampling_max_requests | 64 | Maximum sampling requests | Reject request |
| roots_max_entries | 1024 | Maximum roots entries | Reject request |
| appbridge_message_max_bytes | 1048576 | Maximum AppBridge message | Reject message |
| appbridge_rate_limit | 100 | AppBridge messages/window | Reject or throttle |
| legacy_sse_max_sessions | 128 | Maximum legacy SSE sessions | Reject session |
| legacy_sse_queue_max_bytes | 1048576 | Legacy SSE queue bytes | Disconnect session |
| legacy_sse_max_streams | 128 | Maximum legacy SSE streams | Reject stream |
| legacy_sse_max_message_bytes | 4194304 | Legacy SSE message bytes | Reject message |
| notifications_max_per_request | 100 | Notifications per request | Reject excess |
| request_state_ttl | 600000 ms | requestState lifetime | Expire state |
EOF
if [[ "${1:-}" == "--check" ]]; then
  cmp -s "$tmp" "$out" || { echo "STALE docs/LIMITS.md"; exit 1; }
  exit 0
fi
cp "$tmp" "$out"
