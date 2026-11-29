# AppleALC-Minimal-Builder V2.1

This package fixes the V2 missing `scripts/slim_applealc.py` issue and adds strict artifact validation.

## Files to copy
Copy the entire package into the root of `DagerDW/AppleALC-Minimal-Builder`, preserving:
- `.github/workflows/build-applealc.yml`
- `scripts/build.sh`
- `scripts/validate_layouts.py`
- `scripts/slim_applealc.py`
- `scripts/collect_artifacts.sh`

## Build
GitHub → Actions → Build AppleALC Minimal → Run workflow.
Recommended first run:
- Codec: `ALC256`
- Layouts: `11,28`
- Upstream ref: `master`
- Runner: `macos-15`

## Slimming behavior / limitation
V2.1 uses **conservative codec-level slimming**: it removes resource folders/files belonging to other codecs while preserving the selected codec directory and shared `PinConfigs.kext`. It validates requested layout IDs but retains all layout payloads inside the selected codec. This deliberately avoids deleting layout-specific files without reliable mapping. The report clearly describes this behavior.

## Build engine
Build uses Xcode and upstream bootstrap scripts. The scripts are fetched from upstream URLs and executed. For higher supply-chain assurance, review and pin bootstrap scripts to immutable commit URLs before using this workflow for trusted/reproducible builds.

## Artifact validation
Artifact includes `AppleALC.kext` and a ZIP only when a kext is found and its Info.plist exists. Otherwise the uploaded artifact is diagnostic and the workflow build step remains failed. Manifest includes SHA256 hashes of files in the kext.
