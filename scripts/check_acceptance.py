#!/usr/bin/env python3
"""scripts/check_acceptance.py: validates the machine-readable acceptance matrix (gate-owned; do not edit).

Usage: check_acceptance.py [--root DIR] [--requirements PATH] [--matrix PATH]
                           [--ctest-list FILE] [--min-total N] [--must-ratio R]

Requirements file (JSON): docs/acceptance/requirements.json
{
  "version": "1", "spec_revision": "2026-07-28",
  "requirements": [
    {"id": "R-ORIG-TOOLS", "source": "original", "text": "...", "status": "implemented",
     "evidence": [{"type": "gate", "ref": "verify_4.sh"}, {"type": "doc", "ref": "docs/guides/server/tools.md"}]},
    {"id": "S-AUTH-014", "source": "spec:basic/authorization", "level": "MUST", "text": "...",
     "status": "deferred", "reason": "why", "evidence": []},
    {"id": "M-CLAUDE-OAUTH", "source": "owner", "text": "...", "status": "owner-manual",
     "reason": "needs a human and a browser", "how_to_verify": "claude mcp add ...; /mcp; ...", "evidence": []}
  ]
}
status: implemented | deferred | owner-manual | not-applicable
evidence types: file (path exists) | doc (non-trivial file) | gate (scripts/<ref> exists)
                | gate-check ("verify_N.sh::substring" must occur in that script) | test (regex must match a ctest name)
"""
import argparse, json, os, re, sys

ORIGINAL = ["R-ORIG-TOOLS", "R-ORIG-APP-TOOLS", "R-ORIG-PROMPTS", "R-ORIG-RESOURCES", "R-ORIG-PING", "R-ORIG-AUTH",
            "R-ORIG-NOEXT", "R-ORIG-SPEC-LATEST", "R-ORIG-SSE", "R-ORIG-STDIO", "R-ORIG-DOCS", "R-ORIG-SKILL"]
STATUSES = {"implemented", "deferred", "owner-manual", "not-applicable"}
LEVELS = {"MUST", "MUST NOT", "SHOULD", "SHOULD NOT", "MAY", "INFO"}
ETYPES = {"file", "doc", "gate", "gate-check", "test"}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=".")
    ap.add_argument("--requirements", default="docs/acceptance/requirements.json")
    ap.add_argument("--matrix", default="docs/ACCEPTANCE_MATRIX.md")
    ap.add_argument("--ctest-list", default=None)
    ap.add_argument("--min-total", type=int, default=150)
    ap.add_argument("--must-ratio", type=float, default=0.95)
    a = ap.parse_args()
    root = a.root
    errors, warnings = [], []
    err = errors.append

    path = os.path.join(root, a.requirements)
    try:
        data = json.load(open(path, encoding="utf-8"))
    except Exception as e:
        print(f"FAIL: cannot load {a.requirements}: {e}")
        return 1
    reqs = data.get("requirements")
    if not isinstance(reqs, list):
        print("FAIL: 'requirements' must be a list")
        return 1
    for k in ("version", "spec_revision"):
        if not data.get(k):
            err(f"missing top-level '{k}'")

    ctest_names = None
    if a.ctest_list:
        ctest_names = [m.group(1) for line in open(a.ctest_list, encoding="utf-8", errors="replace")
                       for m in [re.search(r"Test\s+#\d+:\s+(\S+)", line)] if m]
        if not ctest_names:
            err("ctest list contained no tests")

    seen, by_id = set(), {}
    for r in reqs:
        rid = r.get("id", "")
        if not re.match(r"^[A-Z]-[A-Z0-9-]+$", rid):
            err(f"bad id '{rid}'"); continue
        if rid in seen:
            err(f"duplicate id {rid}"); continue
        seen.add(rid); by_id[rid] = r
        if len(r.get("text", "")) < 10:
            err(f"{rid}: text too short")
        if not r.get("source"):
            err(f"{rid}: missing source")
        st = r.get("status")
        if st not in STATUSES:
            err(f"{rid}: invalid status '{st}'"); continue
        if str(r.get("source", "")).startswith("spec:") and r.get("level") not in LEVELS:
            err(f"{rid}: spec requirements need a level in {sorted(LEVELS)}")
        ev = r.get("evidence", [])
        if st == "implemented" and not ev:
            err(f"{rid}: implemented without evidence")
        if st in ("deferred", "not-applicable", "owner-manual") and len(r.get("reason", "")) < 15:
            err(f"{rid}: {st} needs a 'reason' (>= 15 chars)")
        if st == "owner-manual" and len(r.get("how_to_verify", "")) < 15:
            err(f"{rid}: owner-manual needs 'how_to_verify' (>= 15 chars)")
        for e in ev:
            t, ref = e.get("type"), e.get("ref", "")
            if t not in ETYPES or not ref:
                err(f"{rid}: malformed evidence {e}"); continue
            if t == "file" and not os.path.exists(os.path.join(root, ref)):
                err(f"{rid}: evidence file missing: {ref}")
            elif t == "doc":
                p = os.path.join(root, ref)
                if not os.path.isfile(p) or os.path.getsize(p) < 200:
                    err(f"{rid}: evidence doc missing or trivial: {ref}")
            elif t == "gate" and not os.path.isfile(os.path.join(root, "scripts", ref)):
                err(f"{rid}: gate script missing: scripts/{ref}")
            elif t == "gate-check":
                if "::" not in ref:
                    err(f"{rid}: gate-check must be 'script::substring': {ref}")
                else:
                    script, sub = ref.split("::", 1)
                    p = os.path.join(root, "scripts", script)
                    if not os.path.isfile(p) or sub not in open(p, encoding="utf-8", errors="replace").read():
                        err(f"{rid}: gate-check text not found in scripts/{script}: '{sub}'")
            elif t == "test":
                if ctest_names is None:
                    warnings.append(f"{rid}: test evidence '{ref}' not verified (no --ctest-list)")
                else:
                    try:
                        if not any(re.search(ref, n) for n in ctest_names):
                            err(f"{rid}: no ctest name matches '{ref}'")
                    except re.error as ex:
                        err(f"{rid}: bad test regex '{ref}': {ex}")

    # original user requirements: all present, implemented, rich evidence
    for oid in ORIGINAL:
        r = by_id.get(oid)
        if not r:
            err(f"required original requirement missing: {oid}"); continue
        if r.get("status") != "implemented":
            err(f"{oid}: must be implemented (is {r.get('status')})")
        ev = r.get("evidence", [])
        if len(ev) < 3:
            err(f"{oid}: needs >= 3 evidence entries (has {len(ev)})")
        types = {e.get("type") for e in ev}
        if not (types & {"gate", "gate-check"}):
            err(f"{oid}: needs gate or gate-check evidence")
        if "doc" not in types:
            err(f"{oid}: needs doc evidence")

    total = len(by_id)
    if total < a.min_total:
        err(f"only {total} requirements (need >= {a.min_total})")
    musts = [r for r in by_id.values() if r.get("level") in ("MUST", "MUST NOT") and r.get("status") != "not-applicable"]
    impl = [r for r in musts if r.get("status") == "implemented"]
    ratio = (len(impl) / len(musts)) if musts else 0.0
    if musts and ratio < a.must_ratio:
        err(f"MUST coverage {ratio:.1%} < {a.must_ratio:.0%} ({len(impl)}/{len(musts)})")
    if not musts:
        err("no MUST-level spec requirements recorded")

    mp = os.path.join(root, a.matrix)
    if not os.path.isfile(mp):
        err(f"missing {a.matrix}")
    else:
        text = open(mp, encoding="utf-8", errors="replace").read()
        absent = [i for i in by_id if i not in text]
        if absent:
            err(f"{a.matrix} does not mention {len(absent)} requirement ids (first: {absent[:3]})")

    counts = {s: sum(1 for r in by_id.values() if r.get("status") == s) for s in STATUSES}
    print(f"requirements={total} MUST={len(musts)} MUST_implemented={len(impl)} ({ratio:.1%}) {counts}")
    for w in warnings:
        print("WARN:", w)
    for e in errors:
        print("FAIL:", e)
    print("OK" if not errors else f"FAILED ({len(errors)} errors)")
    return 0 if not errors else 1


if __name__ == "__main__":
    sys.exit(main())