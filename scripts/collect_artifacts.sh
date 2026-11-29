#!/usr/bin/env bash
set -euo pipefail
OUT="${GITHUB_WORKSPACE:-$(pwd)}/artifacts"
mkdir -p "$OUT"
ROOT="${APPLEALC_DIR:-AppleALC}"
# Find built kext, but exclude source-tree placeholders.
KEXT="$(find "$ROOT" -type d -name AppleALC.kext -path '*/Products/*' -print -quit || true)"
if [[ -z "$KEXT" ]]; then
  echo "ERROR: Built AppleALC.kext missing. Build failed; refusing to package placeholder/partial artifact." >&2
  exit 1
fi
if [[ ! -f "$KEXT/Contents/Info.plist" ]]; then
  echo "ERROR: Built kext missing Contents/Info.plist: $KEXT" >&2
  exit 1
fi
plutil -lint "$KEXT/Contents/Info.plist"
cp -R "$KEXT" "$OUT/AppleALC.kext"
ditto -c -k --sequesterRsrc --keepParent "$OUT/AppleALC.kext" "$OUT/AppleALC.zip"
shasum -a 256 "$OUT/AppleALC.zip" > "$OUT/SHA256.txt"
du -sh "$OUT/AppleALC.kext" > "$OUT/kext-size.txt"
echo "Artifact validated and collected: $OUT"
