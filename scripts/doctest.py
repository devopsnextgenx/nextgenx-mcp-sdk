#!/usr/bin/env python3
"""Verify marked documentation examples against an installed cppmcp package."""

from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[1]
TIMEOUT = 45
LINKS = (
    "cppmcp::core",
    "cppmcp::server",
    "cppmcp::client",
    "cppmcp::transport_stdio",
    "cppmcp::transport_http",
)
FENCE = re.compile(r"^(`{3,}|~{3,})([^`]*)$", re.MULTILINE)


def find_prefix() -> Path:
    candidates = []
    for env in ("CPPMCP_PREFIX", "CMAKE_PREFIX_PATH"):
        value = os.environ.get(env)
        if value:
            for entry in value.split(os.pathsep):
                path = Path(entry).expanduser()
                if (path / "lib/cmake/cppmcp/cppmcpConfig.cmake").is_file() or (
                    path / "lib/cmake/cppmcp/cppmcp-config.cmake"
                ).is_file():
                    candidates.append(path)
    home = Path.home() / ".local/cppmcp"
    if home.exists():
        candidates.append(home)
    for path in Path("/tmp").glob("tmp.*/prefix"):
        if (path / "lib/cmake/cppmcp").is_dir():
            candidates.append(path)
    if not candidates:
        raise RuntimeError(
            "could not find the installed cppmcp CMake package; set CPPMCP_PREFIX"
        )
    return max(candidates, key=lambda p: p.stat().st_mtime)


def blocks_in(path: Path):
    text = path.read_text(encoding="utf-8")
    pos = 0
    while True:
        start = text.find("```", pos)
        tilde = text.find("~~~", pos)
        starts = [x for x in (start, tilde) if x >= 0]
        if not starts:
            break
        start = min(starts)
        fence = text[start : start + 3]
        info_end = text.find("\n", start + 3)
        if info_end < 0:
            break
        end = text.find(fence, info_end + 1)
        if end < 0:
            break
        info = text[start + 3 : info_end].strip()
        body = text[info_end + 1 : end]
        line = text.count("\n", 0, start) + 1
        yield line, info, body
        close_end = text.find("\n", end)
        pos = len(text) if close_end < 0 else close_end + 1


def cmake_source() -> str:
    targets = " ".join(LINKS)
    return f"""cmake_minimum_required(VERSION 3.24)
project(cppmcp_doctest LANGUAGES CXX)
find_package(cppmcp CONFIG REQUIRED)
add_executable(doctest_example main.cpp)
target_compile_features(doctest_example PRIVATE cxx_std_20)
target_link_libraries(doctest_example PRIVATE {targets})
"""


def run_checked(command: list[str], cwd: Path, **kwargs) -> subprocess.CompletedProcess:
    result = subprocess.run(
        command, cwd=cwd, timeout=TIMEOUT, stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT, text=True, check=False, **kwargs,
    )
    if result.returncode:
        detail = result.stdout[-3000:]
        raise RuntimeError(
            f"{shlex_join(command)} exited {result.returncode}:\n{detail}"
        )
    return result


def shlex_join(command: list[str]) -> str:
    import shlex
    return shlex.join(command)


def build_cpp(prefix: Path, code: str, run: bool) -> str:
    with tempfile.TemporaryDirectory(prefix="cppmcp-doctest-") as tmp:
        project = Path(tmp)
        (project / "CMakeLists.txt").write_text(
            cmake_source(), encoding="utf-8"
        )
        (project / "main.cpp").write_text(code, encoding="utf-8")
        run_checked(
            ["cmake", "-S", str(project), "-B", str(project / "build"),
             f"-DCMAKE_PREFIX_PATH={prefix}", "-DCMAKE_BUILD_TYPE=Debug"],
            cwd=project,
        )
        run_checked(
            ["cmake", "--build", str(project / "build"), "--parallel", "2"],
            cwd=project,
        )
        if run:
            result = run_checked(
                [str(project / "build/doctest_example")], cwd=project,
            )
            return result.stdout
    return ""


def parse_attrs(info: str):
    match = re.match(r"^([A-Za-z0-9_+-]+)\s*(.*)$", info)
    if not match:
        return "", set()
    language, rest = match.groups()
    attrs = set(re.findall(r"\{([^}]+)\}", rest))
    return language.lower(), attrs


def schema_path(info: str) -> Path | None:
    match = re.search(r"schema=([^\s}]+)", info)
    if not match:
        return None
    path = (ROOT / match.group(1)).resolve()
    if ROOT not in path.parents:
        raise ValueError("JSON schema path must remain inside the repository")
    return path


def test_block(prefix: Path, language: str, attrs: set[str], body: str,
               info: str, cwd: Path):
    if language == "cpp" and attrs & {"compile", "snippet", "run"}:
        code = body
        if "snippet" in attrs:
            code = (
                "#include <cppmcp/server.hpp>\n"
                "#include <cppmcp/client.hpp>\n"
                "#include <cppmcp/transport/stdio.hpp>\n"
                "#include <stdexcept>\nint main() {\n"
                + body
                + "\n}\n"
            )
        output = build_cpp(prefix, code, "run" in attrs)
        if "run" in attrs:
            expected = [
                line.split("// expect:", 1)[1].strip()
                for line in body.splitlines() if "// expect:" in line
            ]
            actual = output.splitlines()
            if expected != actual:
                raise RuntimeError(
                    f"run output differs: expected {expected!r}, got {actual!r}"
                )
            return "ran"
        return "compiled"
    if language == "cmake" and "configure" in attrs:
        with tempfile.TemporaryDirectory(prefix="cppmcp-cmake-doctest-") as tmp:
            project = Path(tmp)
            (project / "CMakeLists.txt").write_text(body, encoding="utf-8")
            run_checked(
                ["cmake", "-S", str(project), "-B", str(project / "build"),
                 f"-DCMAKE_PREFIX_PATH={prefix}"],
                cwd=project,
            )
        return "configured"
    if language == "json" and "validate" in attrs:
        data = json.loads(body)
        schema = schema_path(info)
        if schema:
            import jsonschema
            jsonschema.validate(data, json.loads(schema.read_text(encoding="utf-8")))
        return "validated"
    if language == "bash" and "run" in attrs:
        with tempfile.TemporaryDirectory(prefix="cppmcp-bash-doctest-") as tmp:
            env = dict(os.environ)
            env["CPPMCP_PREFIX"] = str(prefix)
            run_checked(
                ["/bin/bash", "-euo", "pipefail", "-c", body],
                cwd=Path(tmp), env=env,
            )
        return "ran"
    return None


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--selftest", action="store_true")
    args = parser.parse_args()
    files = [ROOT / "README.md"]
    for pattern in ("docs/**/*.md", "tutorials/**/README.md", "skill/**/*.md"):
        files.extend(ROOT.glob(pattern))
    files = sorted({path for path in files if path.is_file()})
    if args.selftest:
        result = subprocess.run(
            ["c++", "-x", "c++", "-fsyntax-only", "-"],
            input="int main( { this is deliberately broken }\n",
            text=True, capture_output=True, timeout=TIMEOUT, check=False,
        )
        if result.returncode == 0:
            print("FAIL: compiler accepted the deliberately broken documentation block")
            return 1
        print("OK: compiler rejected the deliberately broken documentation block")
        return 0
    if args.list:
        for path in files:
            relative = path.relative_to(ROOT).as_posix()
            for line, info, _ in blocks_in(path):
                language, attrs = parse_attrs(info)
                if test_block_marker(language, attrs) is None:
                    print(f"{relative}:{line}: unmarked {info or '(no info string)'}")
        return 0
    prefix = find_prefix()
    report = {
        "blocks": 0, "compiled": 0, "ran": 0, "configured": 0,
        "validated": 0, "failed": 0, "skipped": 0, "by_page": {},
        "failures": [],
    }
    for path in files:
        relative = path.relative_to(ROOT).as_posix()
        page = report["by_page"].setdefault(relative, {
            "compiled": 0, "ran": 0, "configured": 0, "validated": 0,
        })
        for line, info, body in blocks_in(path):
            report["blocks"] += 1
            language, attrs = parse_attrs(info)
            try:
                result = test_block(prefix, language, attrs, body, info, path.parent)
                if result is None:
                    report["skipped"] += 1
                else:
                    report[result] += 1
                    page[result] += 1
            except Exception as exc:
                report["failed"] += 1
                report["failures"].append({
                    "page": relative, "line": line, "error": str(exc),
                })
                print(f"FAIL {relative}:{line}: {exc}", file=sys.stderr)
    out = ROOT / "reports/doctest-summary.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({key: report[key] for key in
                      ("blocks", "compiled", "ran", "configured", "validated",
                       "failed", "skipped")}, sort_keys=True))
    return 0 if report["failed"] == 0 else 1


def test_block_marker(language: str, attrs: set[str]) -> str | None:
    if language == "cpp" and attrs & {"compile", "snippet", "run"}:
        return "cpp"
    if language == "cmake" and "configure" in attrs:
        return "cmake"
    if language == "json" and "validate" in attrs:
        return "json"
    if language == "bash" and "run" in attrs:
        return "bash"
    return None


if __name__ == "__main__":
    sys.exit(main())
