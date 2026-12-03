# Register tools

Use this guide when exposing an operation that a client may invoke. Define a
tool with an accurate name and description, a restrictive object input schema,
an output schema where its result is structured, and a handler. The server
validates inputs and, by default, validates structured output against the
declared schema. Do not treat schema validation as authorization or business
validation.

```cpp {compile}
#include <cppmcp/server.hpp>

int main() {
    cppmcp::Server server({"inventory", "Inventory", "1.0"});
    cppmcp::ToolDefinition tool;
    tool.name = "item_count";
    tool.description = "Return the count for a named item.";
    tool.input_schema = {
        {"type", "object"},
        {"properties", {{"item", {{"type", "string"}, {"minLength", 1}}}}},
        {"required", {"item"}},
        {"additionalProperties", false}};
    tool.handler = [](const nlohmann::json& args, const nlohmann::json&) {
        return nlohmann::json{{"item", args.at("item")}, {"count", 0}};
    };
    server.add_tool(std::move(tool));
}
```

Return `ToolResult::structured` when a caller should receive structured
content; use `ToolResult::text` for human-readable output and
`ToolResult::error_text` for an application-level tool failure. Use a
`ToolContext` handler when the operation needs cancellation, progress,
elicitation, request state, or task status. Attach static or dynamic scope
requirements with `ToolBuilder::requires_scopes`; still check any
tenant-specific data authorization inside the handler. Mark annotations
truthfully: read-only and idempotent hints influence clients but do not
enforce safety.

Keep network calls bounded and avoid exposing raw credentials in results.
See the API reference and the [scope guide](../auth/scopes.md).
