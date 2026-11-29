#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APPLEALC_DIR="${APPLEALC_DIR:-AppleALC}"
cd "$ROOT/$APPLEALC_DIR"

# Prepare the SDK and upstream build dependencies.
if [[ ! -d MacKernelSDK ]]; then
  git clone --depth 1 https://github.com/acidanthera/MacKernelSDK.git MacKernelSDK
fi

LILU_BOOTSTRAP_URL="https://raw.githubusercontent.com/acidanthera/Lilu/master/Lilu/Scripts/bootstrap.sh"
OCBUILD_BOOTSTRAP_URL="https://raw.githubusercontent.com/acidanthera/ocbuild/master/ci-bootstrap.sh"

# These bootstrap scripts are upstream executable code. Pin URLs to immutable commits
# for supply-chain hardening if reproducibility/security is required.
src="$(curl -Lfs "$LILU_BOOTSTRAP_URL")"
eval "$src"

src="$(curl -Lfs "$OCBUILD_BOOTSTRAP_URL")"
eval "$src"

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
  echo "ERROR: AppleALC.kext not found in Xcode build output" >&2
  exit 1
fi

mkdir -p "$ROOT/out"
rm -rf "$ROOT/out/AppleALC.kext"
cp -R "$KEXT" "$ROOT/out/AppleALC.kext"
echo "Built kext: $ROOT/out/AppleALC.kext"
