# AppleALC-Minimal-Builder V2.3.4

GitHub Actions builder for conservatively slimming AppleALC resources and compiling selected codec resources, with an optional macOS 26 (Tahoe) runner.

## Defaults
- Codec resource: `ALC256`
- Layout validation: `11`
- Upstream AppleALC ref: `master`
- Runner: `macos-15` (stable baseline)

## macOS Tahoe (26)
Choose `macos-26` from the workflow runner input to compile on a GitHub-hosted macOS 26/Tahoe runner and its current Xcode/macOS SDK. This is a build-environment option, not a guarantee of runtime analog audio on Hackintosh systems. AppleALC upstream notes macOS 26 may require additional steps because AppleHDA is no longer included.

## Run
1. Extract this ZIP into your builder repository, replacing the previous workflow and scripts.
2. Commit and push.
3. In GitHub: **Actions → Build Minimal AppleALC → Run workflow**.
4. Select codec, layout IDs, upstream ref, and runner (`macos-26` for Tahoe build testing).
5. Download the build artifact only if the run succeeds.

## V2.3.4 improvements
- Adds `macos-26` (Tahoe) runner option.
- Runner preparation logs OS version, Xcode version, and macOS SDK version.
- Artifact name includes the selected runner.
- Includes `BUILD-REPORT.txt` with codec/layout, upstream commit, runner, OS, SDK, and Tahoe-runner status.
- Keeps V2.3.3 dependency bootstrap and preflight behavior intact.

## Important Tahoe runtime caveat
Building AppleALC on macOS 26 does not itself restore analog onboard audio on Hackintosh. Apple removed AppleHDA from macOS 26; AppleALC may require a separate restoration/injection solution. Digital audio such as HDMI/DisplayPort is a separate path.

This is an experimental builder. Upstream bootstrap scripts are executed at runtime, so review upstream changes when using it in a sensitive environment. A successful workflow run is required to confirm the resulting kext.
