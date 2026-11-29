#!/usr/bin/env bash
set -euo pipefail
ROOT="${APPLEALC_DIR:-AppleALC}"
cd "$ROOT"
export PROJECT_TYPE="KEXT"
export JOB_TYPE="BUILD"
export BUILD_MODE="${BUILD_MODE:-RELEASE}"
export TRAVIS_TAG="${TRAVIS_TAG:-}"
export ACID32="${ACID32:-}"
# AppleALC upstream bootstrap path
if [[ ! -d MacKernelSDK ]]; then
  git clone --depth 1 https://github.com/acidanthera/MacKernelSDK.git MacKernelSDK
fi
curl -fsSL https://raw.githubusercontent.com/acidanthera/Lilu/master/Makefile -o /tmp/applealc-lilu-makefile || true
# Fetch and run ocbuild bootstrap; the bootstrap expects PROJECT_TYPE/JOB_TYPE.
curl -fsSL https://raw.githubusercontent.com/acidanthera/ocbuild/master/ci-bootstrap.sh -o /tmp/applealc-ocbuild-bootstrap.sh
bash /tmp/applealc-ocbuild-bootstrap.sh
# Prefer upstream build target; capture diagnostic and fail normally if target is absent.
xcodebuild -project AppleALC.xcodeproj -scheme AppleALC -configuration Release \
  -sdk macosx -derivedDataPath build CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  | tee ../applealc-xcodebuild.log
