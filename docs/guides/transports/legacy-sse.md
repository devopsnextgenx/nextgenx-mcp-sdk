# Support legacy HTTP+SSE

Use the legacy HTTP+SSE transport only while supporting a client that cannot
use Streamable HTTP. This older transport opens a separate event stream and
uses a session-specific message POST endpoint. It is deprecated and should
not be selected for new clients or deployments. Keep the compatibility
surface enabled only as long as measured client requirements justify it.

The legacy flow binds the message endpoint to a session established through
the event stream. Session identifiers are opaque, expire, and must not be
treated as bearer authorization. Bind sessions to the authenticated
principal, validate origin and host, and enforce limits for sessions,
streams, queued bytes, and message size. An expired or unknown session
should fail explicitly; clients should reconnect using the server's defined
legacy handshake rather than reuse an old session identifier.

Do not mix legacy headers or session state with current stateless requests.
The dual-mode handler keeps those paths isolated and selects behavior from
the request's protocol metadata. Test both a legacy client and a current
client when enabling dual mode. Document which deployed hosts still require
this path and a removal plan.

See the [protocol revision guide](../../concepts/protocol-versions.md),
[limits](../operations/limits.md), and the repository's
[legacy transport note](../../LEGACY_SSE.md). Interop claims belong in the
[client matrix](../../compat/client-matrix.md).
