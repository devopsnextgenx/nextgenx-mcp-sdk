# Use private_key_jwt

Use `private_key_jwt` when an OAuth authorization server requires a client
assertion signed by a registered client key. Configure the signing key
through a secret manager or hardware-backed key provider and register the
matching public key with the authorization server. Do not copy private key
material into a project template, source repository, process arguments, or
debug logs.

An assertion must use the issuer and subject expected for the OAuth client,
identify the token endpoint as its audience, include a short expiry, and use
a unique identifier where required. Restrict algorithm choice to the
authorization server's supported secure algorithms. Validate the server
metadata and token endpoint over TLS before sending the signed assertion.
Rotate keys with an overlap period so existing deployments can move to the
new public key without accepting an untrusted issuer.

The SDK's client OAuth path supports signed assertions through its private-key
JWT configuration. Exact key-loading types depend on the installed API
version; inspect `include/cppmcp/client/oauth_provider.hpp` and follow the
provider configuration rather than inventing a key format. Add tests for
wrong audience, expiry, key mismatch, and rotation.

Local unit tests do not prove that a live authorization server accepts the
assertion or that a platform key store works. Record those as `owner-manual`
until run. See [client OAuth](client-oauth.md), [token stores](token-stores.md),
and the API reference.
