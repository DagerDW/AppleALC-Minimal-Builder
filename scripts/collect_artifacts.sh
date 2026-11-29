#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
mkdir -p output
rm -rf output/*
cp -f slim-report.json layout-inventory.json source-size-before.txt output/ 2>/dev/null || true

KEXT=""
if [[ -d out/AppleALC.kext ]]; then
  KEXT="out/AppleALC.kext"
else
  KEXT="$(find AppleALC/build -name AppleALC.kext -type d -print -quit 2>/dev/null || true)"
fi

BUILD_STATUS="failed"
if [[ -n "$KEXT" ]]; then
  cp -R "$KEXT" output/AppleALC.kext
  PLIST="output/AppleALC.kext/Contents/Info.plist"
  if [[ ! -f "$PLIST" ]]; then
    echo "::error::Built kext missing Contents/Info.plist"
    KEXT=""
  else
    BUILD_STATUS="kext_found"
    ditto -c -k --sequesterRsrc --keepParent output/AppleALC.kext output/AppleALC.kext.zip
  fi
fi

python3 - <<'PY'
import hashlib, json, os, pathlib, plistlib
out=pathlib.Path("output")
kext=out/"AppleALC.kext"
files=[]
total=0
if kext.is_dir():
    for p in sorted(kext.rglob("*")):
        if p.is_file():
            b=p.read_bytes()
            total+=len(b)
            files.append({"path":str(p.relative_to(kext)),"bytes":len(b),"sha256":hashlib.sha256(b).hexdigest()})
manifest={
  "codec":os.environ.get("CODEC"),
  "layouts":os.environ.get("LAYOUTS"),
  "upstream_ref":os.environ.get("UPSTREAM_REF_USED",os.environ.get("UPSTREAM_REF")),
  "upstream_commit":os.environ.get("UPSTREAM_COMMIT"),
  "runner":os.environ.get("RUNNER_NAME"),
  "status":"kext_found" if kext.is_dir() else "failed_or_missing_kext",
  "kext_total_bytes":total,
  "files":files
}
(out/"build-manifest.json").write_text(json.dumps(manifest,indent=2))
(out/"kext-size.txt").write_text(f"Kext total file bytes: {total}\\n")
PY

if [[ ! -d output/AppleALC.kext ]]; then
  echo "::warning::No AppleALC.kext was produced. Artifact contains diagnostics only."
fi
echo "Collected files:"
find output -maxdepth 4 -type f -print
