// SPDX-License-Identifier: MIT
#include "cppmcp/core/observability.hpp"

#include <algorithm>
#include <cctype>

namespace cppmcp {

std::string redact_secrets(std::string_view text) {
    std::string result(text);
    static const char* markers[] = {
        "Authorization:", "authorization:", "Bearer ", "bearer ",
        "token=", "access_token=", "refresh_token=", "client_secret=",
        "-----BEGIN PRIVATE KEY-----", "-----BEGIN RSA PRIVATE KEY-----"};
    for (const char* marker : markers) {
        std::string_view needle(marker);
        std::size_t start = 0;
        while ((start = result.find(needle, start)) != std::string::npos) {
            if (needle == "Authorization:" || needle == "authorization:") {
                const auto end = result.find('\n', start);
                result.replace(start, end == std::string::npos ? result.size() - start : end - start,
                               "[REDACTED]");
            } else if (needle.starts_with("-----BEGIN")) {
                const auto end = result.find("-----END", start);
                if (end != std::string::npos) {
                    const auto line_end = result.find('\n', end);
                    result.replace(start, line_end == std::string::npos ? result.size() - start : line_end - start,
                                   "[REDACTED]");
                }
            } else {
                const auto end = result.find_first_of(" \t\r\n,&", start);
                result.replace(start, end == std::string::npos ? result.size() - start : end - start,
                               "[REDACTED]");
            }
            start += 10;
        }
    }
    return result;
}

RedactingLogger::RedactingLogger(std::shared_ptr<ILogger> delegate)
    : delegate_(std::move(delegate)) {}

void RedactingLogger::log(Level level, std::string_view message,
                          const std::map<std::string, std::string>& fields) {
    if (!delegate_) return;
    std::map<std::string, std::string> safe;
    for (const auto& [key, value] : fields) {
        const std::string lower = [&] {
            std::string copy(key);
            std::transform(copy.begin(), copy.end(), copy.begin(),
                           [](unsigned char ch) { return static_cast<char>(std::tolower(ch)); });
            return copy;
        }();
        if (lower.find("authorization") != std::string::npos ||
            lower.find("token") != std::string::npos ||
            lower.find("secret") != std::string::npos ||
            lower.find("password") != std::string::npos ||
            lower.find("private_key") != std::string::npos ||
            lower.find("path") != std::string::npos) {
            safe.emplace(key, "[REDACTED]");
        } else {
            safe.emplace(key, redact_secrets(value));
        }
    }
    delegate_->log(level, redact_secrets(message), safe);
}

}  // namespace cppmcp
