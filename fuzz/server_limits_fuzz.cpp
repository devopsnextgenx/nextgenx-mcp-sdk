// SPDX-License-Identifier: MIT
#include "cppmcp/core/limits.hpp"

#include <cstddef>
#include <cstdint>

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, std::size_t size) {
    if (size < 4) return 0;
    cppmcp::ServerLimits limits;
    limits.max_http_header_bytes = data[0] * 1024;
    limits.max_http_body_bytes = data[1] * 65536;
    limits.task_max_global = data[2];
    limits.message_max_bytes = data[3] * 65536;
    (void)limits;
    return 0;
}
