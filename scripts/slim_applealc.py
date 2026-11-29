#!/usr/bin/env python3
"""
Conservative AppleALC resource slimming:
- retains only the requested codec folder in Resources (except shared PinConfigs.kext)
- verifies requested layouts exist in the codec Info.plist
- does not rewrite layout metadata or delete individual layout files, avoiding
  accidental breakage caused by undocumented resource-file relationships.
"""
import argparse, json, pathlib, plistlib, shutil, sys

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--repo", required=True)
    p.add_argument("--codec", required=True)
    p.add_argument("--layouts", required=True)
    p.add_argument("--report", required=True)
    args = p.parse_args()

    repo = pathlib.Path(args.repo)
    resources = repo / "Resources"
    codec_dir = resources / args.codec
    info_path = codec_dir / "Info.plist"
    if not resources.is_dir() or not codec_dir.is_dir() or not info_path.is_file():
        raise SystemExit(f"Missing resource directory or Info.plist: {codec_dir}")

    layouts = [int(x.strip()) for x in args.layouts.split(",") if x.strip()]
    with info_path.open("rb") as f:
        info = plistlib.load(f)
    entries = info.get("Files", {}).get("Layouts", [])
    available = sorted(int(e["Id"]) for e in entries if isinstance(e, dict) and "Id" in e)
    missing = sorted(set(layouts) - set(available))
    if missing:
        raise SystemExit(f"Requested layout(s) absent from {args.codec}: {missing}")

    before = sum(x.stat().st_size for x in resources.rglob("*") if x.is_file())
    removed = []
    for item in resources.iterdir():
        if item.name in (args.codec, "PinConfigs.kext"):
            continue
        if item.is_dir():
            size = sum(x.stat().st_size for x in item.rglob("*") if x.is_file())
            shutil.rmtree(item)
            removed.append({"name": item.name, "bytes_removed": size})
        elif item.is_file():
            size = item.stat().st_size
            item.unlink()
            removed.append({"name": item.name, "bytes_removed": size})

    after = sum(x.stat().st_size for x in resources.rglob("*") if x.is_file())
    report = {
        "method": "codec-level conservative slimming",
        "codec": args.codec,
        "requested_layouts": layouts,
        "available_layouts": available,
        "retained_codec_layouts": "all layouts within selected codec; requested IDs validated",
        "removed_resource_entries": removed,
        "resource_bytes_before": before,
        "resource_bytes_after": after,
        "resource_bytes_saved": before-after,
        "warning": "Only non-selected codec resources were removed. Individual layout payloads within the selected codec were retained to avoid unsafe pruning."
    }
    pathlib.Path(args.report).write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps(report, indent=2))

if __name__ == "__main__":
    main()
