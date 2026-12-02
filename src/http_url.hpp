// SPDX-License-Identifier: MIT
#pragma once

#include <algorithm>
#include <stdexcept>
#include <string>
#include <string_view>

namespace cppmcp::transport::detail {

struct Url {
    std::string host;
    std::string port;
    std::string target;
    std::string authority;
    bool tls = false;
};

inline std::string lowercase(std::string_view text) {
    std::string result(text);
    std::transform(result.begin(), result.end(), result.begin(),
                   [](unsigned char ch) {
                       if (ch >= 'A' && ch <= 'Z') {
                           return static_cast<char>(ch - 'A' + 'a');
                       }
                       return static_cast<char>(ch);
                   });
    return result;
}

inline Url parse_url(std::string_view value) {
    const bool tls = value.starts_with("https://");
    if (tls) {
        value.remove_prefix(8);
    } else if (value.starts_with("http://")) {
        value.remove_prefix(7);
    } else {
        throw std::invalid_argument("HTTP client URL must use http:// or https://");
    }
    const auto path_start = value.find_first_of("/?#");
    const auto authority = value.substr(0, path_start);
    if (authority.empty() || authority.find('@') != std::string_view::npos) {
        throw std::invalid_argument(
            "HTTP client URL must have a host and no user information");
    }
    Url result;
    result.tls = tls;
    result.authority.assign(authority);
    result.target = path_start == std::string_view::npos
        ? "/" : std::string(value.substr(path_start));
    if (result.target.front() == '?' || result.target.front() == '#') {
        result.target.insert(result.target.begin(), '/');
    }
    if (authority.front() == '[') {
        const auto close = authority.find(']');
        if (close == std::string_view::npos) {
            throw std::invalid_argument("invalid bracketed IPv6 host in HTTP URL");
        }
        result.host.assign(authority.substr(1, close - 1));
        if (close + 1 < authority.size()) {
            if (authority[close + 1] != ':') {
                throw std::invalid_argument("invalid port in HTTP URL");
            }
            result.port.assign(authority.substr(close + 2));
        }
    } else {
        const auto colon = authority.rfind(':');
        if (colon != std::string_view::npos) {
            result.host.assign(authority.substr(0, colon));
            result.port.assign(authority.substr(colon + 1));
        } else {
            result.host.assign(authority);
        }
    }
    if (result.host.empty()) {
        throw std::invalid_argument("HTTP client URL host must not be empty");
    }
    if (result.port.empty()) {
        result.port = tls ? "443" : "80";
    }
    return result;
}

inline Url resolve_same_origin_endpoint(const Url& base,
                                        std::string_view endpoint) {
    if (endpoint.empty() || endpoint.find_first_of("\r\n#") != std::string_view::npos ||
        endpoint.starts_with("//")) {
        throw std::runtime_error(
            "legacy SSE endpoint URI is invalid or cross-origin");
    }
    Url resolved;
    if (endpoint.starts_with("http://") || endpoint.starts_with("https://")) {
        resolved = parse_url(endpoint);
    } else {
        resolved = base;
        if (endpoint.front() == '/') {
            resolved.target.assign(endpoint);
        } else {
            auto path = std::string_view(base.target);
            const auto query = path.find('?');
            if (query != std::string_view::npos) {
                path = path.substr(0, query);
            }
            const auto slash = path.rfind('/');
            resolved.target.assign(
                path.substr(0, slash == std::string_view::npos ? 0 : slash + 1));
            resolved.target.append(endpoint);
        }
        if (resolved.target.find_first_of("\r\n#") != std::string::npos ||
            resolved.target.find("/../") != std::string::npos ||
            resolved.target.starts_with("../") ||
            resolved.target.find("/./") != std::string::npos) {
            throw std::runtime_error("legacy SSE endpoint URI is invalid");
        }
    }
    if (resolved.tls != base.tls ||
        lowercase(resolved.host) != lowercase(base.host) ||
        resolved.port != base.port) {
        throw std::runtime_error(
            "legacy SSE endpoint origin does not match the SSE URL origin");
    }
    return resolved;
}

}  // namespace cppmcp::transport::detail
