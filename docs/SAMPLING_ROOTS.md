# Sampling and roots

> **Deprecated in protocol 2026-07-28.** Both features remain functional for
> compatibility during the deprecation window, but new integrations should
> prefer direct provider APIs and explicit tool parameters/resource URIs.

The SDK exposes server-side `ToolContext::create_message` and
`ToolContext::list_roots`, plus client-side `SamplingHandler`, the mandatory
`ISamplingApprover`, `SamplingLimits`, and `RootsProvider`.

## Server requests

In the 2026-07-28 protocol, sampling and roots requests are carried as
multi-round-trip `inputRequests`. The client returns the associated
`inputResponses` with the original operation's continuation. The server checks
the per-request `sampling`/`roots` capability before requesting input, validates
the returned values, and binds continuation state to the original request and
principal.

```cpp
server.add_tool(std::move(summary_tool),
    [](const nlohmann::json& args, const nlohmann::json&,
       cppmcp::ToolContext& context) -> cppmcp::ToolHandlerResult {
        const auto answer = context.create_message(cppmcp::SamplingRequest{{
            {"messages", {{{"role", "user"},
                           {"content", {{"type", "text"},
                                        {"text", args.at("text")}}}}}},
            {"maxTokens", 256},
        }});
        return cppmcp::ToolResult::text(
            answer.value.at("content").at("text").get<std::string>());
    });
```

Legacy 2025 sessions use server-initiated `sampling/createMessage` and
`roots/list` requests. This compatibility path is bounded by the configured
input-request timeout and is not used for 2026 requests.

Sampling requests that include `tools` or `toolChoice` require the client's
`sampling.tools` capability. The server limits tool-use iterations. Sampling
responses are treated as untrusted: the SDK validates assistant role, content
blocks, model, stop reason, and configured size before returning data to the
handler. Root results are bounded and must contain valid `file:` URIs; URI and
name lengths and root count are limited.

## Client approval and roots

A client declares `sampling` only when both a sampling handler and an
`ISamplingApprover` are configured. There is no default approval. The
application's approver is the human-in-the-loop boundary; it must display
enough request context for an informed decision and be able to deny the call.
Sampling limits clamp token count, message count and size, and request rate.
Tool-capable sampling also requires explicit `sampling_tools` opt-in.

```cpp
struct Approver final : cppmcp::ISamplingApprover {
    bool approve(const cppmcp::SamplingRequest& request) override {
        return review_in_ui(request);
    }
};

cppmcp::ClientOptions options;
options.sampling_approver = std::make_shared<Approver>();
options.sampling_handler = [](const cppmcp::SamplingRequest&) {
    return cppmcp::SamplingResult::text("approved response", "app-model");
};
options.sampling_limits.max_tokens = 512;
options.roots_provider = [] {
    return std::vector<cppmcp::Root>{{"file:///workspace/project", "Project"}};
};
```

The client validates roots before exposing them. Only expose files/directories
the user has authorized; a root URI is not an OS-level sandbox by itself.
Legacy clients with `listChanged` support can emit
`notifications/roots/list_changed` after their provider changes.

See [`SECURITY.md`](SECURITY.md) for untrusted response, approval, and URI
boundaries.
