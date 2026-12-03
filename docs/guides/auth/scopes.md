# Authorize with scopes

Use scopes to express the minimum authorization required for a tool, prompt,
resource, or resource template. Add static scope requirements with the
corresponding builder or provide a dynamic requirements callback when the
required set depends on a validated request attribute. Scope names should be
stable, documented, and narrow; avoid one broad administrative scope for
unrelated operations.

The SDK supports a configured scope hierarchy, where a broader granted scope
can imply narrower requirements. Define implications explicitly and test
them; do not assume conventional dotted names imply a hierarchy. Dynamic
requirements should be computed from trusted request context and return a
deterministic set. The user-provided resource URI or tenant name must not
silently grant access.

When a valid token lacks authorization, return one `insufficient_scope`
challenge containing the union of required scopes for the operation. A client
can request that union in one step-up authorization flow, avoiding a
challenge-per-scope loop. The resource server must revalidate the new token
and all operation requirements after authorization completes.

Do not use a scope as a substitute for checking ownership of a specific
record. Bind task and continuation state to the principal and perform
resource-level authorization in the handler. See
[resource-server setup](resource-server.md), [client OAuth](client-oauth.md),
and [scaling](../operations/scaling.md).

```cpp {compile}
#include <cppmcp/auth/scope_authorization.hpp>

int main() {
    cppmcp::auth::ScopeHierarchy hierarchy;
    hierarchy.add_implication("reports:admin", "reports:read");
    const cppmcp::auth::ScopeSet granted{"reports:admin"};
    const auto missing = hierarchy.missing(granted, {"reports:read"});
    return missing.empty() ? 0 : 1;
}
```
