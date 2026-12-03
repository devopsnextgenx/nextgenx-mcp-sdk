# Install the SDK

Use this page when creating a C++ MCP client or server that should build
against the installed cppmcp package. The supported integration boundary is a
CMake package config and imported targets. Source builds require CMake 3.24,
a C++20 compiler, OpenSSL 3 Crypto development files, and first-configure
network access for version-pinned FetchContent dependencies. The dependency
cache can be reused for a disconnected build with `CPPMCP_OFFLINE=ON`.

The smallest source installation is:

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
cmake --install build --prefix "$HOME/.local/cppmcp"
```

In another CMake project, add the install prefix to `CMAKE_PREFIX_PATH` or
choose it in `CMakePresets.json`, then call `find_package(cppmcp CONFIG
REQUIRED)`. Use the `cppmcp::server`, `cppmcp::client`, `cppmcp::core`,
`cppmcp::transport_stdio`, and `cppmcp::transport_http` imported targets that
the package exports. `scripts/build.sh` can build and package native Linux,
macOS, or Windows artifacts; it rejects cross-platform labels that do not
match the host toolchain.

The repository includes vcpkg and Conan packaging metadata. The generated
project's vcpkg manifest or Conan recipe is the preferred integration for
those managers; do not combine it with a second manually pinned cppmcp copy.
The development container installs the test and documentation toolchain but
is not a production base image. Review [packaging and integration](../guides/packaging.md)
for exact presets, package exports, and offline constraints. Use only a
trusted prefix and keep the SDK's header/library versions matched.
