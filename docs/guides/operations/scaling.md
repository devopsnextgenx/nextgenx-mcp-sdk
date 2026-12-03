# Scale beyond one process

Use this guide before placing multiple server replicas behind a load
balancer. Stateless protocol requests can be routed independently only when
all meaningful state is either request-scoped or shared. The built-in task
store, legacy sessions, request-state signing keys, JWKS and introspection
caches, and subscription registries have process-level behavior unless a
specific shared implementation is configured.

Provide a shared `ITaskStore` when tasks must be visible across replicas or
survive process restart. Configure identical request-state key material and
rotation windows across instances. Keep subject binding consistent. Share or
coordinate token verification caches only if the cache implementation and
trust policy support it; otherwise accept cache misses and bound upstream
fetches. Legacy SSE needs sticky routing or shared session/event state and
should be retired where clients support Streamable HTTP.

Subscriptions and event streams are connection-bound. A load balancer
should preserve each stream's connection and handle reconnects without
assuming notifications are durable. Apply per-instance and global quotas;
per-process limits multiply when replica count grows, so size them against
the service-wide capacity too.

Measure request latency, active connections, SSE queue bytes, task counts,
auth cache hit rate, and backend saturation before scaling. Load test
disconnects and rolling deployments. Do not claim exactly-once task
execution unless the shared store and handlers provide that guarantee. See
[limits](limits.md), [observability](observability.md), and
[shutdown](shutdown.md).
