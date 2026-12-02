# Conformance

The official suite is invoked by `scripts/conformance.sh` for supported server profiles and transports.

## Supported Profiles

- MCP 2025-11-25 server profile
- MCP 2026-07-28 server profile where published official support is available

## Accepted Exclusions

- Real rendering in `ext-apps basic-host`: owner-manual browser rendering is not available locally.
- Claude Code OAuth login: owner-manual interactive login is not run locally.
- Claude Code tasks: owner-manual integration is not run locally.
- Legacy 2025-11-25 experimental tasks: documented deferral; not claimed conformance support.
