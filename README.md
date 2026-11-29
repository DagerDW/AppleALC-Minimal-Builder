# AppleALC-Minimal-Builder V2.3

Workflow-driven conservative AppleALC resource slimming and build.

## Defaults
- Codec: `ALC256`
- Layouts validated: `11,28`
- Upstream: `acidanthera/AppleALC` (`master` by default)
- Runner: `macos-15`

## Run
1. Replace/add these package files in your builder repository.
2. Commit and push.
3. GitHub repository > Actions > **Build Minimal AppleALC** > Run workflow.
4. Choose `ALC256`, `11,28`, `master`, and `macos-15`.
5. Download artifact only if the workflow completes successfully.

## V2.3 changes
- Fix: import `plistlib` in the resource-slimming script (the missing import caused the reported runtime failure).
- Conservative slimming: retains the selected codec folder, `PinConfigs.kext` if present,
  and required `Vendors.plist`, `Kexts.plist`, `Controllers.plist`.
- Resource database existence, parseability and non-empty checks before build.
- Build bootstrap exports `PROJECT_TYPE=KEXT`, `JOB_TYPE=BUILD`, and defensive legacy vars.
- Artifact collection refuses to package a missing or incomplete kext.
- Artifact upload fails when no valid artifact exists.

## Important
This builder is experimental and not validated on every AppleALC/Xcode combination.
The bootstrap script is fetched from upstream at runtime; review it before running in
sensitive environments. For reproducibility, pin upstream refs and bootstrap URLs to commits.


### V2.3.2 bugfix
- Fixed set union in `slim_applealc.py` (`set(required) | {codec}`).
- Artifact collection runs only after a successful build; artifact upload no longer creates a cascading error when no artifact exists.
