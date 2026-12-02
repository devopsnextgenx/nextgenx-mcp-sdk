# MCP Apps

Serve an MCP App by registering a `ui://` resource and linking tools to it.

```cpp
server.app("ui://demo/chart")
    .html_file("examples/apps/chart.html")
    .prefers_border(true);

server.add_tool(ToolBuilder(tool).ui("ui://demo/chart"));
server.add_tool(ToolDefinition{...});
```

Use `ToolBuilder::visibility({"app"})` for app-only tools and `{"model","app"}` for both. The deprecated flat `_meta["ui/resourceUri"]` key is emitted only with `ServerOptions::apps_emit_flat_alias = true` (or `--apps-legacy-flat-key` in examples); nested `_meta.ui` is the default.

`ServerOptions::apps_listing` may be `always` or `supported_only`. `supported_only` removes app-only tools and `_meta.ui` for unsupported clients. Since the result varies by capability, it carries `ttlMs: 0` and `cacheScope: "private"`.

Hosts may use `Client::resolve_ui()` to prefetch an app, `AppBridge` to enforce the View protocol, and `IViewChannel` to embed in a native webview.
