# Tutorials

Use these standalone projects when you want to exercise one SDK capability
end to end. Each tutorial uses `find_package(cppmcp CONFIG REQUIRED)` against
an installed package, has its own CMake project and expected output, and is
built by `tutorials/run_all.sh`. Start at t01 for a stdio server, then choose
the transport and feature tutorial closest to your application.

| Tutorial | Subject |
|---|---|
| t01 | stdio calculator and notes server |
| t02 | HTTP server with prompts, resources, and templates |
| t03 | OAuth-protected server with scopes |
| t04 | MCP App chart server and host demo |
| t05 | Client agent loop with elicitation |
| t06 | Long-running task tool |
| t07 | Client sampling handler with mandatory approval |

Do not treat the expected output as a cross-platform guarantee; exact
diagnostic text can vary. The runner compares stable application output and
cleans up child processes. For interactive, external host behavior, use the
owner-manual checklist in the final report. See
[installation](../getting-started/install.md), [testing](../guides/testing.md),
and the tutorial source tree.
