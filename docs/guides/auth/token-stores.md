# Store OAuth tokens

Use a persistent token store only when a client must preserve OAuth
authorization across process restarts. Prefer the platform keychain adapter
where available. A file-backed store must be created with restrictive
permissions, protected by an encryption key held outside the store, and
excluded from source control and backups that lack equivalent protection.
Keep tokens scoped to the issuer, resource, client identity, and user.

Token stores should encrypt refresh tokens and private metadata at rest,
redact all secrets from logs, and reject tampered records. Define a rotation
and revocation procedure. Do not share one token file between unrelated users
or run it from a world-readable directory. If no safe key source is available,
prefer an in-memory store and require reauthentication instead of silently
writing plaintext.

The SDK offers token-store interfaces and adapters; exact persistence and OS
keychain behavior varies by platform and must be run on the target operating
system. Unit tests using mocks verify adapter logic but not the real keychain.
The real macOS and Windows checks remain owner-manual until confirmed in
platform CI or by the repository owner.

Do not forward a token received from a client to an upstream service. Use
token exchange or obtain a dedicated upstream credential with a separate
audience. See [security checklist](../security-checklist.md),
[client OAuth](client-oauth.md), and [deployment](../operations/deployment.md).
