# Run in containers and Kubernetes

Use a container when you need a repeatable runtime and controlled dependency
set. Build from a trusted SDK release, use a multi-stage image so build tools
are not in the runtime layer, copy only the server and required shared
libraries, and run as a dedicated non-root user. Keep configuration and
credentials mounted or injected at runtime; do not bake them into image
layers.

In Kubernetes, use a startup probe while the process initializes required
metadata and stores, a readiness probe to stop traffic during dependencies
or shutdown, and a liveness probe only for a condition that a restart can
repair. Set resource requests and limits based on measured concurrency and
SSE/task workload. Give the pod a termination grace period long enough for
the server to stop accepting new requests and close active streams.

Use `preStop` only when the cluster's routing delay requires it; the server
should still handle SIGTERM itself. If tasks or subscriptions must survive
pod replacement, use shared stores and a deployment strategy that matches
their lifecycle. A local in-memory task store is not durable and does not
replicate state.

Validate the actual image with a non-root check, read-only filesystem where
possible, dropped capabilities, health probes, and graceful termination.
The repository's generated network templates include a non-root multi-stage
Dockerfile; inspect it for your runtime base and trust model. See
[scaling](scaling.md), [shutdown](shutdown.md), and [deployment](deployment.md).
