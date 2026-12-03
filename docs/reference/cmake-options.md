# CMake options

Use this page when configuring an SDK build or consumer project. The
reference is generated from the repository's real CMake option declarations
and cache values. Confirm the option is available in the exact SDK revision
you build; do not copy private cache entries into a consumer configuration.

Options control shared/static library builds, tests, examples, TLS, legacy
protocol support, legacy SSE, strict warnings, hardening, fuzz targets, and
offline dependency resolution. TLS is enabled only when the OpenSSL 3
development dependency is found and `CPPMCP_WITH_TLS` is selected.
`CPPMCP_OFFLINE` disables fetching missing dependencies; it does not provide
them automatically. At least one of shared or static libraries must be
enabled.

Generate or verify the exact option table with:

```bash
scripts/gen_cmake_options.sh
scripts/gen_cmake_options.sh --check
```

The CMake package exports namespaced targets for core, server, client, auth,
stdio and HTTP components. Consumers should link targets rather than depend
on internal source paths. Review [installation](../getting-started/install.md),
[packaging](../guides/packaging.md), and the root `CMakeLists.txt` when
upgrading an integration.
