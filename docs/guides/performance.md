# Measure performance

Use this guide when setting capacity or comparing a change with a baseline.
Run the same build configuration, hardware, request mix, concurrency, and
warm-up period for both runs. Record the SDK revision and compiler options.
Separate local in-memory dispatch from HTTP end-to-end measurements so
network, TLS, and proxy costs are not confused with handler costs.

The repository provides benchmark and load tooling for HTTP request paths,
plus fuzz and soak campaigns for reliability. Use a bounded test environment
and record p50, p95, and p99 latency, throughput, error rate, memory, CPU,
open connections, and SSE queue usage. Include task and authentication
workloads when those features are enabled. Do not use a single short run as
evidence for production capacity.

Keep concurrency within configured `ServerLimits`; deliberately test
overload and verify the service rejects work before memory growth becomes
unbounded. For SSE, include slow readers and disconnects. For OAuth, measure
cache misses and metadata/JWKS fetch behavior without pointing a load test at
a third-party authorization server.

`scripts/perf_smoke_http.py` is a smoke measurement, not a capacity
certification. Preserve environment details with results and avoid comparing
runs with different compiler, CPU, or sanitizer settings. See
[limits](operations/limits.md), [observability](operations/observability.md),
and the API reference.
