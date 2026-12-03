# Package and integrate

Use this guide when distributing cppmcp to an application team or packaging
it for a build system. CMake exports the `cppmcp` package config and
namespaced targets; use `find_package(cppmcp CONFIG REQUIRED)` and link only
the targets needed by the consumer. Keep headers, CMake files, and libraries
from one SDK version together. The project also carries vcpkg and Conan
metadata and emits CPack packages and an SPDX SBOM.

The developer container pins this docs toolchain:

| Tool | Version |
|---|---:|
| Doxygen | 1.9.8 |
| Graphviz | 2.42.4 |
| MkDocs | 1.6.1 |
| Material for MkDocs | 9.6.14 |
| pymdown-extensions | 10.15 |

Build a local package with the repository's CMake install or package presets.
For a disconnected build, configure the complete pinned FetchContent cache
before enabling offline mode; offline configuration does not silently fetch
missing packages. Review the SPDX report and third-party license inventory
before redistribution. Follow `docs/ABI_POLICY.md` when choosing an upgrade
and preserve the existing public ABI policy.

The generated project uses CMake presets and can emit a vcpkg manifest or
Conan recipe instead of a manually managed prefix. Do not copy an absolute SDK
checkout path into a distributed project. See [install](../getting-started/install.md),
[CMake options](../reference/cmake-options.md), and
[release instructions](https://github.com/devopsnextgenx/nextgenx-mcp-sdk/blob/main/RELEASING.md).
