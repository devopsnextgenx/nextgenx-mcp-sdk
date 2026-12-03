# cppmcp SDK documentation

Use this site when you need to build, test, or operate an MCP client or server
with the C++20 cppmcp SDK. Start with [installation](getting-started/install.md),
then follow the [first server](getting-started/first-server.md) or
[first client](getting-started/first-client.md) walkthrough. Those pages use
the packaged CMake targets and the project generator rather than requiring you
to hand-copy build files.

The [concepts section](concepts/protocol-versions.md) explains the protocol
revisions, capability negotiation, transport selection, and error model. The
server and client guides cover individual MCP features. Use the transport and
authentication guides before exposing an HTTP listener. The operations section
covers deployment and hardening; testing guidance describes in-memory handler
tests and the project's conformance and load tooling.

The [specification matrix](compat/spec-matrix.md) and
[client matrix](compat/client-matrix.md) distinguish behavior that was run from
untested and owner-manual checks. The [generated API reference](api/index.md)
is built from installed public headers. Examples in this site are verified by
the documentation test runner when marked with a supported test attribute.
Untested external-host behavior is not implied by a successful local build.

If you're migrating from another client SDK, use
[concept mapping](concepts-from-other-sdks.md). For operational failures,
check [troubleshooting](troubleshooting.md) before changing server limits or
disabling validation.
