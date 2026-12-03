# Releasing

1. Update the version in `CMakeLists.txt`, changelog and package manifests.
2. Run `scripts/verify_all.sh --sanitizers`.
3. Run `scripts/verify_9.sh --slice 3 --sanitizers --interop`.
4. Run ABI comparison and review `reports/sbom.spdx.json`.
5. Create and push a tag.
6. The release workflow builds artifacts, generates checksums and SBOM, and signs with keyless cosign.
7. Publish draft release notes and verify installed packages.
