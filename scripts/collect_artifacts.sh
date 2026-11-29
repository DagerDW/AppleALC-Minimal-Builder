#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/output"
mkdir -p "$OUT"

# Copy reports even when the build step fails.
for f in slim-report.json layout-inventory.json source-size-before.txt; do
  [[ -f "$ROOT/$f" ]] && cp -f "$ROOT/$f" "$OUT/"
done

# Copy build output only if it exists.
if [[ -d "$ROOT/out/AppleALC.kext" ]]; then
  rm -rf "$OUT/AppleALC.kext"
  cp -R "$ROOT/out/AppleALC.kext" "$OUT/AppleALC.kext"
fi

# If Xcode produced a kext but build.sh did not copy it, attempt recovery.
if [[ ! -d "$OUT/AppleALC.kext" && -d "$ROOT/AppleALC/build" ]]; then
  KEXT="$(find "$ROOT/AppleALC/build" -name AppleALC.kext -type d -print -quit || true)"
  if [[ -n "$KEXT" ]]; then
    cp -R "$KEXT" "$OUT/AppleALC.kext"
  fi
fi

# Report metadata, sizes, and hashes.
python3 - "$ROOT" "$OUT" <<'PY'
import os, sys, json, hashlib, pathlib, subprocess, datetime
root=pathlib.Path(sys.argv[1]); out=pathlib.Path(sys.argv[2])
def sha256(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1024*1024), b''): h.update(b)
    return h.hexdigest()
kext=out/'AppleALC.kext'
files=[]
if kext.exists():
    for p in sorted(kext.rglob('*')):
        if p.is_file():
            files.append({'path':str(p.relative_to(out)),'size':p.stat().st_size,'sha256':sha256(p)})
total=sum(x['size'] for x in files)
metadata={
  'generated_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),
  'codec':os.environ.get('CODEC',''),
  'layouts':os.environ.get('LAYOUTS',''),
  'upstream_ref':os.environ.get('UPSTREAM_REF',''),
  'upstream_commit':os.environ.get('UPSTREAM_COMMIT',''),
  'runner':os.environ.get('RUNNER_NAME',''),
  'kext_present':kext.exists(),
  'kext_bytes':total,
  'files':files
}
(out/'build-manifest.json').write_text(json.dumps(metadata,indent=2)+'\n')
if kext.exists():
    (out/'kext-size.txt').write_text(f'AppleALC.kext payload bytes: {total}\n')
PY

if [[ -d "$OUT/AppleALC.kext" ]]; then
  ditto -c -k --sequesterRsrc "$OUT/AppleALC.kext" "$OUT/AppleALC.kext.zip"
fi

echo "Artifact collection complete: $OUT"
ls -la "$OUT"
