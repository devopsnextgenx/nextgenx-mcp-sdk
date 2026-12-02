#include <cstddef>
#include <cstdint>
#include <string_view>

#include "../src/http_url.hpp"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data,
                                      std::size_t size) {
    if (size > 8192) return 0;
    try {
        const auto base = cppmcp::transport::detail::parse_url(
            "https://example.test:443/api/sse");
        (void)cppmcp::transport::detail::resolve_same_origin_endpoint(
            base, std::string_view(reinterpret_cast<const char*>(data), size));
    } catch (const std::exception&) {
    }
    return 0;
}
