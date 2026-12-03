# Shut down gracefully

Use graceful shutdown when the service owns HTTP connections, event streams,
or task workers. On SIGTERM, stop accepting new work first, notify or close
active streams according to the host policy, allow bounded in-flight handlers
to finish, cancel remaining tasks at the deadline, and flush redacted
telemetry. Set the process supervisor's grace period longer than the
application's internal shutdown budget.

The HTTP server returns a handle whose stop/wait operations control the
listener lifetime. Retain the handle while the server is active and invoke
shutdown from the process signal path through a safe synchronization
mechanism; do not call complex teardown from an async signal handler. Join
worker threads and close clients/listeners before destroying shared state.

Task completion and cancellation are separate outcomes. If tasks are
in-memory, restarting the process can lose their records; document that
behavior or persist through a shared task store. Do not report graceful
success if workers have been abandoned or streams remain unbounded.

Test SIGTERM during an idle state, an active request, a long task, and an SSE
stream. Verify the process exits before the platform deadline and no new
requests are accepted after draining begins. See [container probes](containers.md),
[scaling](scaling.md), and [limits](limits.md).
