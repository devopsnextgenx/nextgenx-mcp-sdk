---
name: cppmcp-sdk
description: Set up, configure and scaffold C++ projects that build MCP (Model Context Protocol) servers and clients with the self-contained cppmcp SDK. Covers CMake, vcpkg or Conan integration, stdio and HTTP/SSE servers, tools, prompts, resources, OAuth, MCP Apps, tasks, client programs, building, smoke testing, and registering the result with Claude Code, Claude Desktop or the MCP Inspector. Use this whenever the user wants to create, extend or debug an MCP server or client in C++, mentions cppmcp or the old cpp-mcp-sdk, asks how to add the SDK to a CMake project, or needs a local stdio or remote Streamable HTTP/SSE MCP server written in C++, even if they never name the SDK.
---

# Building MCP servers and clients with the cppmcp SDK

cppmcp is a self-contained C++20 implementation of the Model Context Protocol. It targets the current spec (revision 2026-07-28, stateless) and keeps compatibility with the older session-based revisions, so one set of handlers serves old and new clients over stdio, Streamable HTTP and the deprecated HTTP+SSE transport.

This skill gets a user from "I want an MCP server in C++" to a building, tested, registered project. Follow the steps in order, and stop to ask only when a choice changes the project shape.

## 0. Ground rules

- **Never guess the API.** Signatures change between SDK versions and this skill cannot list them all. Read the real headers (`include/cppmcp/`), the examples (`examples/`), and the docs (`docs/`) of the SDK checkout or install the user has. If `references/` exists beside this file, read the matching file there before writing code.
- **Prefer copying over inventing.** The generator (`cppmcp-new`) and `templates/` are tested against the SDK; hand-written scaffolding is the fallback.
- **Do not change the SDK** to make a project compile. If something is missing, say so and show the evidence.
- Run every command non-interactively and with a timeout; stop servers you start.

## 1. Locate the SDK

Run these and use the results; do not assume paths.

```bash
# A source checkout (look for the headers and the build script)
ls include/cppmcp examples docs 2>/dev/null
git rev-parse --show-toplevel 2>/dev/null
# An installed package (CMake config file)
find /usr /opt "$HOME" -maxdepth 7 -name 'cppmcp-config.cmake' 2>/dev/null | head
# The generator, if the SDK was installed
command -v cppmcp-new || find /usr /opt "$HOME" -maxdepth 7 -name 'cppmcp-new*' 2>/dev/null | head
```

Record `SDK_SRC` (checkout) and/or `SDK_PREFIX` (install prefix, the directory containing `lib/cmake/cppmcp`). If neither exists, go to step 3.

## 2. Pick the project shape

Ask at most one question if the request is ambiguous. Map the answer to a template:

| User wants | Template | Notes |
| --- | --- | --- |
| A local tool server for Claude Code or Claude Desktop | `server-stdio` | Simplest; no network, no auth |
| A remote or shared server | `server-http` | Streamable HTTP; add TLS or a reverse proxy |
| A remote server with login and scopes | `server-http-oauth` | OAuth 2.1 resource server, per-tool scopes |
| A server that also ships interactive UIs | `server-apps` | MCP Apps (`ui://` resources, tool linkage) |
| A program that calls MCP servers | `client` | Negotiates eras, handles input requests and tasks |
| Everything (reference layout) | `server-full` | Prompts, resources, tasks, sampling, apps |

Combine features by starting from the closest template and following the matching guide under `docs/guides/`.

## 3. Get the SDK built and installed

Skip this if step 1 found an install.

```bash
# From a source checkout. Read the script help first; do not guess flags.
./build.sh --help
# Or plain CMake (options are listed in docs/reference/cmake-options.md)
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
ctest --test-dir build --output-on-failure
cmake --install build --prefix "$HOME/.local/cppmcp"
```

Useful options (confirm with the SDK's CMake files): `CPPMCP_WITH_TLS` (HTTPS, needs OpenSSL 3), `CPPMCP_BUILD_SHARED`, `CPPMCP_ENABLE_LEGACY_SSE_TRANSPORT`, `CPPMCP_STRICT_WARNINGS`. The SDK downloads its pinned dependencies (nlohmann/json, Asio, llhttp, RE2, jsoncons) at configure time; offline builds need them in the CMake FetchContent cache. If the user has a dev container, the SDK's `docker/Dockerfile` builds one with everything installed.

Verify the install before using it:

```bash
scripts/verify_install.sh build        # in the SDK checkout; builds and runs a consumer project
```

Package managers: a vcpkg port (`ports/cppmcp`) and a Conan recipe (`conanfile.py`) ship in the SDK repository; both produce the same CMake package.

## 4. Scaffold the project

Preferred, with the generator:

```bash
cppmcp-new --list
cppmcp-new --template server-stdio --name my-server --dir ./my-server
# Package-manager variants: --package-manager cmake | vcpkg | conan
```

If the generator is not installed, copy the closest directory from the SDK's `templates/` (or `examples/`) and rename it. Whatever the route, the result must have: `CMakeLists.txt`, `CMakePresets.json`, `src/main.cpp`, a unit test that uses the in-memory transport, a `README.md`, `.gitignore`, and a `Dockerfile` for HTTP servers.

The CMake side is always a `find_package` plus linking the feature targets:

```cmake
cmake_minimum_required(VERSION 3.24)
project(my_server LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(cppmcp CONFIG REQUIRED)          # pass -DCMAKE_PREFIX_PATH=<SDK_PREFIX>
add_executable(my_server src/main.cpp)
target_link_libraries(my_server PRIVATE cppmcp::server cppmcp::transport_stdio)
```

Feature to target mapping as designed (confirm the exact names with `grep -h "add_library\|ALIAS" <SDK_PREFIX>/lib/cmake/cppmcp/*.cmake`): server core `cppmcp::server`; stdio `cppmcp::transport_stdio`; HTTP, SSE and TLS `cppmcp::transport_http`; client `cppmcp::client`; OAuth and token stores `cppmcp::auth`; Apps host bridge `cppmcp::apps_host`. Configure with `-DCMAKE_PREFIX_PATH="$SDK_PREFIX"` (or the vcpkg/Conan toolchain file).

## 5. Write the server

Start from the template's `main.cpp` and the matching guide, then add features one at a time, building after each:

- **Tools**: name, description, an input schema with `required` fields (validated for you; bad arguments come back as tool errors the model can fix), optional output schema and structured output, optional progress and logging.
- **Prompts and resources**: static resources, URI templates (RFC 6570), completion providers, file-backed resources through the sandboxed provider.
- **Long-running work**: the tasks extension (the server decides per call; clients poll).
- **Asking the user or the host's model**: elicitation, sampling and roots arrive through the same continuation mechanism, so handlers read like straight-line code.
- **Auth** (HTTP only): configure the issuer, canonical resource URI and supported scopes, then attach scopes to tools, prompts and resources. The SDK serves Protected Resource Metadata, challenges, and verifies JWTs or introspected tokens. Handlers read the caller from the auth context and never see the raw token.
- **MCP Apps**: register a `ui://` HTML resource, link tools to it, and always return a useful text result for hosts that do not render UIs.

Rules that prevent the usual bugs:

1. **stdio servers must keep stdout clean.** Only protocol messages go to stdout; log to stderr.
2. Return typed results from handlers; do not hand-build protocol JSON.
3. Keep handlers stateless, or put state in a store that all instances share (request-state keys, task stores, JWKS caches are per process by default).
4. Every limit (sizes, counts, timeouts) has a default in `ServerLimits`; raise limits deliberately.

## 6. Build, test, smoke

```bash
cmake -S . -B build -DCMAKE_PREFIX_PATH="$SDK_PREFIX" -DCMAKE_BUILD_TYPE=Debug
cmake --build build -j && ctest --test-dir build --output-on-failure
```

Smoke test a stdio server (one modern-era request; the server answers on stdout):

```bash
printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientInfo":{"name":"smoke","version":"0"},"io.modelcontextprotocol/clientCapabilities":{}}}}' \
  | timeout 10 ./build/my_server | head -n1 | jq .
```

Smoke test an HTTP server (the request needs the version, method and, for calls, name headers; the body must agree with them):

```bash
./build/my_server --port 8080 &  SRV=$!
curl -s http://127.0.0.1:8080/mcp \
  -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' \
  -H 'MCP-Protocol-Version: 2026-07-28' -H 'Mcp-Method: tools/list' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientInfo":{"name":"smoke","version":"0"},"io.modelcontextprotocol/clientCapabilities":{}}}}' | jq .
kill $SRV
```

Also run the project's own tests (they use the in-memory transport, so no sockets), and the MCP Inspector against the real binary: `npx @modelcontextprotocol/inspector`.

## 7. Register with a host

```bash
# Claude Code: stdio server (use an absolute path)
claude mcp add my-server -- /abs/path/to/my_server
# Claude Code: HTTP server
claude mcp add --transport http my-server http://127.0.0.1:8080/mcp
claude mcp list        # `add` only stores the entry; `list` shows whether it connects
```

Claude Desktop (`claude_desktop_config.json`, absolute `command` path, restart the app):

```json
{ "mcpServers": { "my-server": { "command": "/abs/path/to/my_server", "args": [] } } }
```

Remote servers for Claude Desktop need public HTTPS (a connector) or a local bridge. Many clients still speak the older session-based protocol; run the HTTP server in dual mode (the default) so both work.

## 8. Before calling it production-ready

- Bind to loopback unless TLS or a trusted reverse proxy is in front; never disable certificate checks.
- Remote servers need authentication. Use JWT verification against your authorization server; never accept tokens issued for another audience, and never forward a received token to an upstream API (use token exchange).
- Give every instance the same request-state keys, loaded from an environment variable or key file, never a command-line argument.
- Do not ship testing flags (insecure-HTTP issuers, static dev tokens) in production configs.
- Check shutdown (SIGTERM drains streams and tasks), set limits for your hardware, and run the project's tests under ASan/UBSan and TSan before release.

## 9. Troubleshooting

| Symptom | Likely cause and fix |
| --- | --- |
| `-32020` HeaderMismatch | The `Mcp-Method`, `Mcp-Name` or protocol-version header disagrees with the JSON body, or a legacy client sent a version header with no modern metadata. Use dual mode; fix header/body agreement |
| `-32021` MissingRequiredClientCapability | The tool needs elicitation, sampling, roots or tasks and the client did not declare it |
| `-32022` UnsupportedProtocolVersion | The client asked for a revision the server was not built for; check `server/discover` |
| `-32601` on `ping` or `tasks/list` | Removed in the 2026-07-28 revision; `ping` exists only for older sessions |
| 401 with `resource_metadata` | Expected for unauthenticated calls; clients follow it to the authorization server |
| 403 `insufficient_scope` | The token lacks a scope listed in the challenge; the client should re-authorize with the union of scopes |
| 404 on a legacy session id | Session expired, or a different principal used it |
| Server works in Inspector but not in a host | stdout pollution (stdio), a relative `command` path, or a transport/era mismatch |
| `claude mcp add` succeeded but tools are missing | `add` only stores configuration; run `claude mcp list` and check the server's stderr |