# Packaging

Release builds enable PIE, RELRO, non-executable stacks, stack protection and fortify-compatible settings. MSVC builds use `/GS`, `/guard:cf`, `/DYNAMICBASE`, `/NXCOMPAT` and `/sdl`.

Packages are available through CMake, pkg-config, CPack TGZ/ZIP, vcpkg and Conan.

## Documentation build environment

The development image pins the documentation toolchain so the API and site
builds are repeatable: Doxygen `1.9.8+ds-2.1build1`, Graphviz `2.42.4-3`,
MkDocs `1.6.1`, Material for MkDocs `9.6.14`, and pymdown-extensions `10.15`.
The Python packages are isolated in `/opt/docs-venv`; the image adds that
environment to `PATH`. The site uses Material and the pymdown extensions
bundled with the pinned extension package (for admonitions, tabs, superfences,
and syntax highlighting).

Rebuild the development image from the repository root:

```sh
timeout 1800 docker build --tag cppmcp-dev:ubuntu25.04 ./docker </dev/null
```

Confirm the versions in that image with:

```sh
docker run --rm cppmcp-dev:ubuntu25.04 sh -c 'doxygen --version; dot -V; mkdocs --version; python -m pip show mkdocs-material pymdown-extensions'
```

The documented versions match the package set available from Ubuntu 25.04
(`plucky`) at the time this toolchain was pinned. Recheck the apt package
versions before changing the base image; exact apt pins intentionally fail
closed if that repository no longer serves them.
