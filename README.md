# AppleALC-Minimal-Builder V2.3.3

GitHub Actions builder for conservatively slimming AppleALC resources and compiling the selected codec resources.

## Defaults
- Codec resource: `ALC256`
- Layout validation: `11` (or enter multiple IDs separated by commas)
- Upstream AppleALC ref: `master`
- Runner: `macos-15`

## Run
1. Extract this ZIP into your builder repository, replacing the previous workflow and scripts.
2. Commit and push.
3. In GitHub: **Actions → Build Minimal AppleALC → Run workflow**.
4. Select codec, layout IDs, upstream ref, and runner.
5. Download the build artifact only if the run succeeds.

## V2.3.3 fixes
- Removes the unused download of Lilu's Makefile (the URL previously returned HTTP 404).
- Clones MacKernelSDK from its official repository and verifies its headers.
- Downloads and executes the official Lilu plugin bootstrap script from `Lilu/Scripts/bootstrap.sh`.
- Pre-build check requires the staged Lilu `plugin_start.cpp` file, preventing Xcode's previous missing-input failure.
- Verifies AppleALC project and dependency paths before compilation.
- Runs Xcode build with one job and `pipefail`, preserving the real exit status and log.
- Artifact upload only occurs after a successful build; no empty artifact upload is attempted.
- Failure diagnostics log is uploaded when available.

## Notes
This is an experimental builder. Upstream bootstrap scripts are executed at runtime, so review upstream changes when using this in a sensitive environment. A successful workflow run—not the preflight alone—is required to confirm the resulting kext.
