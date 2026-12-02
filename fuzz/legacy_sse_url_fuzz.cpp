#include <cstddef>
#include <cstdint>
#include <string_view>

#include "../src/http_url.hpp"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data,
                                      std::size_t size) {
    if (size > 8192) return 0;
    try {
        (void)cppmcp::transport::detail::parse_url(
            std::string_view(reinterpret_cast<const char*>(data), size));
    } catch (const std::exception&) {
    }
    return 0;
}
