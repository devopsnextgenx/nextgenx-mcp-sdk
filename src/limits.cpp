// SPDX-License-Identifier: MIT
#include "cppmcp/core/limits.hpp"

namespace cppmcp {

ServerLimits ServerLimits::strict() {
    ServerLimits limits;
    limits.max_http_header_bytes = 16 * 1024;
    limits.max_http_body_bytes = 4 * 1024 * 1024;
    limits.max_http_target_bytes = 4096;
    limits.http_header_timeout = std::chrono::milliseconds{3000};
    limits.http_body_timeout = std::chrono::milliseconds{5000};
    limits.http_idle_timeout = std::chrono::milliseconds{15000};
    limits.max_connections = 1024;
    limits.max_sessions = 1024;
    limits.sse_queue_max_bytes = 256 * 1024;
    limits.sse_max_streams = 1024;
    limits.max_subscriptions = 256;
    limits.task_max_per_principal = 8;
    limits.task_max_global = 256;
    limits.task_ttl = std::chrono::milliseconds{30000};
    limits.task_max_result_bytes = 256 * 1024;
    limits.resource_read_max_bytes = 4 * 1024 * 1024;
    limits.jwt_max_bytes = 32 * 1024;
    limits.message_max_bytes = 4 * 1024 * 1024;
    limits.appbridge_message_max_bytes = 256 * 1024;
    limits.appbridge_rate_limit = 50;
    limits.legacy_sse_max_sessions = 64;
    return limits;
}

ServerLimits ServerLimits::permissive() {
    ServerLimits limits;
    limits.max_http_header_bytes = 64 * 1024;
    limits.max_http_body_bytes = 64 * 1024 * 1024;
    limits.max_http_target_bytes = 16384;
    limits.http_header_timeout = std::chrono::milliseconds{10000};
    limits.http_body_timeout = std::chrono::milliseconds{30000};
    limits.http_idle_timeout = std::chrono::milliseconds{120000};
    limits.max_connections = 16384;
    limits.max_sessions = 16384;
    limits.sse_queue_max_bytes = 8 * 1024 * 1024;
    limits.sse_max_streams = 16384;
    limits.max_subscriptions = 4096;
    limits.task_max_per_principal = 64;
    limits.task_max_global = 4096;
    limits.task_ttl = std::chrono::milliseconds{3600000};
    limits.task_max_result_bytes = 16 * 1024 * 1024;
    limits.resource_read_max_bytes = 64 * 1024 * 1024;
    limits.jwt_max_bytes = 256 * 1024;
    limits.message_max_bytes = 64 * 1024 * 1024;
    limits.appbridge_message_max_bytes = 8 * 1024 * 1024;
    limits.appbridge_rate_limit = 1000;
    limits.legacy_sse_max_sessions = 512;
    return limits;
}

}  // namespace cppmcp
