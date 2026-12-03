# Subscribe and reconnect

Use subscriptions when the client needs updates after reading a resource or
catalog. Register a callback for the resource URI or use the listen API with
the relevant selector, and retain the returned handle until unsubscribing.
Treat notifications as invalidation hints: fetch the current resource again
and make the read idempotent.

HTTP event streams can end because of network interruption, server shutdown,
or queue limits. The client transport exposes reconnect behavior and the
`Client` refreshes its resource listener and resubscribes tracked URIs. Your
application should still handle callbacks arriving late, duplicated, or not
at all. Do not use a subscription as an audit log or durable event queue.
After reconnection, re-read important state and reconcile it with your local
cache.

Subscription filters and per-peer limits are enforced by the server. Keep
filters narrow and avoid creating unbounded callback registrations from
untrusted input. Clear callbacks and close listen handles during shutdown so
worker threads and sockets do not outlive the owning client.

Test a normal notification, reconnect after a dropped stream, server restart,
and slow consumer behavior. The server's notification hooks are described
in [server subscriptions](../server/subscriptions.md); see
[Streamable HTTP](../transports/streamable-http.md) for SSE framing and
[shutdown](../operations/shutdown.md) for handle lifetime.
