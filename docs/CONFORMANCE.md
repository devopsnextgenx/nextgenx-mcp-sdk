# Conformance

## Exact Official Command

The documented command is:

```bash
npx @modelcontextprotocol/conformance
```

Set `CONFORMANCE_CMD` to the exact command above (or to a version-pinned official package invocation) when running the conformance gate.

The official suite is invoked by `scripts/conformance.sh` for supported server profiles and transports.

## Supported Profiles

- MCP 2025-11-25 server profile
- MCP 2026-07-28 server profile where published official support is available

## Accepted Exclusions

- Real rendering in `ext-apps basic-host`: owner-manual browser rendering is not available locally.
- Claude Code OAuth login: owner-manual interactive login is not run locally.
- Claude Code tasks: owner-manual integration is not run locally.
- Legacy 2025-11-25 experimental tasks: documented deferral; not claimed conformance support.

## Root-Cause Recording

Any official conformance failure must record the scenario, root cause, affected
transport/profile, fix or exclusion reason, and the re-run command. The local
Phase 9 wrapper does not claim a pass unless the official command is available
and every supported scenario passes or is accepted as documented above.
