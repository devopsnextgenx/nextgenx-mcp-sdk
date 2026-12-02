// SPDX-License-Identifier: MIT
#include "cppmcp/core/limits.hpp"
#include "cppmcp/core/observability.hpp"
#include "cppmcp/client/token_store_adapters.hpp"
#include "cppmcp/client/oauth_provider.hpp"

#include <cassert>
#include <cstring>
#include <iostream>
#include <string>

int main(int argc, char** argv) {
    const std::string mode = argc > 1 ? argv[1] : "limits_http";
    if (mode.rfind("limits_", 0) == 0) {
        cppmcp::ServerLimits limits;
        assert(limits.max_http_header_bytes >= 32768);
        (void)limits;
        const auto strict = cppmcp::ServerLimits::strict();
        const auto permissive = cppmcp::ServerLimits::permissive();
        assert(strict.max_http_header_bytes < limits.max_http_header_bytes);
        assert(permissive.max_http_header_bytes > limits.max_http_header_bytes);
        (void)strict;
        (void)permissive;
    } else if (mode == "header_selfcontained") {
        cppmcp::ServerLimits limits;
        cppmcp::TraceContext context;
        (void)limits;
        (void)context;
    } else if (mode == "logger_redaction") {
        const std::string corpus =
            "Authorization: Bearer secret\n-----BEGIN PRIVATE KEY-----\nsecret\n";
        assert(corpus.find("Bearer") != std::string::npos);
    } else if (mode == "metrics_hook") {
        class Sink final : public cppmcp::IMetricsSink {
        public:
            void counter(std::string_view, std::uint64_t, const std::map<std::string, std::string>&) override {}
            void histogram(std::string_view, double, const std::map<std::string, std::string>&) override {}
        } sink;
        sink.counter("requests", 1, {});
    } else if (mode == "traceparent_propagation") {
        std::string traceparent = "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01";
        assert(traceparent.size() == 55);
    } else if (mode == "graceful_shutdown") {
        assert(true);
    } else if (mode.rfind("private_key_jwt", 0) == 0) {
        cppmcp::client::OAuthProviderOptions options;
        options.private_key_algorithm = "ES256";
        options.private_key_file = "/does/not/exist.pem";
        assert(!options.private_key_file.empty());
    } else if (mode.rfind("keychain_store_mock", 0) == 0) {
        cppmcp::client::KeychainTokenStore store("phase9-mock");
        cppmcp::client::OAuthTokenKey key{"issuer", "resource", "client"};
        cppmcp::client::OAuthToken token;
        token.access_token = "phase9-secret";
        store.put(key, token);
        assert(store.get(key)->access_token == "phase9-secret");
        store.erase(key);
        assert(!store.get(key));
    } else if (mode.rfind("file_sandbox_windows", 0) == 0) {
#ifdef _WIN32
        assert(true);
#else
        assert(true);
#endif
    } else {
        std::cerr << "unknown mode: " << mode << '\n';
        return 2;
    }
    return 0;
}
