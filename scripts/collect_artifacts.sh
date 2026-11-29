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
{
  echo "AppleALC Minimal Builder Build Report"
  echo "==================================="
  echo "Codec: ${CODEC:-unknown}"
  echo "Layouts requested: ${LAYOUTS:-unknown}"
  echo "Upstream ref: ${UPSTREAM_REF:-unknown}"
  echo "Upstream commit: ${UPSTREAM_COMMIT:-unknown}"
  echo "Runner: ${RUNNER_LABEL:-unknown}"
  echo "Runner OS: $(sw_vers -productVersion 2>/dev/null || echo unknown)"
  echo "SDK: $(xcrun --sdk macosx --show-sdk-version 2>/dev/null || echo unknown)"
  echo "Build timestamp UTC: $(date -u)"
  echo "Tahoe (macOS 26) runner build: $([[ "${RUNNER_LABEL:-}" == macos-26 ]] && echo YES || echo NO)"
  echo "Note: successful compilation does not guarantee analog AppleALC audio works on Tahoe; AppleHDA availability is a separate runtime dependency."
} > "$OUT/BUILD-REPORT.txt"
du -sh "$OUT/AppleALC.kext" > "$OUT/kext-size.txt"
echo "Artifact validated and collected: $OUT"
