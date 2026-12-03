# List and call tools

Use `Client::list_tools` to inspect the available operations and their input
schemas, then call a tool by its exact name with JSON arguments. Validate or
collect arguments against the schema exposed by the server, but assume the
server will independently validate them. Tool descriptions and schemas are
untrusted input; do not allow them to trigger privileged local actions without
application policy.

```cpp {compile}
#include <cppmcp/client.hpp>

int main() {
    cppmcp::Client client;
    const auto tools = client.list_tools();
    if (!tools.is_object()) {
        throw std::runtime_error("tools/list returned an unexpected value");
    }
    const auto result = client.call_tool(
        "add", nlohmann::json{{"a", 2}, {"b", 3}});
    if (!result.is_object()) {
        throw std::runtime_error("tools/call returned an unexpected value");
    }
}
```

Set a call timeout and callbacks through `Client::CallToolOptions` when
progress, logging, elicitation, or continuation input is expected. Use
`call_tool_outcome` to distinguish a synchronous result from a task or input
request, and `call_tool_and_wait` only when waiting is appropriate. A tool
result marked as an application error is not the same as a JSON-RPC
transport error. Surface both to the user and retain useful, redacted
diagnostic context.

Before calling a destructive tool, apply local user approval and verify the
target resource; server annotations are hints, not policy enforcement. See
[tool definitions](../server/tools.md), [MRTR](mrtr.md), and
[task handling](tasks.md).
