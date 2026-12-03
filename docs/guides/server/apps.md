# Serve MCP Apps

Use MCP Apps when a tool result needs an interactive view alongside a useful
text response. Register an HTML resource under a `ui://` URI with the Apps
builder, associate the URI with a tool, and return a meaningful fallback for
hosts that do not render Apps. Do not assume the client has a browser, host
bridge, or support for any specific UI extension.

The server-side builder sets the resource content, title, description,
content security policy, permissions policy, domain, and cache metadata.
Restrict external connections and frame capabilities to the minimum needed.
Treat tool arguments and server responses as untrusted data when inserted
into HTML. Avoid inline executable content where possible, and never embed
long-lived credentials in the page.

```cpp {compile}
#include <cppmcp/apps/apps.hpp>

int main() {
    cppmcp::apps::UiResourceMeta meta;
    meta.csp.connect_domains = {"https://api.example.test"};
    meta.domain = "apps.example.test";
    cppmcp::apps::validate_ui_resource_meta(meta);
    const auto csp = cppmcp::apps::build_csp(meta);
    return csp.empty() ? 1 : 0;
}
```

Tool metadata links the view resource to the tool and can control model/app
visibility. Return plain text or structured data as well as the UI resource
so a non-Apps client still has an observable result. A UI resource should
declare the Apps MIME type and include its expected metadata. The host bridge
and message limits are separate from serving the page; browser sandboxing and
real rendering need host validation.

The repository includes an Apps host bridge and example resources, but a
successful local build does not prove rendering in an external Apps host.
That check remains `owner-manual` until run with the official host. See
[APPS.md](../../APPS.md) and the API reference.
