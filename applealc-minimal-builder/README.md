# AppleALC Minimal Builder

GitHub Actions workflow to build a reduced AppleALC for a selected codec folder and layout ID(s), targeting a macOS 15 (Sequoia) runner.

## Important notes
- Use only after the stock AppleALC works on your hardware.
- This removes the embedded resource source (`kern_resources.cpp`) and prunes resource folders/files. Build behavior can change upstream; review failures and upstream changes before using.
- Keep AppleALC bundle identifier/version intact. Do not rename the internal bundle identity.
- Multiple layout IDs are supported by comma-separated input; all selected XML layouts are kept in the codec directory.
- The workflow builds on GitHub's `macos-15` runner, which is the Sequoia runner family, but the hosted image and Xcode toolchain can change over time.
- AppleALC is an Lilu plugin; keep Lilu compatible and loaded before AppleALC. Set `layout-id` in your OpenCore device properties.

## Run
1. Fork this repository.
2. Go to **Actions** → **AppleALC Minimal Builder** → **Run workflow**.
3. Enter codec (e.g. `ALC256`) and layout ID(s) (e.g. `11`).
4. Download the ZIP from the workflow run's Artifacts section.
5. Test the kext in a separate EFI backup before deploying.

## Automatic release
Push a tag beginning with `v` (e.g. `v1.0.0`) to trigger the build and attach the ZIP to a GitHub Release. The tag-triggered workflow uses the default codec/layout values in the workflow (ALC256 / 11); customize those defaults in the YAML before use.

## License
AppleALC is distributed under its upstream license. This builder is provided as automation scaffolding; review and comply with AppleALC's license and project terms.
