# MCP specification compatibility matrix

Use this matrix when deciding whether a server or client should enable an MCP
revision. Entries describe repository behavior exercised by local tests or
gates, not broad compatibility with every external implementation. The SDK
version is currently pre-1.0; verify the exact package revision used by your
application and rerun its relevant tests after upgrading.

| Published revision | SDK behavior | Status and evidence |
|---|---|---|
| 2024-11-05 | Legacy initialization and session behavior; deprecated HTTP+SSE path remains available when enabled. | `verified` in local legacy transport and conformance tests; see `docs/LEGACY_SSE.md` and the Phase 8 gate record. |
| 2025-03-26 | Legacy session-oriented request layer remains available through dual-mode dispatch. | `verified` by version negotiation and compatibility tests recorded in phase evidence; external clients still require separate matrix entries. |
| 2025-06-18 | Legacy revision recognition and request handling retained by the compatibility path. | `verified` by the SDK's version and server compatibility tests. |
| 2025-11-25 | Tool, prompt, resource, completion, task, subscription, and authorization behaviors used by the legacy layer. | `verified` by focused tests and conformance fixtures; see `docs/CONFORMANCE.md` and `docs/TASKS.md`. |
| 2026-07-28 | Current stateless request metadata and `server/discover`; `ping` is removed for this revision. Legacy session behavior remains isolated. | `verified` by current request and lifecycle tests in the phase 9 gate; SDK schema lives under `schema/2026-07-28/`. |

This table does not claim that every optional requirement is fully implemented
or that the current draft behavior has been tested by an external client. The
final traceability record in `docs/acceptance/requirements.json` maps
individual RFC 2119 requirements to their evidence and records deferrals
separately. Sampling and roots are retained for older peers but deprecated in
the current revision. `ping` is retained only for old sessions; sending it to
a current stateless endpoint should not be used as a health check.

To reproduce the local claim, run `scripts/verify_all.sh` and inspect the
specific lifecycle, protocol-version, and transport tests listed in CTest.
`verified` in this table means local conformance evidence, not certification
by the MCP maintainers or universal interop. See the [client matrix](client-matrix.md)
for external products and exact run dates.
