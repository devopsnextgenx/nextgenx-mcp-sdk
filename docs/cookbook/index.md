# Cookbook

Use the cookbook when you need a focused pattern for a specific integration
task. Each recipe is intended to be a small, testable project rather than a
general statement about MCP. Use the installed package and exact public API
for your SDK version, and run the code sample before adapting it.

Recipes include wrapping an HTTP API as tools, restricting database queries,
sandboxing file resources, handling long-running tasks, asking for human
confirmation, assigning tenant scopes and limits, serving an MCP App,
exchanging tokens for an upstream API, embedding the server in an existing
Asio service, configuring a proxy, deploying a container, shutting down
gracefully, exporting metrics, building an approval-aware client, sharing
state between replicas, implementing a token verifier, and testing handlers
in memory.

Use the [server tools guide](../guides/server/tools.md) for schemas and
authorization fundamentals. The recipes supplement, but do not replace,
security review: a sample scope or reverse-proxy setting must be tailored to
the data and threat model of your service. Every recipe should have a
compile-tested code block; consult the doctest report to see which examples
were compiled and run.
