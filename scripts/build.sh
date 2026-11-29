#!/bin/bash
set -euo pipefail
cd "${APPLEALC_DIR:-AppleALC}"

# Apple's upstream CI bootstrap prepares build tools; MacKernelSDK is checked out explicitly.
if [[ ! -d MacKernelSDK ]]; then
  git clone --depth 1 https://github.com/acidanthera/MacKernelSDK.git MacKernelSDK
fi

# Lilu's bootstrap is a script served from upstream, not a local path in this repository.
# Source it in the AppleALC project directory so it prepares the expected SDK/dependency files.
LILU_BOOTSTRAP_URL="https://raw.githubusercontent.com/acidanthera/Lilu/master/Lilu/Scripts/bootstrap.sh"
src="$(curl -Lfs "$LILU_BOOTSTRAP_URL")"
eval "$src"

# Run the upstream CI bootstrap for build environment/tool preparation.
OCBUILD_BOOTSTRAP_URL="https://raw.githubusercontent.com/acidanthera/ocbuild/master/ci-bootstrap.sh"
src="$(curl -Lfs "$OCBUILD_BOOTSTRAP_URL")"
eval "$src"

xcodebuild -jobs 1 -project AppleALC.xcodeproj -scheme AppleALC -configuration Release -sdk macosx -derivedDataPath build CODE_SIGNING_ALLOWED=NO
KEXT="$(find build -name AppleALC.kext -type d -print -quit)"
if [[ -z "$KEXT" ]]; then echo "AppleALC.kext not found in Xcode build output" >&2; exit 1; fi
mkdir -p ../out
cp -R "$KEXT" ../out/AppleALC.kext
