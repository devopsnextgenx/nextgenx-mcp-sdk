# Run over stdio

Use stdio when a local MCP host launches the server as a child process. The
transport reads newline-delimited JSON-RPC messages from standard input and
writes protocol responses to standard output. The host owns process startup
and lifetime, so the server should exit cleanly when input closes or the host
requests shutdown.

The critical rule is that stdout is protocol-only. Do not print banners,
progress indicators, debug logs, stack traces, or build messages there.
Configure the logger to stderr, and redirect child-process output deliberately.
One stray line can make the host's JSON-RPC parser reject the connection.
Avoid shell scripts that emit status text before `exec` unless that text is
sent to stderr.

Register a local server with an absolute executable path and explicit
arguments. Do not put credentials in the registration command because they
may be visible in process listings or configuration files. Prefer a scoped
secret store or environment injection supported by the host. Limit the
server's filesystem and network access to the operations it needs.

Test by piping a valid request through the binary and parsing every output
line as JSON. Also test EOF, malformed input, maximum message size, and
diagnostic logging. See the [first server guide](../../getting-started/first-server.md),
[Claude Code registration](../../getting-started/first-server.md),
and [security checklist](../security-checklist.md).
