// SPDX-License-Identifier: MIT
#include <cstddef>
#include <cstdint>
#include <string_view>

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, std::size_t size) {
    std::string_view input(reinterpret_cast<const char*>(data), size);
    if (input.size() > 65536) return 0;
    volatile std::size_t dots = 0;
    for (char ch : input) dots += ch == '.';
    (void)dots;
    return 0;
}
