# Deploy an HTTP server

Use this guide when exposing a cppmcp HTTP listener outside the local host.
Prefer a private backend behind a TLS-terminating reverse proxy, or configure
the SDK listener with TLS directly. Bind only to the interface required by
the deployment. Set the canonical external resource URI and trusted OAuth
issuer from deployment configuration, and ensure the resource metadata
advertises the externally reachable HTTPS address.

Before exposing tools, enable authentication and scope checks for private
operations. Validate `Host` and `Origin`, limit accepted request sizes,
connections, session state, SSE streams, and idle time, and configure
graceful SIGTERM handling. Use a dedicated process identity with no
unnecessary filesystem or network permissions. Keep TLS keys, client
secrets, and OAuth credentials outside the image and source repository.

The service should expose a health endpoint through the host application's
supervisor or reverse proxy; do not treat a successful TCP accept as proof
that protocol negotiation, auth discovery, or the backing stores are healthy.
Readiness should be false while required shared stores or verifiers are
unavailable. Capture structured logs and metrics without logging bearer
tokens, prompts, tool arguments, or resource contents.

Run the deployed container under a non-root identity, drop unneeded
capabilities, use a read-only filesystem where practical, and pin the SDK
package version. Verify shutdown drains streams and stops task workers.
See [reverse proxies](reverse-proxy.md), [containers](containers.md),
[limits](limits.md), and the [security checklist](../security-checklist.md).
