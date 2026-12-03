# Protect an HTTP resource server

Use resource-server authentication before exposing tools, prompts, or
resources containing private data. Configure the canonical resource URI,
trusted authorization-server issuer, accepted audience, and a verifier
appropriate to the deployment. The SDK can serve Protected Resource Metadata
and issue a 401 challenge that points a client to that metadata. Authentication
does not replace per-operation scope checks or application-level tenant
authorization.

For JWT access tokens, validate the signature against the trusted issuer's
JWKS, exact issuer, intended audience, expiry, and other required claims.
Refresh JWKS through a bounded cache and fail closed when validation cannot
establish trust. For opaque tokens, use a configured introspection verifier
with an authenticated endpoint and bounded timeouts. Never accept a token
because it is merely decodable or signed by an arbitrary key.

Return 401 when authentication is absent or invalid and include the resource
metadata reference needed for authorization discovery. Return 403 with an
`insufficient_scope` challenge when the identity is valid but lacks a
required scope. A client may reauthorize once for the union of missing
scopes; avoid repeated challenge loops. Keep secrets and raw tokens out of
logs, errors, task metadata, and tool results.

The static verifier is intended only for controlled development setups; a
production service should configure a JWT or introspection verifier:

```cpp {compile}
#include <cppmcp/auth/auth_context.hpp>

int main() {
    cppmcp::auth::AuthContext identity;
    identity.issuer = "https://issuer.example.test";
    identity.subject = "development-user";
    identity.audience = {"https://mcp.example.test"};
    cppmcp::auth::StaticBearerAuthenticator verifier("local-dev-token",
                                                       std::move(identity));
}
```

Configure issuer, audience, and resource URI from trusted deployment
configuration and test wrong-issuer, wrong-audience, expired, malformed, and
missing tokens. See [scope hierarchy](scopes.md),
[client OAuth](client-oauth.md), and the API reference.
