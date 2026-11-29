#!/usr/bin/env python3
import argparse, pathlib, plistlib, sys
p=argparse.ArgumentParser()
p.add_argument('--repo',required=True)
p.add_argument('--codec',required=True)
p.add_argument('--layouts',required=True)
a=p.parse_args()
repo=pathlib.Path(a.repo)
root=repo/'Resources'/a.codec
if not root.is_dir():
    sys.exit(f'Codec resource directory not found: {root}')
with (root/'Info.plist').open('rb') as f:
    info=plistlib.load(f)
entries=info.get('Files',{}).get('Layouts',[])
available=sorted({int(e['Id']) for e in entries if isinstance(e,dict) and 'Id' in e})
requested=[]
for token in a.layouts.split(','):
    token=token.strip()
    if token:
        requested.append(int(token))
if not requested:
    sys.exit('No layout IDs specified.')
missing=[x for x in requested if x not in available]
print(f'Codec: {a.codec}')
print(f'Requested: {requested}')
print(f'Available: {available}')
if missing:
    sys.exit(f'Missing layout IDs: {missing}')
print('Validation passed.')
