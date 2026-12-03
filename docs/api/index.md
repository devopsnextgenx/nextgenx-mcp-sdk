# API reference

Use the generated API reference when you need exact declarations, types, and
member signatures from the installed cppmcp public headers. The reference is
built with Doxygen from `include/cppmcp/`; it is copied to `site/api/` after
the MkDocs site is generated. This landing page is included in the site
navigation so the API reference can be reached from the documentation home.

The public API is grouped by core protocol types, server features, client
operations, transports, authorization, Apps integration, and task handling.
For behavior and ownership, read the matching guide as well as the declaration.
Do not infer a thread-safety guarantee from a `const` member or from a test
that used one thread. Review the class documentation for synchronization and
lifetime requirements before sharing an object across threads.

When browsing the built site, open the Doxygen entry at `api/index.html`.
Regenerate it with `scripts/build_docs.sh`; that command writes
`reports/doxygen-warnings.txt` and `reports/doc-coverage.json`. A clean
build must have no Doxygen warnings and the required coverage threshold.
Use [installation](../getting-started/install.md) and
[packaging](../guides/packaging.md) to ensure your consumer compiles against
the same SDK version.
