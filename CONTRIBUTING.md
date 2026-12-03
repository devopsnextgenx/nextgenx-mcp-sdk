# Contributing

## Build and test

Use CMake 3.24 or newer and a C++20 compiler. The first configure may fetch
version-pinned dependencies; for offline builds, use the existing FetchContent
cache and configure with `-DCPPMCP_OFFLINE=ON`.

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

Run the narrowest relevant phase gate for changes that affect protocol
behavior. For documentation changes, run `scripts/build_docs.sh` and
`scripts/doctest.py`; for release-impacting changes, run
`scripts/verify_all.sh` before requesting review.

## Changes and pull requests

Keep changes focused, include regression coverage for behavior changes, and
update directly related documentation. Do not claim interop or platform
behavior that was not run; record manual checks separately. Pull requests
should describe the user-visible change, test commands and results, and any
known compatibility or security impact. Do not commit generated build
directories, credentials, private keys, or local test data.

## Dependencies and security

Dependencies are pinned and tracked in the package metadata and SBOM. Discuss
new dependencies before adding them. Report vulnerabilities privately using
the contact method in [SECURITY.md](SECURITY.md).
