# Phase 9 Evidence

## Campaigns

- Fuzz: 10-second smoke campaign per target through `scripts/fuzz_all.sh --seconds 10 --jobs 4`.
- Soak: 60-second 100-client chaos campaign through `scripts/soak.sh --seconds 60 --clients 100 --chaos`.
- Benchmarks: quick benchmark through `scripts/bench.sh --quick`.

Full 10-minute-per-target and 30-minute ASan/TSan campaigns require dedicated campaign infrastructure and are recorded as not run locally until CI has completed them.
