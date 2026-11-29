#!/bin/bash
set -euo pipefail
CODEC="${CODEC:?}"; LAYOUT_IDS="${LAYOUT_IDS:?}"
KEXT=$(find DerivedData -type d -name AppleALC.kext -print -quit)
[[ -n "$KEXT" ]] || { echo 'AppleALC.kext output not found' >&2; exit 1; }
/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$KEXT/Contents/Info.plist" >/dev/null
/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$KEXT/Contents/Info.plist" >/dev/null
mkdir -p output
cp -R "$KEXT" "output/AppleALC-${CODEC}-Layout${LAYOUT_IDS//,/-}.kext"
cd output
zip -qry "AppleALC-${CODEC}-Layout${LAYOUT_IDS//,/-}.zip" "AppleALC-${CODEC}-Layout${LAYOUT_IDS//,/-}.kext"
