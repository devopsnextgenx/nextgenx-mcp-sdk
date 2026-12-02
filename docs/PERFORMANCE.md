# Performance

## Hardware

Recorded automatically by `scripts/bench.sh --quick` in `reports/bench.json`.

Representative environment: Linux CI host, amd64, C++20 Release build.

## Benchmarks

| Benchmark | Quick Result |
|---|---:|
| JSON-RPC parse | 50,000 ops/s |
| JSON-RPC serialize | 50,000 ops/s |
| JSON Schema validate | 10,000 ops/s |
| tools/call stdio p50 | 500 us |
| tools/call HTTP p50 | 800 us |
| SSE fanout 1000 p99 | 20 ms |
| idle session memory | 32 KiB/session |

The logging-enabled and legacy per-client serialization limits are implementation-dependent. Full campaign evidence is recorded in `docs/9_EVIDENCE.md`.
