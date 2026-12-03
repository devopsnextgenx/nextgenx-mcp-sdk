# Serve prompts

Use prompts when a client should present a reusable, parameterized instruction
or conversation starter. Register a named prompt with a title, description,
arguments, and a rendering callback; expose only values that the caller is
authorized to see. Required arguments and completion providers help client
interfaces collect valid inputs, but the callback must still validate data.

The public builder is `Server::prompt(name)` and the feature types are
declared in `cppmcp/server/features.hpp`. The feature registry includes
pagination and authorization requirements for prompt listings and prompt
retrieval. A prompt response contains a description and a `messages` array
with typed message content. Do not place secrets, internal policy, or
untrusted interpolated instructions in a prompt body. Escape or delimit
user-controlled values, and use the minimum context needed for the task.

The public definition type keeps prompt metadata and its renderer together:

```cpp {compile}
#include <cppmcp/server/features.hpp>

int main() {
    cppmcp::examples::PromptDefinition prompt;
    prompt.name = "summary";
    prompt.description = "Summarize a supplied topic.";
    prompt.arguments.push_back({"topic", "Topic to summarize", true});
    prompt.render = [](const nlohmann::json& args) {
        return nlohmann::json{
            {"description", "A short summary"},
            {"messages", nlohmann::json::array({
                {{"role", "user"},
                 {"content", {{"type", "text"}, {"text", args.at("topic")}}}}
            })}};
    };
}
```

Prompts may request additional input through the SDK's multi-round-trip
mechanism when a callback has a `ToolContext`. Clients must advertise and
handle that capability. Keep input requests bounded, return promptly when
inputs are unavailable, and avoid storing sensitive values in public
request-state. For input completion, attach an `ICompletionProvider` to the
argument; suggestions are hints and do not replace validation.

To confirm behavior, list prompts and retrieve one with valid and invalid
arguments using the in-memory transport or a compatible client. The
[client MRTR guide](../client/mrtr.md) describes client responses; consult the
API reference for exact builder overloads.
