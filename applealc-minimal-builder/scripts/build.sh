#!/bin/bash
set -euo pipefail
cd AppleALC
# Prepare the Acidanthera build environment (Xcode command-line tools runner).
if [[ ! -d MacKernelSDK ]]; then git clone --depth 1 https://github.com/acidanthera/MacKernelSDK.git MacKernelSDK; fi
curl -fsSL https://raw.githubusercontent.com/acidanthera/Lilu/master/Lilu/Scripts/bootstrap.sh -o bootstrap.sh
bash bootstrap.sh
# Build the upstream project/scheme in Release mode.
xcodebuild -project AppleALC.xcodeproj -scheme AppleALC -configuration Release -derivedDataPath ../DerivedData CODE_SIGNING_ALLOWED=NO
