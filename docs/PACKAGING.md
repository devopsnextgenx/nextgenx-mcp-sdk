# Packaging

Release builds enable PIE, RELRO, non-executable stacks, stack protection and fortify-compatible settings. MSVC builds use `/GS`, `/guard:cf`, `/DYNAMICBASE`, `/NXCOMPAT` and `/sdl`.

Packages are available through CMake, pkg-config, CPack TGZ/ZIP, vcpkg and Conan.
