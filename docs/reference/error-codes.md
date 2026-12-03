# Error codes

Use this page when mapping SDK protocol failures to client behavior. JSON-RPC
errors indicate a request or protocol failure; tool-level errors are returned
as tool results and should be handled separately. Do not retry every failure:
invalid input, mismatched headers, unsupported protocol versions, and missing
capabilities require a corrected request or a different negotiation path.

| Code | Name | Meaning and handling |
|---:|---|---|
| -32700 | `parse_error` | The message could not be parsed as JSON. Fix the encoding or framing; do not retry identical bytes. |
| -32600 | `invalid_request` | The message is not a valid JSON-RPC request. Correct the envelope and required fields. |
| -32601 | `method_not_found` | The peer does not provide the requested method. Check the negotiated revision and advertised capabilities; current `ping` is removed. |
| -32602 | `invalid_params` | Parameters are malformed or fail method validation. Use the advertised schema and correct the values. |
| -32603 | `internal_error` | The server encountered an unexpected internal failure. Return a redacted diagnostic identifier and inspect server logs. |
| -32020 | `header_mismatch` | HTTP method or mirrored parameter headers disagree with the JSON body. Correct the request headers/body; see [troubleshooting](../troubleshooting.md). |
| -32021 | `missing_required_client_capability` | A request requires a capability the client did not declare. Negotiate or choose a fallback path. |
| -32022 | `unsupported_protocol_version` | The requested revision is not supported. Use discovery and select a supported revision. |

HTTP status codes are separate from these JSON-RPC codes. Authentication
challenges commonly use 401, missing scope uses 403, unknown routes use 404,
oversized bodies use 413, and oversized headers use 431. The exact HTTP
mapping is transport- and phase-dependent; use the response headers and
server logs to diagnose it.

The values above come from `cppmcp/core/json_rpc.hpp`. Run the repository's
conformance and transport tests after changing the mapping. Do not expose
internal exception text, tokens, private data, or sensitive tool arguments
in public error messages.
