#!/usr/bin/env python3
import os, sys, plistlib, re
codec=os.environ.get("CODEC","ALC256")
layouts=[x.strip() for x in os.environ.get("LAYOUTS","11,28").split(",") if x.strip()]
root=os.environ.get("APPLEALC_DIR","AppleALC")
res=os.path.join(root,"Resources")
if not os.path.isdir(res):
    sys.exit(f"ERROR: Resources folder not found: {res}")
codec_dir=os.path.join(res,codec)
if not os.path.isdir(codec_dir):
    # Codec resource directory may be named by vendor/codec numeric identifier;
    # inventory all resource filenames for a diagnostic before failing.
    found=[]
    for dp,_,fs in os.walk(res):
        for f in fs:
            if codec.lower() in f.lower(): found.append(os.path.join(dp,f))
    sys.exit(f"ERROR: codec resource directory {codec_dir} not found. Related files: {found[:30]}")
files=[]
for dp,_,fs in os.walk(codec_dir):
    files.extend(os.path.join(dp,f) for f in fs)
matches=set()
for f in files:
    basename=os.path.basename(f)
    # Common naming forms: layout11.xml, 11.xml, Layout-11.xml, etc.
    m=re.search(r'(?i)(?:layout[-_ ]?)?(\d+)\.(?:xml|plist)$',basename)
    if m: matches.add(m.group(1))
for layout in layouts:
    if layout not in matches:
        sys.exit(f"ERROR: layout {layout} not found under {codec_dir}; found: {sorted(matches)}")
print(f"Validated {codec}: layouts {','.join(layouts)} in {codec_dir}")
