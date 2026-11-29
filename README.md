# AppleALC Slim Builder v2

GitHub Actions builder for a single AppleALC codec folder and selected layout IDs, intended for macOS Sequoia builds using `macos-15` runners.

> **Caution:** Resource slimming is an experimental community-style build process. Keep a stock AppleALC backup and test the generated kext in a disposable EFI before daily use. Layout IDs are checked against the codec's `Info.plist`; XML/plist validation is not a functional audio test.

## Features

- Manual GitHub Actions workflow inputs: codec, layout IDs, upstream ref, optional release tag.
- Inspects codec layout IDs before modification and fails if selected IDs are absent.
- Removes unselected layout XML resources referenced in the selected codec `Info.plist`, other codec resource folders, and the embedded `kern_resources.cpp` resource compilation unit (where present).
- Parses retained XML and plist files for basic syntax validity.
- Builds on GitHub's `macos-15` runner (Sequoia family).
- Reports source-tree bytes and final kext bytes; packages report, inventory, build notes and kext ZIP.
- Generates a recent upstream commit changelog and can publish a GitHub Release.

## Files

- `.github/workflows/slim-build-release.yml` - workflow
- `scripts/slim_applealc.py` - resource filtering and validation
- `scripts/build.sh` - dependency/bootstrap and Xcode build
- `config/settings.json` - example local configuration (workflow inputs are authoritative)

## Install / fork

1. Create a GitHub repository and upload the contents of this folder to its root.
2. Ensure the workflow is in `.github/workflows/`.
3. Open **Actions** and select **AppleALC Slim Builder v2 (Sequoia)**.
4. Click **Run workflow** and enter:
   - `codec`: codec folder name, such as `ALC256`
   - `layout_ids`: one or multiple IDs, comma-separated, such as `11` or `3,11`
   - `upstream_ref`: branch, tag, or commit (default `master`)
5. Download the artifacts after the job finishes.
6. For release creation, enable `create_release` and enter a unique release tag. Or push a `slim-*` tag to trigger the release path.

## Output

- `AppleALC-Slim.zip` - kext bundle archive
- `AppleALC-Slim-Package.zip` - archive containing kext, report, inventory and build notes
- `slim-report.json` - retained layout IDs and source/final kext size report
- `layout-inventory.json` - codec layout inventory
- `RELEASE-NOTES.md` - generated notes/changelog

## Notes / limitations

- The workflow validates the selected layout IDs against the codec `Info.plist` and checks retained uncompressed XML/plist syntax. It does not prove the layout works on your hardware.
- It keeps platform resources and metadata referenced by the codec's Info.plist; it does not independently filter platform resources by layout.
- Upstream AppleALC's Xcode project, build dependencies, or resource packaging can change; this workflow may need adjustments after upstream changes.
- This builder is for development/testing. It does not sign or notarize the kext. Follow the OpenCore/Lilu/AppleALC installation guidance for your system and OS.
