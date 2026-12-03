# Configure TLS

Use TLS whenever an HTTP MCP server is reachable beyond a trusted local
process boundary. Configure certificate and private-key material through a
deployment secret mechanism, not a checked-in file or command-line argument.
Use TLS 1.2 or newer and prefer TLS 1.3 when all clients support it. Validate
the server certificate at the client; never disable peer verification to
work around an invalid certificate.

The SDK has `HttpTlsOptions` for a TLS-enabled HTTP listener where compiled
with TLS support. A trusted reverse proxy can terminate TLS if the backend is
bound to a private interface and proxy-to-backend traffic is protected or
confined to the same host. Forwarded identity and scheme headers are
untrusted unless the proxy strips and reconstructs them and the application
accepts them only from that proxy.

Rotate certificates before expiry and monitor handshake failures. Keep the
certificate chain complete, hostname aligned with the MCP resource URI, and
private-key permissions restrictive. For OAuth, configure issuer and
resource metadata with the externally visible HTTPS URI so challenges
resolve to the correct authority.

Run a local smoke test with a trusted CA and an expected hostname; also
confirm that a client without the CA is rejected. The project keeps TLS
transport tests, but real platform keychains and production certificate
rotation remain environment-specific. See [deployment](../operations/deployment.md)
and [resource-server authorization](../auth/resource-server.md).
