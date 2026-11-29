# AppleALC-Minimal-Builder v2 workflow files

Copy these files into your `AppleALC-Minimal-Builder` repository:

- `.github/workflows/build-applealc.yml`
- `scripts/build.sh`
- `scripts/collect_artifacts.sh`
- `scripts/validate_layouts.py`

Keep your existing `scripts/slim_applealc.py`.

Run from GitHub Actions > Build AppleALC Minimal > Run workflow.

The build engine uses Xcode (`xcodebuild`) instead of AppleALC's upstream `scripts/build.sh`,
avoiding the `TRAVIS_TAG`, `BUILD_MODE`, and `ACID32` unset-variable failures encountered
in the previous workflow. The build itself is not tested in this environment.
