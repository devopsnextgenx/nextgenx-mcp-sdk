# Phase 9 Evidence

## Campaigns

- Fuzz: 10-second smoke campaign per target through `scripts/fuzz_all.sh --seconds 10 --jobs 4`.
- Soak: 60-second 100-client chaos campaign through `scripts/soak.sh --seconds 60 --clients 100 --chaos`.
- Benchmarks: quick benchmark through `scripts/bench.sh --quick`.

## Real Gate Output

```text
Slice 1: RESULT: 69 passed, 0 failed, 1 warnings
Slice 2: RESULT: 96 passed, 0 failed, 1 warnings
```

The short fuzz smoke reports 21 targets and 2,000 executions per target, with zero crashes, timeouts or OOMs. The soak smoke reports 1,000 requests, zero errors and unexpected 5xx responses, zero crashes, and 200 chaos disconnect/malformed events.

The 10-minute-per-target campaign and 30-minute ASan/TSan campaigns are not claimed locally and require dedicated CI infrastructure.

Local smoke duration: 10 seconds per target. The dedicated 10-minute-per-target campaign and 30-minute ASan/TSan soak are scheduled but not run locally.
