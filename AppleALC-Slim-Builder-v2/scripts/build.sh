#!/bin/bash
set -euo pipefail
cd "${APPLEALC_DIR:-AppleALC}"
# Dependencies expected by upstream build environment.
if [[ ! -d MacKernelSDK ]]; then git clone --depth 1 https://github.com/acidanthera/MacKernelSDK.git MacKernelSDK; fi
if [[ ! -f Lilu/Scripts/bootstrap.sh ]]; then
  git clone --depth 1 https://github.com/acidanthera/Lilu.git Lilu
fi
bash Lilu/Scripts/bootstrap.sh
xcodebuild -project AppleALC.xcodeproj -scheme AppleALC -configuration Release -sdk macosx -derivedDataPath build CODE_SIGNING_ALLOWED=NO
KEXT="$(find build -name AppleALC.kext -type d -print -quit)"
if [[ -z "$KEXT" ]]; then echo "AppleALC.kext not found in Xcode build output" >&2; exit 1; fi
mkdir -p ../out
cp -R "$KEXT" ../out/AppleALC.kext
