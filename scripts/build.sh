#!/usr/bin/env bash
set -euo pipefail
ROOT="${APPLEALC_DIR:-AppleALC}"
WORKSPACE="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$ROOT"
export PROJECT_TYPE="KEXT"
export JOB_TYPE="BUILD"
export BUILD_MODE="${BUILD_MODE:-RELEASE}"
export TRAVIS_TAG="${TRAVIS_TAG:-}"
export ACID32="${ACID32:-}"

fail() { echo "ERROR: $*" >&2; exit 1; }

# MacKernelSDK must be present beside AppleALC.xcodeproj, matching upstream CI layout.
if [[ ! -d MacKernelSDK/Headers ]]; then
  echo "MacKernelSDK missing; cloning official repository..."
  rm -rf MacKernelSDK
  git clone --depth 1 https://github.com/acidanthera/MacKernelSDK.git MacKernelSDK || fail "MacKernelSDK clone failed"
fi
[[ -d MacKernelSDK/Headers ]] || fail "MacKernelSDK/Headers unavailable after bootstrap"

# AppleALC relies on Lilu's bootstrap to stage plugin SDK files (including plugin_start.cpp).
BOOTSTRAP="$(mktemp)"
curl -fL --retry 3 --retry-delay 2 https://raw.githubusercontent.com/acidanthera/Lilu/master/Lilu/Scripts/bootstrap.sh -o "$BOOTSTRAP" || fail "Unable to download Lilu bootstrap script"
[[ -s "$BOOTSTRAP" ]] || fail "Downloaded Lilu bootstrap is empty"
echo "Running official Lilu bootstrap..."
bash "$BOOTSTRAP" || fail "Lilu bootstrap returned non-zero"
rm -f "$BOOTSTRAP"

# Validate bootstrap output before invoking Xcode, so the previous missing-input error is caught here.
LILU_RES="Lilu.kext/Contents/Resources/Library"
[[ -d "$LILU_RES" ]] || fail "Bootstrap did not create $LILU_RES"
[[ -f "$LILU_RES/plugin_start.cpp" ]] || fail "Lilu bootstrap output missing plugin_start.cpp: $LILU_RES"
[[ -f MacKernelSDK/Headers/Availability.h ]] || fail "MacKernelSDK headers preflight failed"
[[ -f AppleALC.xcodeproj/project.pbxproj ]] || fail "AppleALC project file missing"
echo "Dependency preflight passed: MacKernelSDK and Lilu plugin_start.cpp present."

# Capture full build log and preserve failure status.
set -o pipefail
xcodebuild -jobs 1 -project AppleALC.xcodeproj -scheme AppleALC -configuration Release \
  -sdk macosx -derivedDataPath build CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  | tee "$WORKSPACE/applealc-xcodebuild.log"
