# Serve resources and templates

Use resources for data a client reads, and URI templates when the resource
address contains variables. Register a fixed URI with `Server::resource(uri)`
or a URI pattern with `Server::resource_template(template)`. Return text or
base64-encoded binary content with an appropriate MIME type, and include a
stable name and useful description in listings.

```cpp {compile}
#include <cppmcp/server/features.hpp>

int main() {
    cppmcp::examples::ResourceDefinition resource;
    resource.uri = "demo://status";
    resource.name = "status";
    resource.mime_type = "application/json";
    resource.read = [] {
        return cppmcp::examples::ResourceContent{
            .text = R"({"ready":true})",
            .mime_type = "application/json"};
    };
}
```

Resource reads can be static, context-aware, or typed. Context-aware callbacks
receive the URI and request context, which lets the application bind access to
the authenticated subject. Template handlers receive matched URI variables;
return no value when the requested entity does not exist. Avoid accepting
arbitrary filesystem paths from a URI. For file-backed content, configure the
sandboxed file provider with a fixed root and test symlink and platform
behavior on the target operating system. Do not disable sandbox checks to make
a path work.

The feature API also supports list pagination, completion providers,
annotations, metadata, scope requirements, cache hints, and task/elicitation
responses. Completion suggestions must be derived from values the caller can
access. Cache hints describe freshness and scope; they are not access
controls. Keep public caches separate from per-user data.

Validate `resources/list`, `resources/templates/list`, and `resources/read`
with real payloads. The SDK's interop and filesystem boundaries are described
in [limits](../operations/limits.md), [scopes](../auth/scopes.md), and the
API reference.
