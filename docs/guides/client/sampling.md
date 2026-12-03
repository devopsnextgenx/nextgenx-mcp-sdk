# Handle sampling requests safely

Use this guide only when integrating with a peer that relies on server-side
sampling. Sampling is deprecated in the 2026-07-28 revision and should not be
the default for new applications. A client that supports it supplies a
sampling handler and an explicit `ISamplingApprover`; production policy
should deny requests unless a person or trusted policy approves them.

Before approval, inspect the requesting server, prompt, message roles,
requested model preferences, token bounds, and included context. Limit
message and request sizes, redact unrelated user data, and do not infer user
consent from a valid MCP connection. If sampling can trigger tool execution,
apply a separate approval policy to every tool call. Treat the model response
as untrusted content, validate structure, and never execute instructions
embedded in the result.

Handle unsupported sampling capability and declined approval without
falling back to an unbounded local model call. Log the decision without
logging prompt contents or secrets. Add tests for rejection, oversized
messages, rate limits, and tool approvals.

The SDK API is defined in `cppmcp/sampling.hpp` and `ClientOptions`; confirm
the installed version's exact constructor and handler signatures. See
[server sampling and roots](../server/sampling-roots.md) and the
[security checklist](../security-checklist.md).
