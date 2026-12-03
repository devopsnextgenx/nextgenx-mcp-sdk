# Drive multi-round-trip requests

Use multi-round-trip requests when a server asks the client to collect
elicitation input or return another supported response before a tool,
prompt, or resource request can finish. Provide the client's input handlers
and a finite maximum round count. The client should present each request to a
human or trusted application policy and return only the response that the
request schema permits.

The public `Client::CallToolOptions` includes callbacks for progress, logs,
elicitation, and continuation input. A `Client::ElicitationHandler` can be
installed for flows shared across calls. Responses are validated by the
server, but the client must still validate callback results and avoid
auto-accepting consent requests. Treat decline, cancel, timeout, malformed
response, and absent capability as distinct outcomes. Never include a raw
access token or a secret gathered for another service in a continuation
payload.

```cpp {compile}
#include <cppmcp/client.hpp>

int main() {
    cppmcp::Client::CallToolOptions options;
    options.max_rounds = 3;
    options.on_elicit = [](const std::string&, const nlohmann::json&) {
        return nlohmann::json{{"action", "decline"}};
    };
    options.timeout = std::chrono::seconds(30);
}
```

Bound `max_rounds` and the overall request timeout to stop a buggy or
malicious peer from looping indefinitely. The server may preserve private
continuation state through an authenticated, opaque request-state token; do
not modify or log that token. Applications that need durable long-running
work should use tasks rather than holding an interactive call open.

Test each round with an in-memory client/server pair, including decline and
disconnect. The server-side design is in [elicitation](../server/elicitation.md);
see [authentication](../auth/resource-server.md) before passing identity into
callbacks.
