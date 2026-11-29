#!/usr/bin/env python3
"""Conservative AppleALC resource slim + XML/plist validation.
Filters the selected codec's resource directory by layout IDs listed in its Info.plist.
It deliberately leaves platforms/resources referenced by selected layouts intact and
removes other codec folders plus kern_resources.cpp (community slimming technique).
"""
import argparse, plistlib, pathlib, shutil, re, sys, xml.etree.ElementTree as ET

KEEP_ALWAYS = {"PinConfigs.kext", "Controllers.plist", "Kexts.plist", "Vendors.plist"}

def parse_layout_ids(text):
    ids = [int(x) for x in re.findall(r"\d+", text)]
    if not ids or any(x < 0 or x > 65535 for x in ids):
        raise ValueError("Layout IDs must be comma-separated integers (0-65535).")
    return sorted(set(ids))

def xml_or_plist_check(path):
    if path.suffix.lower() == ".xml":
        ET.parse(path)
    elif path.suffix.lower() == ".plist":
        with path.open("rb") as f: plistlib.load(f)
    elif path.name.endswith(".xml.zlib") or path.name.endswith(".plist.zlib"):
        # zlib-compressed plist/XML is validated after decompression by upstream build,
        # so here only existence/size is checked.
        if path.stat().st_size == 0: raise ValueError(f"Empty compressed resource: {path}")

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--repo",required=True)
    p.add_argument("--codec",required=True)
    p.add_argument("--layouts",required=True)
    p.add_argument("--report",default="slim-report.json")
    args=p.parse_args()
    repo=pathlib.Path(args.repo).resolve(); resources=repo/"Resources"
    codec=args.codec.strip(); ids=parse_layout_ids(args.layouts)
    if not resources.is_dir(): raise SystemExit("Resources folder not found")
    target=resources/codec
    if not target.is_dir():
        candidates=[d for d in resources.iterdir() if d.is_dir() and d.name.lower()==codec.lower()]
        if candidates: target=candidates[0]; codec=target.name
        else: raise SystemExit(f"Codec folder {codec} not found in Resources")
    before_bytes=sum(f.stat().st_size for f in repo.rglob("*") if f.is_file())
    info=target/"Info.plist"
    if not info.exists(): raise SystemExit(f"Missing {info}")
    with info.open("rb") as f: data=plistlib.load(f)
    files=data.get("Files",{})
    layout_entries=files.get("Layouts",[]) if isinstance(files,dict) else []
    present=[]
    for entry in layout_entries:
        if isinstance(entry,dict) and "Id" in entry:
            present.append(int(entry["Id"]))
    missing=[i for i in ids if i not in present]
    if missing: raise SystemExit(f"Requested layout(s) absent from {codec}/Info.plist: {missing}. Available: {present}")
    # Remove non-selected layout references and corresponding files, while retaining platform resources.
    selected_entries=[e for e in layout_entries if isinstance(e,dict) and int(e.get("Id",-1)) in ids]
    selected_paths=set()
    for e in selected_entries:
        path=e.get("Path")
        if path: selected_paths.add(path)
    for e in layout_entries:
        path=e.get("Path")
        if path and path not in selected_paths:
            fp=target/path
            if fp.exists(): fp.unlink()
    files["Layouts"]=selected_entries
    data["Files"]=files
    with info.open("wb") as f: plistlib.dump(data,f,fmt=plistlib.FMT_XML,sort_keys=False)
    # remove all other codec resource folders, keep shared files and selected codec
    for item in list(resources.iterdir()):
        if item.is_dir() and item.name != target.name and item.name not in KEEP_ALWAYS:
            shutil.rmtree(item)
    # Remove embedded resource compilation unit as documented by slimming community recipe.
    embedded=repo/"AppleALC"/"kern_resources.cpp"
    if embedded.exists(): embedded.unlink()
    # Validate plist and all uncompressed XML files in retained codec resources.
    with info.open("rb") as f: plistlib.load(f)
    for file in target.rglob("*.xml"):
        xml_or_plist_check(file)
    for file in target.rglob("*.plist"):
        xml_or_plist_check(file)
    after_bytes=sum(f.stat().st_size for f in repo.rglob("*") if f.is_file())
    report={"codec":codec,"requested_layout_ids":ids,"available_layout_ids_before":present,
            "retained_layout_ids":ids,"missing_layout_ids":missing,"repo_bytes_before":before_bytes,
            "repo_bytes_after_slim_resources":after_bytes,"resource_bytes_saved":max(0,before_bytes-after_bytes),
            "note":"Source-tree bytes only; final kext size is reported separately by workflow."}
    pathlib.Path(args.report).write_text(__import__('json').dumps(report,indent=2)+"\n")
    print(__import__('json').dumps(report,indent=2))
if __name__=="__main__": main()
