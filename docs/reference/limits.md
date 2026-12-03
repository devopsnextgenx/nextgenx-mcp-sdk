# Server limit reference

Use this reference when sizing a deployment or diagnosing a rejected request.
The values are the SDK defaults, not a recommended production capacity.
Review the corresponding `ServerLimits` member and set a lower bound where
workload or threat modeling requires it. Coordinate proxy limits with the
SDK so requests are rejected predictably.

The limits table is generated from the repository's current limit definitions:

<!-- Generated from include/cppmcp/core/limits.hpp; run scripts/gen_limits_doc.sh to refresh. -->

| Name | Default | Meaning | Failure behavior |
|---|---:|---|---|
| max_http_header_bytes | 32768 | Total HTTP header bytes | Fail closed with 431/400 |
| max_http_body_bytes | 16777216 | HTTP body bytes | Reject request |
| max_http_target_bytes | 8192 | Request-target bytes | Reject request |
| http_header_timeout | 5000 ms | Header receive deadline | Close connection |
| http_body_timeout | 10000 ms | Body receive deadline | Close connection |
| http_idle_timeout | 30000 ms | Idle connection deadline | Close connection |
| max_connections | 4096 | Active connections | Reject new connection |
| max_sessions | 4096 | Protocol sessions | Reject session creation |
| sse_queue_max_bytes | 1048576 | SSE outbound queue | Disconnect slow stream |
| sse_max_streams | 4096 | Active SSE streams | Reject stream |
| max_subscriptions | 1000 | Subscriptions | Reject subscription |
| max_subscription_selectors | 16 | Selectors per subscription | Reject selector set |
| task_max_per_principal | 16 | Tasks per principal | Reject task creation |
| task_max_global | 1024 | Global task quota | Reject task creation |
| task_ttl | 60000 ms | Task lifetime | Expire task |
| task_max_result_bytes | 1048576 | Task result bytes | Reject result |
| task_max_status_bytes | 1024 | Task status text bytes | Reject update |
| schema_max_size_bytes | 1048576 | JSON Schema size | Reject schema |
| schema_max_depth | 64 | Schema nesting depth | Reject schema |
| schema_max_ref_depth | 32 | Schema reference depth | Reject schema |
| regex_max_input_bytes | 1048576 | Regex input size | Reject validation |
| uri_template_max_bytes | 8192 | URI template bytes | Reject template |
| cursor_max_bytes | 4096 | Pagination cursor bytes | Reject cursor |
| request_state_max_bytes | 8192 | Request-state bytes | Reject state |
| resource_read_max_bytes | 16777216 | Resource read bytes | Reject read |
| jwks_cache_max_entries | 128 | Cached JWKS entries | Evict oldest |
| introspection_cache_max_entries | 1024 | Introspection cache entries | Evict oldest |
| jwt_max_bytes | 65536 | JWT bytes | Reject token |
| message_max_bytes | 16777216 | JSON-RPC message bytes | Reject message |
| sampling_max_requests | 64 | Sampling requests | Reject request |
| roots_max_entries | 1024 | Root entries | Reject request |
| appbridge_message_max_bytes | 1048576 | AppBridge message bytes | Reject message |
| appbridge_rate_limit | 100 | AppBridge messages/window | Reject or throttle |
| legacy_sse_max_sessions | 128 | Legacy SSE sessions | Reject session |
| legacy_sse_queue_max_bytes | 1048576 | Legacy SSE queue bytes | Disconnect session |
| legacy_sse_max_streams | 128 | Legacy SSE streams | Reject stream |
| legacy_sse_max_message_bytes | 4194304 | Legacy SSE message bytes | Reject message |
| notifications_max_per_request | 100 | Notifications per request | Reject excess |
| request_state_ttl | 600000 ms | Request-state lifetime | Expire state |

See [server limit operations](../guides/operations/limits.md) for sizing and
[security checklist](../guides/security-checklist.md) for overload controls.
