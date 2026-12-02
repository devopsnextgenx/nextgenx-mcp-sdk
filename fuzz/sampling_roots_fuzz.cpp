#include <cstddef>
#include <cstdint>
#include <string_view>

#include <nlohmann/json.hpp>

#include "cppmcp/sampling.hpp"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data,
                                      std::size_t size) {
    if (size > 4 * 1024 * 1024) return 0;
    try {
        const auto value = nlohmann::json::parse(data, data + size);
        if (size != 0 && (data[0] & 1U) != 0) {
            (void)cppmcp::validate_sampling_result(value);
        } else {
            (void)cppmcp::validate_roots_result(value);
        }
    } catch (const std::exception&) {
    }
    return 0;
}
