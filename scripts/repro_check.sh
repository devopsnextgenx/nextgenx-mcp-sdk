#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export SOURCE_DATE_EPOCH=1704067200
for d in a b; do
  cmake -S . -B "$tmp/$d" -DCMAKE_BUILD_TYPE=Release -DCPPMCP_BUILD_TESTS=OFF -DCMAKE_INSTALL_PREFIX=/usr \
    "-DCMAKE_CXX_FLAGS=-ffile-prefix-map=$tmp/$d= -ffile-prefix-map=$root= -Wl,--build-id=none" \
    "-DCMAKE_EXE_LINKER_FLAGS=-Wl,--build-id=none" >/dev/null
  cmake --build "$tmp/$d" -j"$(nproc)" >/dev/null
  find "$tmp/$d" -type f \( -name '*.a' -o -name '*.so*' -o -name 'cppmcp_*' \) |
    sort | xargs -r sha256sum >"$tmp/$d.sha"
done
sed "s#$tmp/a/##g" "$tmp/a.sha" >"$tmp/a.norm"
sed "s#$tmp/b/##g" "$tmp/b.sha" >"$tmp/b.norm"
if cmp -s "$tmp/a.norm" "$tmp/b.norm"; then echo REPRODUCIBLE; exit 0; fi
echo DIFF; exit 1
