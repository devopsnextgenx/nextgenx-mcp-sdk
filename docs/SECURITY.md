# Security Boundaries

## MCP Apps

UI resources are untrusted HTML. Hosts should use a sandboxed iframe and derive
its CSP from validated resource metadata, starting with `default-src 'none'`.
Hosts may restrict further but must never loosen server declarations. CSP domain
entries reject paths, credentials, keywords, control characters and non-HTTP(S)
or WebSocket schemes.

View communication is JSON-RPC over an embedder-provided channel, not direct host
DOM access. Host bridges should allow only app-visible tools, only allowlisted
resource URIs, and only `http`/`https` open-link targets after consent. Messages
are bounded and rate-limited. Teardown is acknowledged and idempotent.

## Schema Validation

Tool input schemas are compiled at registration, must describe an object, and
are checked on every invocation. Output schemas are compiled once and checked
by default. A known tool with invalid arguments returns `isError: true`; invalid
handler output returns a generic `-32603` without forwarding that output.
Disabling output validation does not disable input validation.

The default dialect is JSON Schema Draft 2020-12. Boolean schemas are supported
by the validator; the tool input root must still be an object schema. Supported
older dialect declarations are handled by jsoncons rather than reinterpreted
as Draft 2020-12.

Default limits are 1 MiB per schema, schema/instance depth 64, reference depth 64,
and 4 MiB per serialized instance. External `$ref`, `$dynamicRef` and
`$recursiveRef` are disabled, including file/HTTP references. Local JSON pointers
and anchors are permitted; cycles and duplicate anchors are rejected. Embedded
resources requiring duplicate anchors are excluded. This is a restricted profile,
not an unrestricted schema-conformance claim.

The jsoncons JSON Schema `pattern` and `patternProperties` keywords are patched
at configure time to compile and match with pinned RE2 2023-03-01. RE2 provides
linear-time matching and does not support constructs such as lookaround and
backreferences; unsupported or malformed expressions fail during registration.
The SDK also limits patterns to 512 bytes and matching input strings/property
names to 1024 bytes to bound memory and total work. `regex_redos_budget` measures
representative overlapping-alternation and nested-quantifier patterns against
the configured budget.

## Authenticated requestState

Modern continuations use an opaque `requestState` string. The default codec
authenticates it with HMAC-SHA256 using OpenSSL Crypto and checks the MAC with a
constant-time comparison. Claims bind method, tool, original parameters,
authenticated subject, requested input IDs, round count, issue time and expiry.
Only `inputResponses` and `requestState` are excluded from parameter binding;
clients must preserve the original arguments/metadata and use a new RPC ID.

The token is authenticated, **not encrypted**. Its hex-encoded claims are readable.
Never put credentials, access tokens or sensitive private application data in
the continuation payload. The default token limit is 8192 bytes, TTL 600 seconds,
and maximum input-round count ten.

Without configuration each server generates a random process-local key. A
restart invalidates outstanding tokens, and another instance cannot verify them.
For a server pool, configure identical ordered `ServerOptions::request_state_keys`;
the last key signs new tokens and every configured key can verify old tokens.
Keep old keys only for the required expiry window. IDs are unique short ASCII
identifiers, and secrets are exactly 64 hexadecimal characters. Load production
secrets from protected configuration, not source control or command history.
The example's `--request-state-key` flag is for local testing and is visible to
process inspection.

The default subject is `anonymous`. Multi-user HTTP deployments must provide
`HttpHandlerOptions::request_state_subject` using an identity already verified
by the authenticator, or supply `IRequestStateSubjectProvider`. Do not derive it
from an unverified identity header or JSON metadata. Embedding adapters can set
the trusted subject on `ToolContext`. A token issued for one subject cannot
authorize continuation as another subject.

Stateless authentication does not make a token single-use. Replaying a valid
token for the same subject and original operation remains possible until expiry.
Destructive handlers must implement idempotency or consume a durable nonce when
one-time execution is required. Recheck authorization on every retry.

Applications may inject their own `IRequestStateCodec`; they must preserve
authentication, expiry, binding and resource limits themselves.

## HTTP OAuth resource-server boundary

The HTTP OAuth boundary is opt-in. When enabled, require Bearer credentials on
every MCP endpoint request; never place an access token in a URL. `AuthContext`
contains verified identity, audience, scopes and claims, but deliberately has
no raw-token accessor. `ITokenExchanger` is the appropriate application-level
boundary for obtaining a separate upstream token; do not forward the inbound
MCP access token to another service.

JWT algorithm confusion is prevented by an explicit allow-list in `JwtVerifier`
(RS256, PS256, ES256 and
EdDSA by default), requires key/algorithm type agreement and rejects `none`,
HMAC algorithms and token-supplied key locations/material (`crit`, `jku`,
`x5u`, `jwk`). It checks exact configured issuer strings, resource audience,
expiration and optional time claims before returning an `AuthContext`. Keep the
allow-list narrow and never add HMAC for a verifier that accepts RSA public
keys.

SSRF protection for JWKS, metadata and introspection fetches uses
`cppmcp::net::NetworkPolicy`.
The policy resolves once, validates every returned address, and connects to the
resolved endpoint rather than resolving again at connect time. It blocks
loopback/private/link-local/CGNAT and metadata ranges by default, disallows
redirects, bounds response sizes and applies connect/read timeouts. TLS
certificate and hostname verification remain enabled. The
`--auth-insecure-http-for-testing` option permits HTTP only when all resolved
destinations are loopback; it is for local fixtures, never deployment.

JWKS refreshes are rate-limited for unknown key IDs. Cache behavior and the
configured stale-key grace period matter in multi-instance deployments: each
process has its own cache and rotation visibility. Introspection cache state
is also process-local. Configure issuers and the resource audience identically
across instances, monitor verifier failures without recording tokens, and allow
the authorization server to recover before stale-key grace expires.

Legacy HTTP sessions are bound to issuer, subject and client ID at initialize.
Presenting a different principal does not reveal the session and is treated as
not found. Sessions are not authentication credentials; every request still
needs a valid bearer token. Scope authorization is checked after request
parsing and before dispatch, and request-state continuation subjects use the
authenticated issuer and subject. An optional `IRateLimiter` hook receives the
peer key for failed authentication attempts and can reject them with HTTP 429;
applications provide the limiter and its shared/distributed state.

OAuth client credentials and tokens are separated by issuer; access-token
entries are keyed by issuer, resource, and client ID. File storage is atomically
replaced with restrictive permissions and can be AES-256-GCM encrypted using
an environment-provided key. Do not copy token values into CLI arguments,
logs, diagnostics, or telemetry. The loopback OAuth callback is one-shot and
time-limited; it accepts only the callback route and returns a constant page.
CIMD hosted on loopback is a test-only relaxation and must not be used as a
production document URL.

The HTTP client does not automatically follow network redirects. Its local
`http-follow` test launcher follows only the exact loopback OAuth callback.
Tokens are attached only to the configured MCP origin and are not sent to
authorization-server endpoints or another origin.

Long-lived HTTP streams are closed at the verified token's expiration.
Applications and clients must reconnect with a valid token. Multi-instance
deployments need a coordinated request-state key and must account for each
process's independent JWKS and introspection caches.

The project has no OS keychain adapter yet. Environment-variable encryption
keys reduce accidental plaintext storage but do not replace managed key
provisioning or rotation.

## File resources

The public file-resource provider opens paths relative to a pinned root
directory and rejects symlinks on POSIX. On Windows, file reads fail closed by
default because the current implementation cannot provide the same
handle-relative no-follow guarantee. `allow_unsafe_windows_sandbox` is an
explicit compatibility opt-in and does not provide equivalent confinement;
do not enable it for untrusted resource paths.

## User Input

Form elicitation is for non-sensitive values only. Schemas are flat, with
primitive fields or string-selection arrays. Obvious secret field names,
password formats and write-only fields are rejected on the server and by the
built-in form callback path. Applications remain responsible for never asking
for passwords, tokens, recovery codes or other secrets through forms; field-name
checks cannot infer every value's sensitivity.

Use URL elicitation for sensitive interactions. Server URL requests require
HTTPS; clients explicitly opt in with `allow_url_elicitation`. The SDK does not
open URLs or grant consent automatically. Validate/present the destination and
requested action. Generic `on_input` callbacks own their UI and safety policy.

Accepted form responses are checked against the requested schema. Unknown IDs
and invalid actions/content are rejected before invoking the handler. Decline
and cancel are explicit results, not implicit approval.

Modern requests advertise capabilities per request and use MRTR retries, never
server-initiated RPC requests. Legacy HTTP uses negotiated session capabilities,
server requests on the call's SSE stream and session-correlated response POSTs.
Legacy waits default to 30 seconds, observe disconnects, and permit at most 32
pending inputs per session. The stdio example uses worker dispatch so its reader
can receive nested legacy responses.

## Tasks

Task IDs are generated with cryptographic randomness and bound to the verified
`issuer|subject`, or `anonymous` without authentication. `tasks/get`,
`tasks/update`, and `tasks/cancel` re-run request authentication and the base
scope check. A missing or foreign ID is reported as `-32602` to avoid exposing
task existence. The original tool-specific scopes are not re-evaluated after
creation: task access is gated by the configured base MCP scope plus owner
binding. Applications that need revocation tied to an original tool scope
should implement that policy in a custom store or authorization layer.

The default per-principal active-task quota is 16, the global cap is 1024, and
the default TTL is 60 seconds. Results and status messages are size-bounded;
the default task result/input bound is 1 MiB. The in-memory store is not
durable across process restart. A production multi-instance deployment needs a
durable shared `ITaskStore`, task-worker recovery, and routing that reaches the
instance able to resume the work. Never place bearer tokens, API keys, or other
credentials in task input, status messages, or results. Cancellation is
cooperative and handlers must check their cancellation token.

## Sampling and roots

Sampling and roots are deprecated in protocol 2026-07-28. Sampling always
requires an application-provided handler and explicit `ISamplingApprover`;
there is no default approval. The human-in-the-loop approver must be able to
deny, inspect, or edit requests in the UI. Sampling responses are untrusted and must pass role,
content-type, stop-reason, and size validation before use. Tool-use requests
need explicit `sampling.tools` capability and have a bounded iteration count.

Roots are user-provided boundaries, not a filesystem sandbox. Only expose
authorized `file:` URIs, validate their syntax and bounds, and enforce actual
filesystem confinement in the resource/tool implementation.

## Legacy HTTP+SSE

The 2024-11-05 HTTP+SSE transport is deprecated. Its `endpoint` event is
untrusted input. The client resolves relative endpoints against the SSE URL
and requires an exact scheme/host/port match before sending any request or
Authorization header; cross-origin and protocol-relative endpoints are
rejected. The server validates Host and Origin on stream opens and message
POSTs, authenticates every request, binds sessions to the authenticated
principal, and treats the session ID only as a lookup key. Never treat a
query-string `sessionId` as authentication.

## Logging and Callbacks

Modern logs require a per-request log level; legacy filtering follows
`logging/setLevel`. Logging is deprecated in the 2026 protocol. Prefer stderr or
an application telemetry system for operational diagnostics.

Structured log redaction masks common credential fields and path/newline-bearing
strings. Diagnostic stdio logs report frame sizes, not payloads. Tool exceptions
and output-validation failures do not log/return arbitrary exception text.
Redaction is not a DLP guarantee: keep secrets out of application logs/events.

Notification count and emission interval are configurable. Progress requires a
string/integer token, finite values and strictly increasing progress. Finished
or cancelled contexts drop further emissions. The client generates/routes its
own string tokens. Logging-enabled calls and legacy tool calls are serialized
per client because their wire messages lack general per-call correlation.
Callbacks are synchronous: do not make reentrant blocking calls on the same
client. Timeouts cannot forcibly interrupt arbitrary user callback code; UI
callbacks must honor application cancellation/deadlines.

## Transport and Test Environment

Bind locally by default. Remote deployments need TLS, authenticated principals,
Host/Origin allowlists and appropriate proxy/body/header limits. Do not enable
insecure remote mode or disable certificate checks in production. Handlers should
produce explicit SDK results rather than pass through an untrusted object as a
pre-serialized internal ToolResult marker.

Ubuntu 25.04 is the requested development/test base and is out of security
support. Do not publish it as a production runtime. Bounded fuzz and sanitizer
runs are not proof that every input or concurrent schedule is safe.

## File sandbox and URI trust boundaries

The example's file-backed resource is opt-in and accepts a relative path from
the `demo://files/{+path}` template only when `--resource-root` is configured.
The path is percent-decoded once by template matching; the provider rejects
residual encoded traversal, `.`/`..` or empty components, absolute and drive
paths, UNC forms, backslashes, NUL/control bytes, hidden components, and paths
over 4096 bytes. Reads are capped before and during I/O by
`--max-resource-bytes`; only regular files are returned. Failures use a generic
invalid-params error and do not reveal host paths or distinguish forbidden from
missing files. Text is emitted only for valid UTF-8 with a text-like MIME type;
other bytes are base64 blobs.

On POSIX the provider opens the root and walks each component with `openat`,
`O_NOFOLLOW`, and `O_DIRECTORY` for intermediate directories, then checks the
opened file descriptor with `fstat` and performs bounded reads. This prevents
symlink traversal and avoids a check-then-open race. The current Windows
implementation uses canonical-path containment with standard filesystem
streams; it does not provide equivalent handle-relative reparse-point/TOCTOU
guarantees and should not be used as a hostile multi-user sandbox. A future
Windows implementation must use no-follow handles and verify the final path
from the opened handle before this guarantee can be claimed cross-platform.

The example URI-template matcher has bounded, left-to-right matching and
percent-decodes captures once. Do not treat URI template values as filesystem
paths or authorization decisions; each consumer must validate its own
canonicalized values. Template registration and matching currently cover the
simple segment form plus the example's reserved path and form-query forms;
this is not a claim of full RFC 6570 expansion/matching conformance.

Modern listeners are bounded by global/per-peer listener limits, a per-listener
maximum of 256 resource URIs, and a bounded event queue. Resource filters are
canonicalized, deduplicated and limited to the first 256 distinct URIs; the
acknowledgement reports the accepted set. Applications should handle limit
errors and reconnects explicitly; no notification is delivered for an URI that
was not accepted or a notification type that was not requested.

Modern cache fields are emitted with a zero TTL for changing counter data and
otherwise use the example's documented TTL. Applications should use `private`
scope for authorization-dependent content; `public` is safe only when the
result cannot vary by caller. Never share private cache entries across
authorization identities, and do not cache MRTR continuations.

TSan needs process-local ASLR/personality setup that Docker's default seccomp
profile blocks here. The verification container uses
`--security-opt seccomp=unconfined` only for isolated testing, with no published
ports or host security-setting changes. Do not copy this setting into production
container deployments. Sanitizer builds use static libraries; the regular gate
also builds the shared libraries and verifies the installed consumer.