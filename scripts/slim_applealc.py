#!/usr/bin/env python3
"""Conservative resource slimming: preserve core AppleALC resource databases and selected codec."""
import os, shutil, sys, plistlib
root=os.environ.get("APPLEALC_DIR","AppleALC")
codec=os.environ.get("CODEC","ALC256")
res=os.path.join(root,"Resources")
if not os.path.isdir(res): sys.exit(f"ERROR: missing {res}")
required=["Vendors.plist","Kexts.plist","Controllers.plist"]
missing=[n for n in required if not os.path.isfile(os.path.join(res,n))]
if missing: sys.exit("ERROR: required resource databases missing: "+", ".join(missing))
codec_dir=os.path.join(res,codec)
if not os.path.isdir(codec_dir): sys.exit(f"ERROR: selected codec directory missing: {codec_dir}")
# Check plist files parse, and basic nonempty data.
for n in required:
    p=os.path.join(res,n)
    if os.path.getsize(p)==0: sys.exit(f"ERROR: empty resource database: {p}")
    try:
        with open(p,"rb") as f: plist_data=plistlib.load(f)
    except Exception as e:
        sys.exit(f"ERROR: invalid plist {p}: {e}")
    if not plist_data: sys.exit(f"ERROR: resource database has no entries: {p}")
# Preserve core files, selected codec directory and PinConfigs.kext. Remove only other
# top-level resource items. Do not touch project/build scripts.
keep=set(required) | {codec}
pin=os.path.join(res,"PinConfigs.kext")
if os.path.exists(pin): keep.add("PinConfigs.kext")
for item in os.listdir(res):
    if item in keep: continue
    path=os.path.join(res,item)
    if os.path.isdir(path): shutil.rmtree(path)
    else: os.remove(path)
# Explicit postcondition checks.
for n in required:
    if not os.path.isfile(os.path.join(res,n)): sys.exit(f"ERROR: core resource lost: {n}")
if not os.path.isdir(codec_dir): sys.exit("ERROR: selected codec resources lost")
print("Conservative slimming complete; retained: "+", ".join(sorted(keep)))
