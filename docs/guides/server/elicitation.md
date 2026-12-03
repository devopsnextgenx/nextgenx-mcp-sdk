# Request user input with elicitation

Use elicitation when a tool, prompt, or resource needs a decision or additional
data from the user through the connected host. The server expresses a
structured request, then receives the client response through the
multi-round-trip request (MRTR) mechanism. Elicitation is optional: the client
must advertise support, and the handler needs a safe fallback when it does
not.

Keep each request specific, bounded, and non-sensitive. Form-mode input is
appropriate for constrained values; URL-mode input must be explicitly enabled
by the client and should not be used to collect credentials or payment details.
Validate the response again on the server. A user can accept, decline, or
cancel; treat all three outcomes explicitly and do not interpret a missing
field as consent. Keep private continuation state server-side rather than
trusting client-supplied state.

An application handler can return `InputRequired` through the typed result
variant or use `ToolContext::request_input` where supported. The client
provides an elicitation/input callback in `Client::CallToolOptions`; present
the complete request to the human and return a protocol-shaped response.
Configure a maximum round count and a deadline to prevent unbounded loops.

Test acceptance, decline, cancellation, malformed input, and a client with no
elicitation capability. See [client MRTR](../client/mrtr.md) and the
[security checklist](../security-checklist.md) for approval boundaries.
