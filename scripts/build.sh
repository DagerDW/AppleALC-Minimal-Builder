#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APPLEALC_DIR="${APPLEALC_DIR:-AppleALC}"
cd "$ROOT/$APPLEALC_DIR"

# ocbuild CI bootstrap expects project classification and job type.
# AppleALC is a KEXT project and this workflow is the BUILD job.
export PROJECT_TYPE="KEXT"
export JOB_TYPE="BUILD"

# Dependencies needed by AppleALC's Xcode build environment.
if [[ ! -d MacKernelSDK ]]; then
  git clone --depth 1 https://github.com/acidanthera/MacKernelSDK.git MacKernelSDK
fi

# Upstream bootstrap scripts are fetched and executed. Pin these URLs to reviewed
# commits for reproducible/supply-chain-hardened builds.
LILU_BOOTSTRAP_URL="https://raw.githubusercontent.com/acidanthera/Lilu/master/Lilu/Scripts/bootstrap.sh"
OCBUILD_BOOTSTRAP_URL="https://raw.githubusercontent.com/acidanthera/ocbuild/master/ci-bootstrap.sh"

curl -LfsS "$LILU_BOOTSTRAP_URL" -o "$RUNNER_TEMP/lilu-bootstrap.sh"
curl -LfsS "$OCBUILD_BOOTSTRAP_URL" -o "$RUNNER_TEMP/ocbuild-bootstrap.sh"
bash "$RUNNER_TEMP/lilu-bootstrap.sh"
bash "$RUNNER_TEMP/ocbuild-bootstrap.sh"

xcodebuild \
  -jobs 1 \
  -project AppleALC.xcodeproj \
  -scheme AppleALC \
  -configuration Release \
  -sdk macosx \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO

KEXT="$(find build -name AppleALC.kext -type d -print -quit)"
if [[ -z "$KEXT" ]]; then
  echo "::error::AppleALC.kext not found in Xcode build output"
  exit 1
fi
mkdir -p "$ROOT/out"
rm -rf "$ROOT/out/AppleALC.kext"
cp -R "$KEXT" "$ROOT/out/AppleALC.kext"
