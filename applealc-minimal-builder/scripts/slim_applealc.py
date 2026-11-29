#!/usr/bin/env python3
"""Slim AppleALC Resources to one codec and selected layout XML files."""
import os, re, shutil, sys

codec = os.environ.get('CODEC', '').strip()
ids = [x.strip() for x in os.environ.get('LAYOUT_IDS', '').split(',') if x.strip()]
if not codec or not ids:
    raise SystemExit('CODEC and LAYOUT_IDS (comma-separated) must be set')
repo = os.environ.get('APPLEALC_DIR', 'AppleALC')
resources = os.path.join(repo, 'Resources')
codec_dir = os.path.join(resources, codec)
if not os.path.isdir(codec_dir):
    raise SystemExit(f'Codec folder not found: {codec_dir}')

# Remove embedded resource table, following the community slimming approach.
embedded = os.path.join(repo, 'AppleALC', 'kern_resources.cpp')
if os.path.isfile(embedded):
    os.remove(embedded)

# Keep shared resources and the requested codec folder only.
keep = {'PinConfigs.kext', 'Controllers.plist', 'Kexts.plist', 'Vendors.plist', codec}
for entry in os.listdir(resources):
    path = os.path.join(resources, entry)
    if entry not in keep:
        if os.path.isdir(path): shutil.rmtree(path)
        elif os.path.isfile(path): os.remove(path)

# Retain only requested layout XMLs within the selected codec folder.
selected = set(ids)
found = set()
for entry in os.listdir(codec_dir):
    path = os.path.join(codec_dir, entry)
    if entry.lower().startswith('layout') and entry.lower().endswith('.xml'):
        match = re.search(r'layout(\d+)\.xml$', entry, re.I)
        if match and match.group(1) in selected:
            found.add(match.group(1))
        else:
            os.remove(path)
# Some upstream layouts use names/layout metadata differing from filenames;
# validate selected files and LayoutID values rather than silently proceeding.
missing = selected - found
if missing:
    raise SystemExit('Requested layout XML(s) not found: ' + ', '.join(sorted(missing)))
for layout in selected:
    file = os.path.join(codec_dir, f'layout{layout}.xml')
    content = open(file, encoding='utf-8').read()
    if not re.search(r'<key>LayoutID</key>\s*<integer>\s*'+re.escape(layout)+r'\s*</integer>', content):
        raise SystemExit(f'LayoutID validation failed for {file}')
print(f'Slimmed resources: codec={codec}, layouts={sorted(selected)}')
