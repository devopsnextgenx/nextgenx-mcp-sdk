# Sampling and roots

Use sampling or roots only when an MCP host offers a server-mediated model
request or filesystem context needed by an existing integration. Both
capabilities are deprecated in the 2026-07-28 protocol revision; prefer
explicit application services and user-controlled resource selection for new
designs. The SDK preserves the older capability path for compatible clients,
but a modern client may not expose it.

Sampling requests must be constrained by the host and the application.
Treat sampled text as untrusted model output, pass only the minimum context,
and require an explicit approval policy before tools can be invoked. Limit
message size and the number of sampling/tool iterations. Do not use sampling
as an authorization decision or execute generated tool calls automatically.

Roots are client-provided URI boundaries, not proof of permission to read
files. Normalize and validate any root before using it, and keep file access
inside the sandbox provider. A root-list-changed notification is a cue to
refresh, not a durable event. Handle an empty roots list and unsupported
capability as normal conditions.

The client implementation accepts a sampling handler and an
`ISamplingApprover`; production code should use an approval implementation
that defaults to deny. Run the sampling and roots tests for the pinned SDK
version and document client-specific behavior as `verified`, `untested`, or
`owner-manual` in the [compatibility matrix](../../compat/client-matrix.md).
See [SECURITY.md](../../SECURITY.md) for trust boundaries.
