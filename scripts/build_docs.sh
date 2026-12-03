#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
for tool in doxygen mkdocs python3; do
  command -v "$tool" >/dev/null 2>&1 || { echo "missing documentation tool: $tool" >&2; exit 2; }
done
mkdir -p reports
rm -rf reports/doxygen site
: > reports/doxygen-warnings.txt
doxygen Doxyfile
if [[ -s reports/doxygen-warnings.txt ]]; then
  echo "Doxygen emitted warnings (see reports/doxygen-warnings.txt)" >&2
  exit 1
fi
python3 - <<'PY'
import json
import pathlib
import xml.etree.ElementTree as ET

root = pathlib.Path("reports/doxygen/xml")
total = documented = 0
groups = {"core": ["/core/"], "server": ["/server/"], "client": ["/client/"],
          "transports": ["/transport/"], "auth": ["/auth/"], "apps": ["/apps/"],
          "tasks": ["/tasks/"]}
by_module = {name: {"documented": 0, "total": 0} for name in groups}
for path in root.glob("*.xml"):
    tree = ET.parse(path)
    for member in tree.findall(".//memberdef"):
        if member.get("prot") != "public" or member.get("kind") == "friend":
            continue
        location = member.find("location")
        filename = location.get("file", "") if location is not None else ""
        if not filename.startswith("cppmcp/"):
            continue
        kind = member.get("kind", "")
        if kind not in {"function", "variable", "typedef", "enum", "enumvalue",
                        "property", "friend", "define"}:
            continue
        total += 1
        brief = member.find("briefdescription")
        has_brief = bool(brief is not None and "".join("".join(brief.itertext()).split()))
        documented += int(has_brief)
        for module, needles in groups.items():
            if any(needle in filename for needle in needles):
                by_module[module]["total"] += 1
                by_module[module]["documented"] += int(has_brief)
                break
result = {
    "documented": documented,
    "total": total,
    "coverage": round(100.0 * documented / total, 2) if total else 0.0,
    "by_module": by_module,
}
pathlib.Path("reports/doc-coverage.json").write_text(
    json.dumps(result, indent=2) + "\n", encoding="utf-8"
)
print(f"API symbol documentation coverage: {documented}/{total} "
      f"({result['coverage']:.2f}%)")
PY
mkdocs build --strict
mkdir -p site/api
cp -a reports/doxygen/html/. site/api/
test -s site/index.html
