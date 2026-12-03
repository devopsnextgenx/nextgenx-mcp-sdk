# Test MCP handlers and clients

Use the in-memory transport for deterministic tests of server and client
behavior without sockets or external hosts. Build a client/server pair over
the in-memory connection, register the handler under test, then assert
observable results, protocol errors, callbacks, and authorization decisions.
Keep each test independent and bound execution time so regressions fail
clearly in CI.

```cpp {compile}
#include <cppmcp/core/connection.hpp>
#include <cppmcp/server.hpp>

int main() {
    cppmcp::Server server;
    cppmcp::ToolDefinition definition;
    definition.name = "health";
    definition.description = "Return a local health marker.";
    definition.handler = [](const nlohmann::json&, const nlohmann::json&) {
        return nlohmann::json{{"healthy", true}};
    };
    server.add_tool(std::move(definition));
    return server.has_tool("health") ? 0 : 1;
}
```

Use conformance tests for protocol request/response behavior and adversarial
cases for malformed JSON, headers, scopes, URI templates, and transport
framing. Fuzz parsers and schema inputs with the repository's existing
libFuzzer targets; fuzzing your own input parser should use a bounded corpus
and sanitizer-enabled build. For load tests, use the included loadgen or a
controlled harness, record concurrency and request mix, and measure
latency/error distributions rather than a single throughput number.

Test real networking separately: loopback smoke tests do not prove reverse
proxy, browser Apps host, real OAuth issuer, or keychain behavior. Label such
checks accurately in the compatibility matrix. See [performance](performance.md),
[packaging](packaging.md), and the repository's conformance evidence.
