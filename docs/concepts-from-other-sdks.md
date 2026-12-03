# Coming from other MCP SDKs

Use this page when translating a TypeScript or Python MCP application to the
cppmcp C++ SDK. The concepts remain recognizable, but C++ types and the
transport lifetime model are different. Do not translate snippets by matching
names alone: use the installed public headers and compile against the same
package version as the target deployment.

| Common SDK concept | cppmcp equivalent |
|---|---|
| Server constructor and tool registration | `cppmcp::Server`, `ToolDefinition`, and `Server::add_tool` |
| Tool input schema and callback | `input_schema` JSON plus the `handler` member or context overload |
| Client transport / connect | `ITransport`, a transport implementation, and `Client::connect` |
| Tool listing and invocation | `Client::list_tools` and `Client::call_tool` |
| Prompt/resource registration | `Server::prompt`, `Server::resource`, and the examples feature builders |
| Request input callback | `Client::CallToolOptions` elicitation/input callbacks |
| Long-running task | Task-enabled tool mode and task-aware client APIs |
| UI resource and tool link | `AppBuilder`, `ToolBuilder::ui`, and Apps metadata |

The server currently owns built-in tool registration. Prompt, resource,
template, completion, and task handlers use the public feature API exposed
through server builders and the feature registry; check the concrete
declarations in `include/cppmcp/server/features.hpp` because these API shapes
are more specific than the TypeScript or Python abstractions. HTTP exchange
adapters can host the handler in an existing server, while the bundled Asio
server owns its listener and shutdown handle.

Prefer the project templates over a manual translation. The generator creates
a CMake project with a handler test; the
[server recipes](guides/server/tools.md) and
[client recipes](guides/client/connect.md) explain lifecycle and failure
handling. Use [testing](guides/testing.md) to compare observable behavior
instead of assuming cross-SDK parity.
