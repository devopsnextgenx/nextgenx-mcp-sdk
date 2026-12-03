# MCP specification notes

This document records source-of-truth reviews for the implemented cppmcp
phases. The specification, schema, RFCs, and extensions are versioned
separately; re-check the relevant sources before extending the implementation.

## Sources reviewed

- [MCP specification 2026-07-28](https://modelcontextprotocol.io/specification/2026-07-28)
- [2026-07-28 changelog](https://modelcontextprotocol.io/specification/2026-07-28/changelog)
- [MCP specification 2025-11-25](https://modelcontextprotocol.io/specification/2025-11-25)
- [2026-07-28 schema.json](https://github.com/modelcontextprotocol/modelcontextprotocol/blob/main/schema/2026-07-28/schema.json), snapshotted at [repository schema.json](https://github.com/devopsnextgenx/nextgenx-mcp-sdk/blob/main/schema/2026-07-28/schema.json)
- [2026-07-28 schema.ts](https://github.com/modelcontextprotocol/modelcontextprotocol/blob/main/schema/2026-07-28/schema.ts)
- [MCP Apps overview](https://modelcontextprotocol.io/docs/extensions/apps) and [MCP Apps extension specification](https://github.com/modelcontextprotocol/ext-apps/blob/main/specification/2026-01-26/apps.mdx)
- [MCP authorization](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization)
- [Authorization Server Discovery](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization/authorization-server-discovery)
- [Client Registration](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization/client-registration)
- [Authorization Security Considerations](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization/security-considerations)
- [OAuth Client Credentials extension, 2026-07-28](https://github.com/modelcontextprotocol/ext-auth/blob/main/specification/stable/oauth-client-credentials/2026-07-28/oauth-client-credentials.mdx)
- [RFC 9728](https://datatracker.ietf.org/doc/html/rfc9728), [RFC 8414](https://datatracker.ietf.org/doc/html/rfc8414), [RFC 8707](https://datatracker.ietf.org/doc/html/rfc8707), [RFC 9207](https://datatracker.ietf.org/doc/html/rfc9207), [RFC 7636](https://datatracker.ietf.org/doc/html/rfc7636), [OAuth 2.1 draft](https://datatracker.ietf.org/doc/html/draft-ietf-oauth-v2-1), [RFC 7662](https://datatracker.ietf.org/doc/html/rfc7662), and [RFC 7591](https://datatracker.ietf.org/doc/html/rfc7591)
- [MCP conformance suite](https://github.com/modelcontextprotocol/conformance)

## Phase 7 MCP Apps decisions

The implementation follows the ext-apps 2026-01-26 model: nested `_meta.ui`
is canonical, `ui://` resources use `text/html;profile=mcp-app`, and resource
metadata is read from both resource listings and read contents. CSP and domain
fields are treated as untrusted server declarations. The deprecated flat key
is opt-in.

The ext-apps host requirements say: “Host MUST construct CSP headers based on
declared domains”; when CSP is omitted, the restrictive default includes
`default-src 'none'`, `script-src 'self' 'unsafe-inline'`, and
`style-src 'self' 'unsafe-inline'`. The SDK emits those inline allowances for
single-document Views while retaining `default-src 'none'`; every external
origin remains denied unless it appears in the corresponding validated
declaration (`connectDomains`, `resourceDomains`, `frameDomains`, or
`baseUriDomains`).

The 2025-11-25 elicitation page says URL-mode requests require `mode`,
`message`, `url`, and a unique `elicitationId`, and that servers MAY send
`notifications/elicitation/complete` only to the initiating client. The
versionless legacy continuation path validates HTTPS URLs and adds the
elicitation ID before issuing the legacy request; the existing `elicit_url`
test exercises successful continuation and the missing-capability
`-32021` error. This SDK does not currently expose a completion-notification
API, so sending `notifications/elicitation/complete` is deferred and is not
claimed. The 2026-07-28 changelog removes the completion notification and
`elicitationId` from the current-era MRTR model.

Phase 7's reported baseline is 480 registered tests. Regular, ASan/UBSan, and
TSan runs were reported green before Phase 8; the 480 count is the registered
CTest count, not a count of individual sanitizer executions.

## Phase 4 Clarifications

The 2026-07-28 changelog removes `notifications/elicitation/complete` and the
`elicitationId` field. Phase 4 URL elicitation therefore uses the current
`inputRequests`/`inputResponses` MRTR flow; its legacy adapter may attach the
legacy ID only when communicating with a negotiated pre-2026 peer.

## Phase 5 specification review

Re-read the 2026-07-28 [prompts](https://modelcontextprotocol.io/specification/2026-07-28/server/prompts),
[resources](https://modelcontextprotocol.io/specification/2026-07-28/server/resources),
[completion](https://modelcontextprotocol.io/specification/2026-07-28/server/utilities/completion),
[pagination](https://modelcontextprotocol.io/specification/2026-07-28/server/utilities/pagination),
[caching](https://modelcontextprotocol.io/specification/2026-07-28/server/utilities/caching),
[subscriptions](https://modelcontextprotocol.io/specification/2026-07-28/basic/patterns/subscriptions),
and [changelog](https://modelcontextprotocol.io/specification/2026-07-28/changelog)
pages, the [2026 schema](https://github.com/devopsnextgenx/nextgenx-mcp-sdk/blob/main/schema/2026-07-28/schema.json), and the corresponding
2025-11-25 prompts, resources, completion, pagination, and subscriptions
definitions. The 2025 resources page continues to specify legacy
`resources/subscribe` and `resources/unsubscribe`; the 2026 changelog replaces
those with `subscriptions/listen`.

The 2026 prompts page states: “Servers that declare the `prompts` capability
**MUST** respond to `prompts/list` requests with the set of prompts currently
available to the requesting client.” Its `prompts/list` example includes
`resultType: "complete"`, `ttlMs`, and `cacheScope`; its `prompts/get` page
allows MRTR `InputRequiredResult`. The schema's prompt argument map is open
(`additionalProperties` is not set to false), so unknown prompt argument names
are accepted and passed to the handler; required declared arguments remain
enforced.

The 2026 changelog says: “Require `ttlMs` and `cacheScope` fields on results
returned by `tools/list`, `prompts/list`, `resources/list`, `resources/read`,
and `resources/templates/list` via a new `CacheableResult` interface.”
It also states: “Change resource not found error code from `-32002` to
`-32602` (Invalid Params).” These requirements apply to modern wires. The
2025-11-25 result shapes do not define either cache field or `resultType`, so
the compatibility layer strips them on legacy responses.

The 2026 caching page says: “Servers **MUST** provide a `ttlMs` value that is
`>= 0`.” It defines `"private"` results as reusable only within the same
authorization context and explicitly says caches **MUST NOT** be shared across
authorization contexts. It also says MRTR retries carrying `inputResponses` or
`requestState` “**MUST NOT** be cached.” A zero TTL means immediately stale.
The `CacheableResult` schema requires all of `resultType`, `ttlMs`, and
`cacheScope`.

The 2026 resources page states that URI templates use RFC 6570 and that
`resources/read` returns resource contents. The modern `Mcp-Name` requirement
is versioned in the changelog with the other standard MCP request headers;
for `resources/read` the mirrored name is the request URI. Resource-not-found
is therefore an error, never a successful empty `contents` result.
The resources page says: “Resource templates allow servers to expose
parameterized resources using URI templates” and links RFC 6570. It also says
`resources/read` “supports caching,” and that servers “MAY respond to
`resources/read` with an `InputRequiredResult`” using MRTR. The 2025-11-25
resources page retains the legacy missing-resource code `-32002`; modern
2026-07-28 follows the changelog's `-32602` change.

The 2026 changelog says: “Replace the HTTP GET endpoint and
`resources/subscribe`/`resources/unsubscribe` with `subscriptions/listen`.”
The Subscriptions page says: “The server **MUST NOT** send notification types
the client has not explicitly requested.” Its acknowledgement `notifications`
field “reflects the subset the server agreed to honor”; unsupported types are
omitted. Each acknowledgement and notification carries the originating
JSON-RPC request ID under `io.modelcontextprotocol/subscriptionId`. Thus the
schema does not require that every requested URI be accepted; the server's
acknowledgement reports the accepted subset. The subscription filter names are
`toolsListChanged`, `promptsListChanged`,
`resourcesListChanged`, and `resourceSubscriptions`; notifications carry the
listener's `io.modelcontextprotocol/subscriptionId` in `_meta`. Legacy
resource subscribe/unsubscribe and update notifications remain session-scoped
per the 2025 resources page.

The same changelog says “All results now carry a required `resultType` field”
for current-era results and defines `"complete"` for ordinary results. Its
MRTR section describes `inputRequests` plus retry-time `inputResponses`.
The 2026 schema confirms that `notifications/elicitation/complete` and
`elicitationId` are absent; no current-era completion notification is sent.

The checked-in 2026 schema defines `InputRequests` as an ID-keyed object, not an
array. An `input_required` result has at least one of `inputRequests` or
`requestState`; state-only continuation is valid. Retry the original parameters,
echo the exact state string, attach ID-keyed responses, and use a different RPC
ID. The state codec excludes the two continuation fields from its parameter
digest, not arbitrary metadata or arguments.

Form mode defaults to `form` when omitted. Its requested schema is flat and only
for non-sensitive values. The 2026 URL form contains `mode`, `message` and `url`,
not the legacy `elicitationId`. The legacy adapter adds that ID when issuing an
actual legacy URL request. Clients declare specific form/URL capabilities.

Missing required capability is `-32021` with `data.requiredCapabilities`. HTTP
uses status 400 before headers are committed; errors discovered after a forced
or emitting SSE stream starts remain on that response stream. Progress tokens
can be strings or integers. Logging is deprecated, not removed; current-era
logs are forbidden without the request's log-level opt-in.

The validator implements a bounded schema profile over jsoncons. Rejection of
external references, cycles/duplicate anchors and unsupported regex syntax is
an explicit security policy, not a claim that those schemas are invalid under
unrestricted Draft 2020-12. See [SECURITY.md](SECURITY.md).

## Protocol requirements that shape the implementation

### Modern protocol: 2026-07-28 and later

- The protocol is stateless. There is no `initialize` handshake, negotiated
  connection session, `Mcp-Session-Id`, or server-initiated JSON-RPC request.
- Every request carries `io.modelcontextprotocol/protocolVersion` and
  `io.modelcontextprotocol/clientCapabilities` in `_meta`. Clients should also
  identify themselves there; servers should return their identity in result
  `_meta`. A server must implement `server/discover`.
- Modern version compatibility is decided independently per request. A server
  rejects an unsupported version with `UnsupportedProtocolVersionError`.
- Error codes reserved by MCP are `-32020` (`HeaderMismatchError`), `-32021`
  (`MissingRequiredClientCapabilityError`), and `-32022`
  (`UnsupportedProtocolVersionError`). Resource-not-found is `-32602`; `-32002`
  is not valid for a modern server.
- Results include `resultType` (`complete` or `input_required`). A client
  interoperating with an older server treats a missing value as `complete`.
  Multi Round-Trip Requests (MRTR) return input requests and are continued by
  retrying the original operation with input responses and request state.
- Opt-in change events use `subscriptions/listen`; request-scoped progress and
  logging notifications travel on the response stream for their originating
  request. `notifications/message` is forbidden unless that request supplied
  `io.modelcontextprotocol/logLevel`.
- Modern Streamable HTTP uses POST to one endpoint. `Mcp-Method` and `Mcp-Name`
  are required and mirrored metadata must agree with the body. Modern SSE has
  no event IDs or replay / `Last-Event-ID` semantics; a lost request stream is
  retried as a new request with a new ID.
- Legacy Streamable HTTP retains session-bearing setup and `Last-Event-ID`
  semantics for resumed SSE streams, while the modern path is stateless and
  cannot replay messages by event ID.
- Cacheable list/read results carry `ttlMs` and `cacheScope`. Tool listing
  should be deterministic. `inputSchema` and `outputSchema` permit JSON Schema
  2020-12; reference resolution and composition must be bounded. `structuredContent`
  is not restricted to an object.
- Capabilities can advertise extensions. Trace context (`traceparent`,
  `tracestate`, and `baggage`) is carried in `_meta`.

### Legacy protocol: 2025-11-25 and earlier

- Legacy peers use `initialize` / `notifications/initialized`, negotiate a
  protocol version at connection setup, and may use session-bearing Streamable
  HTTP, server-initiated requests, ping, HTTP GET streams, and SSE replay.
- The compatibility layer must preserve the same application handlers while
  adapting wire behavior. Support for individual historic versions must be
  verified against their own schema and transport rules.
- The modern changelog deprecates features including roots, sampling, logging,
  ping, and the elicitation completion notification. Their presence and
  lifecycle must be checked feature-by-feature; “deprecated” does not by itself
  mean a feature disappeared from every current schema.

### Authorization

- HTTP authorization is optional for an MCP implementation. When used, MCP
  servers act as OAuth resource servers and must expose Protected Resource
  Metadata (RFC 9728). Clients use that metadata to discover authorization
  servers and support OAuth Authorization Server Metadata (RFC 8414) and
  OpenID Connect discovery.
- Client registration preference is pre-registration, then Client ID Metadata
  Documents when advertised, then Dynamic Client Registration (RFC 7591) as a
  deprecated compatibility fallback, then prompting. Authorization Code with
  PKCE, a resource indicator (RFC 8707), and issuer validation (RFC 9207) are
  part of the authorization flow.
- stdio credentials come from the environment instead of the HTTP OAuth flow.

#### Phase 6 source review

The [2026-07-28 authorization specification](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization)
states: “MCP servers **MUST** implement OAuth 2.0 Protected Resource Metadata
(RFC 9728).” Its [Authorization Server Discovery](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization/authorization-server-discovery)
page requires `authorization_servers` to contain at least one entry. It also
requires clients to prefer a `resource_metadata` URL from `WWW-Authenticate`
and otherwise try both the path-inserted and root PRM URIs.

For issuer URLs with paths, the discovery document requires this exact order:
path-inserted OAuth AS metadata; path-inserted OIDC configuration; then OIDC
configuration appended to the issuer path. For pathless issuers, it requires
OAuth AS metadata followed by OIDC configuration. The document says the
metadata `issuer` “**MUST** be identical to the issuer identifier used to
construct the well-known URL” and that mismatched metadata “**MUST NOT**” be
used. Those are exact string identity checks, not URL normalization.

The [client registration specification](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization/client-registration)
gives the preference order as pre-registration, CIMD when advertised, DCR as a
fallback, then prompting the user. It says CIMD documents “**MUST** include at
least” `client_id`, `client_name`, and `redirect_uris`, with the `client_id`
matching its URL exactly. DCR is deprecated for compatibility; local clients
use `application_type: "native"`.

The [authorization security considerations](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization/security-considerations)
state that MCP servers “**MUST** validate that tokens presented to them were
specifically issued for their use,” all authorization-server endpoints “**MUST**
be served over HTTPS,” and redirect URIs “**MUST** be either `localhost` or
use HTTPS.” PKCE support is discovered from metadata; if
`code_challenge_methods_supported` is absent, clients “**MUST** refuse to
proceed.” The same text requires S256 when the client is technically capable.
The [RFC 8707 resource indicator](https://www.rfc-editor.org/rfc/rfc8707.html)
therefore belongs on both the authorization and access-token requests.

The [RFC 9207 issuer-identification RFC](https://datatracker.ietf.org/doc/html/rfc9207)
defines response parameter `iss` as a countermeasure to authorization-server
mix-up. The MCP authorization text additionally requires state verification
and issuer comparison before sending an authorization code to a token endpoint.
The [RFC 7662 introspection RFC](https://datatracker.ietf.org/doc/html/rfc7662)
defines active-token metadata retrieval for opaque tokens. The
[OAuth Client Credentials extension](https://github.com/modelcontextprotocol/ext-auth/blob/main/specification/stable/oauth-client-credentials/2026-07-28/oauth-client-credentials.mdx)
is optional; when adopted it requires baseline authorization compliance and
pre-registered credentials, with no DCR in that flow.

The [client-credentials extension, revision 2026-07-28](https://github.com/modelcontextprotocol/ext-auth/blob/main/specification/stable/oauth-client-credentials/2026-07-28/oauth-client-credentials.mdx)
labels the grant optional. It says client credentials are established out of
band and DCR is not used for that grant. It describes private-key JWT as
recommended and client-secret authentication in the request content; its
metadata requirements name `private_key_jwt` or `client_secret_basic`. This
wording does not fully align with the Phase 6 prompt's explicit request for
Basic client authentication. The implementation supports the requested
client-secret Basic path and secret-post where configured, but does not claim
private-key JWT extension conformance; see [DECISIONS.md](DECISIONS.md).

Representative source requirements quoted above: servers “MUST implement
OAuth 2.0 Protected Resource Metadata”; `authorization_servers` “MUST contain
at least one authorization server”; PKCE clients “MUST refuse to proceed” if
the metadata does not advertise supported methods; and metadata `issuer` “MUST
be identical” to the issuer identifier used to construct the well-known URL.
These are normative requirements, not implementation suggestions. Re-check the
dated MCP pages, RFCs, and extension revision before extending the flow.

### MCP Apps

- MCP Apps is an extension, not part of the core protocol. Its resource URI is
  declared as `_meta.ui.resourceUri`; the older flat `ui/resourceUri` key is
  deprecated. The current HTML profile is `text/html;profile=mcp-app`.
- UI metadata communicates CSP/domain allowances and requested sandbox
  permissions. Hosts enforce CSP, must not assume requested permissions are
  granted, and enforce `visibility` for model- and app-originated tool calls.
- UI support is negotiated via the extension capability, and a tool still needs
  useful non-UI output for hosts that do not support the extension.

## Prompt discrepancies and resolution

1. The 2026 error enum is not a general allocation to use freely: the schema
   assigns exactly `-32020`, `-32021`, and `-32022` to the errors above. The
   project uses those exact codes and names.
2. The prompt describes all deprecated roots / sampling / logging behavior as
   legacy-only. The current specification's deprecated-features registry still
   defines roots, with its current-era request pattern using MRTR. Following the
   live spec takes precedence: any feature retained by the current schema will
   be implemented according to its current wire form, and deprecated status
   will be made explicit in the API. Phase 1 does not implement these features.
3. The prompt's description of extension negotiation as initialization-based
   is only accurate for legacy peers. Modern protocol metadata and capabilities
   are per request; current extension behavior must not depend on an
   initialization handshake.
4. The prompt permits compatibility probes on stdio. The modern stdio rules
   define probing with `server/discover` before other calls for dual-era
   clients; an unsupported-version error means “modern but different version,”
   not “legacy.” Only an unrecognized error or timeout should trigger legacy
   initialization.
5. The current protocol allows extension result types and arbitrary JSON
   `structuredContent`; the C++ API must not hard-code results to a fixed set
   of content shapes.

## Phase 1 scope

The first phase establishes the C++20/CMake foundation, a pinned JSON
dependency, the 2026 schema snapshot, strict JSON-RPC message parsing and
serialization, protocol error codes, version-era identification and highest
common-version selection, a schema-contract test, CI scaffolding, and a
cross-platform Bash build/package entry point. It does not implement a
transport, a full schema validator, server/client dispatch, or protocol
features beyond the core message and version primitives.

The schema snapshot is the official `schema/2026-07-28/schema.json`; its SHA-256
is `e8c8ae56f7dd8eab465fb2740db54042761c4f9e0e19b23b98504cec27f4c91d`.

## Streamable HTTP review

The HTTP handler work re-read the versioned transport and lifecycle material:

- [2026-07-28 Streamable HTTP](https://modelcontextprotocol.io/specification/2026-07-28/basic/transports/streamable-http)
- [2025-11-25 transports](https://modelcontextprotocol.io/specification/2025-11-25/basic/transports)
- [2025-03-26 transports](https://modelcontextprotocol.io/specification/2025-03-26/basic/transports)
- [2025-11-25 lifecycle](https://modelcontextprotocol.io/specification/2025-11-25/basic/lifecycle)
- [2026-07-28 versioning and compatibility](https://modelcontextprotocol.io/specification/2026-07-28/basic/versioning)

The current revision differs materially from the legacy transport:

- Modern Streamable HTTP is POST-only and has no session ID, GET event
  endpoint, DELETE termination, `Last-Event-ID`, or stream replay. Legacy
  2025-03-26 through 2025-11-25 retains those session and resumption rules.
- Current requests require `MCP-Protocol-Version` to match
  `_meta["io.modelcontextprotocol/protocolVersion"]`, and require `Mcp-Method`.
  `Mcp-Name` mirrors `params.name` for `tools/call` and `prompts/get`, and
  `params.uri` for `resources/read`. Request `_meta` also requires an object
  at `io.modelcontextprotocol/clientCapabilities`. Header names are
  case-insensitive.
- `Mcp-Name` and annotated `Mcp-Param-*` values use the case-sensitive
  `=?base64?...?=` sentinel for values that are not safe plain ASCII, and for
  plain values that themselves look like that sentinel.
- Missing, malformed, or mismatched mirrored headers use HTTP `400` with
  JSON-RPC error `-32020` (`HeaderMismatch`); unsupported versions use HTTP
  `400` with error `-32022` and `data.requested` / `data.supported`, as defined
  by the current schema snapshot.
- The current transport page describes `202 Accepted` for an accepted
  notification POST, but also states that the 2026-07-28 core defines no
  client-to-server notifications over Streamable HTTP. The implementation
  rejects such notifications rather than silently accepting unimplemented
  methods. JSON-RPC responses are not valid client POST bodies in this
  revision.
- Request-scoped SSE can carry related notifications followed by the final
  response; `subscriptions/listen` is a distinct long-lived stream for opted-in
  change notifications. Modern streams do not support event IDs or replay.

The versioned transport page states: “The Streamable HTTP transport mirrors
selected JSON-RPC body fields into HTTP headers so that intermediaries (load
balancers, gateways, observability tooling) can route and inspect requests
without parsing the body.” The body remains authoritative: for mirrored
fields, mismatches are rejected with `400 Bad Request` and `HeaderMismatch`.
The linked [tool-definition extension](https://modelcontextprotocol.io/specification/2026-07-28/server/tools#x-mcp-header)
states: “The `x-mcp-header` property specifies the name portion used to
construct the header name `Mcp-Param-{name}`.”
The implementation applies that rule to `Mcp-Method`, `Mcp-Name`, and declared
`Mcp-Param-*` values. For tool parameters, `x-mcp-header` stores the suffix
used to form the `Mcp-Param-{name}` header. The implementation supports string,
integer, and boolean properties, converts primitive arguments to the
specification's text representation, and requires exactly one matching header
when the property is supplied (and for required properties). Mirrored integer
values are restricted to JavaScript's safe integer range.

## Phase 4 specification review

The relevant 2026-07-28 pages were re-read: [server/tools](https://modelcontextprotocol.io/specification/2026-07-28/server/tools), [basic/patterns/mrtr](https://modelcontextprotocol.io/specification/2026-07-28/basic/patterns/mrtr), [client/elicitation](https://modelcontextprotocol.io/specification/2026-07-28/client/elicitation), [basic/utilities/progress](https://modelcontextprotocol.io/specification/2026-07-28/basic/utilities/progress), [server/utilities/logging](https://modelcontextprotocol.io/specification/2026-07-28/server/utilities/logging), and [basic/versioning](https://modelcontextprotocol.io/specification/2026-07-28/basic/versioning). The 2025-11-25 equivalents were checked for tools, elicitation, progress, logging, and lifecycle. The versioned schema used for field names is [schema.json](https://github.com/devopsnextgenx/nextgenx-mcp-sdk/blob/main/schema/2026-07-28/schema.json).

The 2026 tools page states: “This can be any JSON value (object, array, string, number, boolean, or null) that conforms to the tool's `outputSchema` if one is defined.” It also says: “For backwards compatibility, a tool that returns structured content SHOULD also return the serialized JSON in a TextContent block.” The implementation preserves the value without wrapping scalars and mirrors structured values into text by default.

The same page states: “Servers MUST provide structured results that conform to this schema.” Invalid arguments for a known tool are therefore treated as tool execution errors (`isError: true`) so the caller can self-correct; unknown tools use the specification's invalid-params protocol error (`-32602`). A server output that violates its declared schema is an internal defect: this implementation returns a generic `-32603` and records details only in the server log.

The 2026 MRTR page defines `inputRequests` as a map of server-assigned IDs to request objects and `inputResponses` as responses keyed by those same IDs. It says: “If a client request contains a `requestState` field, servers MUST treat `requestState` as an attacker-controlled input.” It further recommends binding integrity-protected state to the authenticated principal, expiry, method, and salient request parameters. Clients must echo the exact state and use a different JSON-RPC ID for the retry. At least one of `inputRequests` or `requestState` must be present in an input-required result.

The elicitation capability is per-request in 2026 (`_meta.io.modelcontextprotocol/clientCapabilities`) and initialization-negotiated in 2025-11-25. The 2026 page states: “Servers MUST NOT use form mode elicitation to request sensitive information such as passwords, API keys, access tokens, or payment credentials” and “Servers MUST use URL mode for interactions involving such sensitive information.” The implementation restricts form schemas to the schema-defined flat primitive subset.

Progress tokens must be strings or integers, and the 2026 progress page says: “The `progress` value MUST increase with each notification.” Notifications must only reference a token from an active request and stop when that request completes. Modern progress and logging notifications stay on the response stream for their request.

The 2026 logging page says a server “MUST NOT emit `notifications/message` for a request that does not include” `io.modelcontextprotocol/logLevel`; with a requested level, messages are scoped to that request's response stream. Logging is deprecated in 2026-07-28 but remains in the schema. The implementation retains the API as deprecated and keeps legacy `logging/setLevel` separate from modern request metadata.

The 2026 Subscriptions page permits a successful completion response when the server closes a `subscriptions/listen` stream itself; see the quote and gate-window clarification in [3D_EVIDENCE.md](3D_EVIDENCE.md).

The original Phase 3B HTTP server included the Asio/llhttp socket listener,
JSON responses, request-scoped SSE, cancellation on disconnect, hardening and
authentication/route seams. Phase 3D adds the incremental SSE parser and HTTP
client, modern `subscriptions/listen`, legacy GET-stream notifications,
reconnecting client subscriptions, and optional OpenSSL TLS support. Prompt and
resource notifications remain hooks only until their corresponding features are
implemented.

## Phase 3D transport and subscriptions review (2026-10-18)

The 2026-07-28 Streamable HTTP and Subscriptions pages, and the 2025-11-25 and
2025-03-26 transport overviews were re-read alongside
`schema/2026-07-28/schema.json`. The versioned Streamable HTTP pages for 2025
are contained in their respective transport overview pages; the split
`/streamable-http` URLs are not published for those versions.

The 2026-07-28 Streamable HTTP page says:

> “Every JSON-RPC message sent from the client MUST be a new HTTP POST request
> to the MCP endpoint.”

> “The client MUST include an `Accept` header listing both
> `application/json` and `text/event-stream` as supported content types.”

> “If the body is a JSON-RPC request, the server MUST return either
> `Content-Type: application/json` (a single JSON object) or
> `Content-Type: text/event-stream` (an SSE response stream). The client MUST
> support both.”

The same page says:

> “Long-lived notification streams are obtained by sending a
> [`subscriptions/listen`][subscriptions-listen] request.”

> “Resumable SSE streams via `Last-Event-ID` are not supported.”

The 2026-07-28 Subscriptions page says:

> “The server MUST NOT send notification types the client has not explicitly
> requested.”

> “The server MUST send `notifications/subscriptions/acknowledged` as the first
> message carrying the subscription's ID in `_meta` under
> `io.modelcontextprotocol/subscriptionId`, and MUST NOT send any notification
> on the subscription before it.”

> “All notifications delivered on the stream carry
> `io.modelcontextprotocol/subscriptionId` in `_meta`.”

Its example acknowledgement contains `params._meta` with the subscription ID
and `params.notifications` with the accepted subset. The schema confirms that
`SubscriptionsListenRequest` requires `id`, `jsonrpc`, `method`, and `params`;
`SubscriptionsListenRequestParams` requires both `_meta` and `notifications`;
and `SubscriptionFilter` defines optional boolean fields
`toolsListChanged`, `promptsListChanged`, and `resourcesListChanged`, plus an
optional string-array `resourceSubscriptions`.

## Phase 8 specification review

The official 2026-07-28 Tasks extension page and immutable schema snapshot were
reviewed from [modelcontextprotocol/ext-tasks](https://github.com/modelcontextprotocol/ext-tasks/blob/main/specification/2026-07-28/tasks.md)
and [schema/2026-07-28/schema.json](https://github.com/modelcontextprotocol/ext-tasks/blob/main/schema/2026-07-28/schema.json).
The extension states:

> “A server MUST NOT return `CreateTaskResult` until the task is durably
> created — that is, until a `tasks/get` for the returned `taskId` would
> resolve.”

It also states that the server alone decides whether to create a task, that
`tasks/get`, `tasks/update`, and `tasks/cancel` are the extension methods, and
that `tasks/list` and `tasks/result` are not in the extension. The SDK persists
the initial task in `ITaskStore` before returning its handle, and tests poll
across two `Server` instances that share one store.

The extension's Task Status Notifications section says servers “MAY push
status updates via `notifications/tasks`” and describes `subscriptions/listen`
with a `taskIds` filter. It requires each notification to carry the complete
`DetailedTask` state, and requires the Tasks capability for a task subscription.
The SDK routes these opt-in notifications by owned task ID; each carries the
subscription ID metadata. The `Mcp-Method` header follows the standard
Streamable HTTP method mirror. The Tasks extension specifically requires
`Mcp-Name` to equal `params.taskId` for `tasks/get`, `tasks/update`, and
`tasks/cancel`. SDK clients always send that mirror. The core transport's
standard-header table lists `Mcp-Name` as required for `tools/call`,
`resources/read`, and `prompts/get`, while the Tasks extension states the
client-side requirement for task methods. To preserve compatibility with older
task clients, this server validates `Mcp-Name` when present on task methods but
does not reject its omission; this leniency does not relax the extension's
client requirement.

The extension says task-related methods MUST authenticate and authorize each
request, and permits `-32602` for unknown task IDs. This implementation binds
task IDs to the verified `issuer|subject` (or `anonymous`) and returns the same
invalid-params error for unknown and foreign IDs. It rechecks the base MCP
scope on task requests; it does not re-evaluate the original tool-specific
scope. The in-memory store is not restart durable; multi-instance recovery and
distributed notification fan-out remain deployment responsibilities.

The 2026-07-28 [MRTR page](https://modelcontextprotocol.io/specification/2026-07-28/basic/patterns/mrtr)
states:

> “Servers MUST send server-to-client requests (such as `roots/list`,
> `sampling/createMessage`, or `elicitation/create`) using the MRTR pattern.
> The previous pattern of server-initiated requests is no longer supported.”

The page lists `tools/call`, `prompts/get`, and `resources/read` as supporting
`InputRequiredResult`. The SDK uses MRTR for modern sampling/roots and retains
server-initiated requests only in legacy sessions.

The 2025-11-25 [Sampling](https://modelcontextprotocol.io/specification/2025-11-25/client/sampling)
page says there “SHOULD always be a human in the loop with the ability to deny
sampling requests,” and says clients MUST declare `sampling.tools` for
tool-enabled sampling. The 2025-11-25 [Roots](https://modelcontextprotocol.io/specification/2025-11-25/client/roots)
page says a root URI “MUST be a `file://` URI.” The 2026-07-28 changelog
deprecates Roots and Sampling while leaving them functional during the
deprecation window; this SDK retains them for compatibility and marks the APIs
deprecated.

The 2024-11-05 [HTTP+SSE page](https://modelcontextprotocol.io/specification/2024-11-05/basic/transports)
requires an `endpoint` event when the SSE connection opens and says server
messages use SSE `message` events. It describes the endpoint as a URI but does
not specify whether it must be absolute or relative. The SDK emits a relative
endpoint and accepts either relative or absolute same-origin endpoints. The
2025-03-26 [backwards-compatibility guidance](https://modelcontextprotocol.io/specification/2025-03-26/basic/transports#backwards-compatibility)
says that after a failed initialize POST with an HTTP 4xx, a client should GET
the supplied URL and expect an SSE stream whose first event is `endpoint`.
The SDK's preferred mode probes modern and legacy HTTP before this SSE
fallback, and rejects any advertised endpoint with a different origin before
sending credentials or messages.

The 2026-07-28 changelog also states that Roots, Sampling, and Logging are
deprecated, that HTTP+SSE was deprecated since 2025-03-26, and that MRTR
replaces server-initiated requests. These are compatibility implementations,
not recommendations for new integrations.

The prompt says a listen stream “never” carries a JSON-RPC response. The
normative Subscriptions page has a graceful-closure exception: the server
SHOULD send a successful completion response for the original request before
closing a subscription itself. Normal long-lived delivery is notification-only;
graceful server-initiated closure must follow the specification.

The 2026-07-28 transport page explicitly removes GET streams and
protocol-level sessions. Those remain legacy behavior for earlier
Streamable HTTP versions. The 2025 transport material must not be applied to
modern requests.

The earlier transport overviews state:

> “This transport uses HTTP POST and GET requests.”

The 2025-11-25 transport additionally says:

> “The client MUST respect the `retry` field, waiting the given number of
> milliseconds before attempting to reconnect.”

> “If the client wishes to resume after a disconnection (whether due to network failure
> or server-initiated closure), it SHOULD issue an HTTP GET to the MCP endpoint,
> and include the `Last-Event-ID` header to indicate the last event ID it received.”

These are versioned legacy rules, not modern requirements. In particular,
legacy resumption and retry handling must remain separate from modern listen
streams, which do not support `Last-Event-ID`.

## Phase 8 sampling and roots

Reviewed the versioned [2026-07-28 MRTR](https://modelcontextprotocol.io/specification/2026-07-28/basic/patterns/mrtr),
[sampling](https://modelcontextprotocol.io/specification/2026-07-28/client/sampling),
[roots](https://modelcontextprotocol.io/specification/2026-07-28/client/roots),
and [2025-11-25 sampling](https://modelcontextprotocol.io/specification/2025-11-25/client/sampling)
and [roots](https://modelcontextprotocol.io/specification/2025-11-25/client/roots)
pages. The 2026 sampling and roots pages mark both features deprecated and say
new implementations SHOULD NOT adopt them; they remain specified for at least
twelve months. These APIs are retained here for compatibility and are marked
deprecated in C++.

The MRTR specification states that servers MUST use `input_required` with
`inputRequests` for `sampling/createMessage` and `roots/list`; the old
server-initiated pattern is no longer supported in 2026. Its `InputResponses`
examples show the corresponding `CreateMessageResult` and `ListRootsResult`
values. Legacy sessions still use server-initiated requests. Sampling clients
declare `sampling` per modern request and MUST declare `sampling.tools` before
receiving tool-enabled sampling requests. The sampling page says there SHOULD
always be a human in the loop able to deny a request; consequently the SDK
does not advertise sampling without both a configured handler and approver.
The roots data type requires `file://` URIs; the implementation additionally
rejects malformed escapes and literal or percent-encoded parent path segments.

MRTR request state binds the salient request parameters and principal. The
SDK excludes only `io.modelcontextprotocol/clientInfo` from the parameter
digest because it is informational metadata and may differ on the retry; the
method, operation parameters, client capabilities, authenticated principal,
and expiry remain integrity-bound.
