#!/usr/bin/env python3
import os, pathlib, plistlib, sys

repo = pathlib.Path(os.environ.get("APPLEALC_DIR", "AppleALC"))
codec = os.environ["CODEC"]
requested = [int(x.strip()) for x in os.environ["LAYOUTS"].split(",") if x.strip()]
root = repo / "Resources" / codec
plist_path = root / "Info.plist"

if not root.is_dir() or not plist_path.is_file():
    raise SystemExit(f"Codec resources or Info.plist missing: {root}")

with plist_path.open("rb") as f:
    info = plistlib.load(f)

entries = info.get("Files", {}).get("Layouts", [])
available = sorted(int(e["Id"]) for e in entries if isinstance(e, dict) and "Id" in e)
missing = sorted(set(requested) - set(available))
print(f"Codec: {codec}")
print(f"Requested layouts: {requested}")
print(f"Available layouts: {available}")
if missing:
    raise SystemExit(f"Layout IDs not found: {missing}")
print("Layout validation OK")
