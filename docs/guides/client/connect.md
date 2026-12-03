# Connect and negotiate

Use this guide when an application needs to establish an MCP session and
select a compatible protocol revision. Create a `Client` with identifying
metadata, construct the transport, call `connect`, and close the client when
the application no longer needs it. `Client::connect` performs discovery and
negotiation; do not treat successful socket creation as a successful MCP
connection.

```cpp {compile}
#include <cppmcp/client.hpp>
#include <cppmcp/transport/stdio.hpp>
#include <memory>

int main() {
    cppmcp::Client client({"catalog-client", "Catalog client", "1.0"});
    cppmcp::transport::StdioProcessSpec process{"/opt/bin/catalog-server", {}, {}, ""};
    auto transport =
        std::make_shared<cppmcp::transport::StdioClientTransport>(process);
    client.connect(transport);
    const auto server = client.discover();
    client.close();
    return server.is_object() ? 0 : 1;
}
```

For HTTP, configure `HttpClientOptions` with the endpoint, negotiation policy,
TLS and auth providers, then call `connect_http`. Handle discovery failures,
unsupported revisions, 401 challenges, and insufficient-scope challenges
separately. Do not retry malformed requests indefinitely. Keep the transport
alive for the client's full lifetime and serialize concurrent calls only
where the selected transport or application state requires it.

For current stateless peers and older session-based servers, prefer the
default negotiation policy unless deployment testing demonstrates a need to
prefer a specific mode. Inspect `http_mode()` when diagnosing negotiation.
See [transport selection](../../concepts/transports.md), the
[HTTP client authentication guide](../auth/client-oauth.md), and the API
reference for `HttpClientOptions`.
