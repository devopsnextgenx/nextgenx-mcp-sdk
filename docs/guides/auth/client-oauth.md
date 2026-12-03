# Configure a client OAuth flow

Use client OAuth when an MCP client must obtain a user-authorized access token
for a remote resource server. Configure trusted resource metadata and
authorization-server discovery, then use a client provider that implements
registration or a preconfigured client ID, authorization-code flow with
PKCE, state and nonce validation where applicable, and issuer (`iss`)
validation. Pin redirect handling to the expected loopback or registered
callback.

When the server returns `401` with a Protected Resource Metadata URL, resolve
that resource's authorization servers and scopes through the configured
discovery flow. Do not follow arbitrary URLs from an untrusted challenge:
apply network policy and TLS certificate validation to metadata and token
endpoints. The OAuth flow should bind the token to the intended resource
audience and the user-approved scopes.

For a `403 insufficient_scope` challenge, combine all required scopes and
perform one step-up authorization attempt. Retry the original operation only
after a new token is stored and validated. Bound retries to prevent loops.
Never pass the received MCP bearer token directly to an upstream API; use
token exchange or a separate credential with its own audience.

Token persistence should use an OS keychain or a protected store. Do not log
authorization codes, refresh tokens, private keys, or full challenge bodies.
The project's keychain integration is platform-sensitive and requires manual
verification on target systems. See [private_key_jwt](private-key-jwt.md),
[token stores](token-stores.md), and [network policy](../operations/deployment.md).

```cpp {compile}
#include <cppmcp/client/oauth_provider.hpp>
#include <memory>

int main() {
    cppmcp::client::OAuthProviderOptions options;
    options.resource_url = "https://mcp.example.test";
    options.requested_scopes = {"mcp:use", "reports:read"};
    options.token_store = std::make_shared<cppmcp::client::MemoryTokenStore>();
}
```
