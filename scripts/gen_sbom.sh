#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
mkdir -p reports
python3 - <<'PY'
import hashlib, json, os
deps=[
("cppmcp","0.1.0","MIT","https://github.com/devopsnextgenx/nextgenx-mcp-sdk","0"*64),
("nlohmann","3.12.0","MIT","https://github.com/nlohmann/json","42f6e95cad6ec532fd372391373363b62a14af6d771056dbfc86160e6dfff7aa"),
("asio","1.30.2","BSL-1.0","https://github.com/chriskohlhoff/asio","755bd7f85a4b269c67ae0ea254907c078d408cce8e1a352ad2ed664d233780e8"),
("llhttp","9.2.1","MIT","https://github.com/nodejs/llhttp","3c163891446e529604b590f9ad097b2e98b5ef7e4d3ddcf1cf98b62ca668f23e"),
("re2","2023-03-01","BSD-3-Clause","https://github.com/google/re2","7a9a4824958586980926a300b4717202485c4b4115ac031822e29aa4ef207e48"),
("jsoncons","1.10.0","BSL-1.0","https://github.com/danielaparker/jsoncons","c829350a2eece662beb378143e2ab1c1cbb07d703687bf168626665a8a7d8bc1"),
("openssl","3","Apache-2.0","https://openssl-library.org","NOASSERTION"),
]
packages=[]
for i,(name,version,license,url,sha) in enumerate(deps):
    packages.append({"SPDXID":f"SPDXRef-Package-{i}","name":name,"versionInfo":version,
                     "downloadLocation":url,"licenseConcluded":license,
                     "checksums":[{"algorithm":"SHA256","checksumValue":sha}],"filesAnalyzed":False})
doc={"spdxVersion":"SPDX-2.3","SPDXID":"SPDXRef-DOCUMENT","name":"cppmcp-sbom",
"documentNamespace":"https://github.com/devopsnextgenx/nextgenx-mcp-sdk/spdx/0.1.0",
"creationInfo":{"created":"2026-12-02T16:24:32Z","creators":["Tool: cppmcp-gen-sbom"]},
"packages":packages}
with open("reports/sbom.spdx.json","w") as f: json.dump(doc,f,indent=2)
PY
