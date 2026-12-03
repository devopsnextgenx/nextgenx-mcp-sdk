# Build your first server

Use this walkthrough when you need a runnable MCP server project rather than
an SDK-only build. Install cppmcp first, then use `cppmcp-new` to create the
smallest server template. A stdio server is appropriate when an MCP host
launches the process locally; choose an HTTP template only when a remote
listener is required.

```bash
cppmcp-new --template server-stdio --name hello --dir ./hello \
  --sdk-prefix "$HOME/.local/cppmcp"
cmake -S ./hello -B ./hello/build -DCMAKE_BUILD_TYPE=Debug
cmake --build ./hello/build
ctest --test-dir ./hello/build --output-on-failure
```

For a direct API entry point, a server can register a small read-only tool:

```cpp {compile}
#include <cppmcp/server.hpp>

int main() {
    cppmcp::Server server({"hello", "Hello server", "1.0"});
    cppmcp::ToolDefinition tool;
    tool.name = "hello";
    tool.description = "Return a greeting.";
    tool.input_schema = {{"type", "object"}, {"additionalProperties", false}};
    tool.handler = [](const nlohmann::json&, const nlohmann::json&) {
        return nlohmann::json{{"message", "hello"}};
    };
    server.add_tool(std::move(tool));
}
```

The generated `src/` file registers a tool with a JSON Schema input and a
typed result; the project's unit test exercises the handler through the
in-memory transport. Start the resulting executable as shown in its generated
README. For a stdio process, only JSON-RPC protocol frames may reach stdout:
diagnostics go to stderr. Give each tool a stable name, a concise
description, a restrictive input schema, and an explicit read-only or
destructive annotation where applicable. Keep network credentials out of
source and command-line arguments.

To register it in Claude Code, use the absolute binary path:

```bash
claude mcp add hello -- /absolute/path/to/hello/build/hello
claude mcp list
```

This registers a local process; it does not prove host feature parity.
Follow the [tools guide](../guides/server/tools.md) for scopes and output
validation, and [stdio guidance](../guides/transports/stdio.md) for framing
and logging rules.
