// SPDX-License-Identifier: MIT
#pragma once

#include <chrono>
#include <cstddef>

namespace cppmcp {

struct ServerLimits {
    std::size_t max_http_header_bytes = 32 * 1024;
    std::size_t max_http_body_bytes = 16 * 1024 * 1024;
    std::size_t max_http_target_bytes = 8192;
    std::chrono::milliseconds http_header_timeout{5000};
    std::chrono::milliseconds http_body_timeout{10000};
    std::chrono::milliseconds http_idle_timeout{30000};
    std::size_t max_connections = 4096;
    std::size_t max_sessions = 4096;
    std::size_t sse_queue_max_bytes = 1024 * 1024;
    std::size_t sse_max_streams = 4096;
    std::size_t max_subscriptions = 1000;
    std::size_t max_subscription_selectors = 16;
    std::size_t task_max_per_principal = 16;
    std::size_t task_max_global = 1024;
    std::chrono::milliseconds task_ttl{60000};
    std::size_t task_max_result_bytes = 1024 * 1024;
    std::size_t task_max_status_bytes = 1024;
    std::size_t schema_max_size_bytes = 1024 * 1024;
    std::size_t schema_max_depth = 64;
    std::size_t schema_max_ref_depth = 32;
    std::size_t regex_max_input_bytes = 1024 * 1024;
    std::size_t uri_template_max_bytes = 8192;
    std::size_t cursor_max_bytes = 4096;
    std::size_t request_state_max_bytes = 8192;
    std::size_t resource_read_max_bytes = 16 * 1024 * 1024;
    std::size_t jwks_cache_max_entries = 128;
    std::size_t introspection_cache_max_entries = 1024;
    std::size_t jwt_max_bytes = 64 * 1024;
    std::size_t message_max_bytes = 16 * 1024 * 1024;
    std::size_t sampling_max_requests = 64;
    std::size_t roots_max_entries = 1024;
    std::size_t appbridge_message_max_bytes = 1024 * 1024;
    std::size_t appbridge_rate_limit = 100;
    std::size_t legacy_sse_max_sessions = 128;
    std::size_t legacy_sse_queue_max_bytes = 1024 * 1024;
    std::size_t legacy_sse_max_streams = 128;
    std::size_t legacy_sse_max_message_bytes = 4 * 1024 * 1024;
    std::size_t notifications_max_per_request = 100;
    std::chrono::milliseconds request_state_ttl{600000};

    static ServerLimits strict();
    static ServerLimits permissive();
};

}  // namespace cppmcp
