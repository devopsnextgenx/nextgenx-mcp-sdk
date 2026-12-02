# ABI Policy

Cppmcp follows Semantic Versioning. The major version is the ABI compatibility boundary for stable public symbols.

- Major version changes may break ABI.
- Minor releases add compatible API and ABI.
- Patch releases contain fixes and make no intended ABI changes.
- Public headers marked stable use `CPPMCP_API`; third-party types remain implementation dependencies.
- `nlohmann::json` appears in public signatures and is therefore ABI-sensitive. Consumers must use the same JSON library ABI and pinned SDK version.
- Deprecations remain source- and ABI-compatible for at least one minor release series, then require a major release.

The `abidw`/`abidiff` scripts compare shared-library interfaces against a committed or tagged baseline. Pre-1.0 releases use strict pre-1.0 compatibility until 1.0.
