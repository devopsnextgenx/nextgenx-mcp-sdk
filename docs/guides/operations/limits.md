# Configure server limits

Use `ServerLimits` to bound untrusted request sizes, connections, concurrent
sessions, task resources, subscriptions, caches, and UI bridge traffic.
Start with the documented defaults and change only a limit tied to an
observed workload. Increasing a limit raises the amount of memory, CPU, or
network state an unauthenticated or authenticated client can consume.

The limits are surfaced from the SDK and generated into
[the limits reference](../../reference/limits.md). For HTTP deployments,
coordinate header, body, connection, and idle limits with the reverse proxy
and application server. A smaller proxy limit may reject requests before
cppmcp can handle them; a much larger proxy limit can consume resources
outside the SDK's own bounds. For task deployments, consider per-principal
and global quotas together with TTL and result size.

Choose values from measured percentile payload sizes and concurrency, retain
headroom for protocol metadata, and set operational alarms before a limit
becomes the normal path. Rejection is intentional: handle 413/431, quota
errors, expired cursors, or closed slow-consumer streams explicitly instead
of automatically retrying identical input.

Run the corresponding boundary tests after changing configuration, including
oversized headers/bodies, task quota, cache capacity, and slow SSE consumers.
The reference table lists field names, defaults, and failure behavior. See
[deployment](deployment.md) and [performance](../performance.md).
