# Build your first client

Use this walkthrough when your C++ program needs to connect to an MCP server
and call one of its tools. Start with the generated `client` project for
end-to-end transport setup; the API below shows the core client lifecycle
using a server process transport. The server must already be installed or
built, and its executable path should be explicit.

```cpp {compile}
#include <cppmcp/client.hpp>
#include <cppmcp/transport/stdio.hpp>
#include <memory>

int main() {
    cppmcp::Client client({"example-client", "Example client", "1.0"});
    cppmcp::transport::StdioProcessSpec process{"/path/to/server", {}, {}, ""};
    auto transport =
        std::make_shared<cppmcp::transport::StdioClientTransport>(process);
    client.connect(transport);
    const auto tools = client.list_tools();
    client.close();
    return tools.is_object() ? 0 : 1;
}
```

Client connection performs protocol discovery and negotiation through the
configured transport. Inspect the returned tool list, select a tool by its
declared name, and provide arguments that satisfy its input schema. Use the
`CallToolOptions` callbacks when the server can request user input, emit
progress, or return task results; never auto-approve a sampling request just
because it arrived over an authenticated connection. The client owns its
connection state and should be closed when the work is done. Handle exceptions
at the application boundary and report failures rather than treating an empty
result as success.

The generated client example accepts `--url` for HTTP endpoints. See
[connecting and negotiation](../guides/client/connect.md) and
[calling tools](../guides/client/calling-tools.md) for timeout, retry, and
approval details. A successful local compile does not prove compatibility
with a particular remote host; consult the client matrix.
