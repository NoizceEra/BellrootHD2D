#!/usr/bin/env python3
"""Isolated QA-only native asset-preserving PCK verification/repack.

NOT a release/build step. A verified prior archive is required. If current
official importer output drifted despite byte-identical unchanged sources,
this establishes whether the exact new compiled runtime can use the original
unchanged payloads. It never edits an input or overwrites an output. Not a
certificate of reproducible official export.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
from split_web_pack import read_pack, write_pack

def sha(data):
    return hashlib.sha256(data).hexdigest()

def indexed(data):
    result = {}
    for row in read_pack(data):
        key = row[0].rstrip(b"\0").decode().removeprefix("res://")
        if key in result:
            raise ValueError(f"Duplicate resource: {key}")
        result[key] = row
    return result

def payload(data, row):
    return data[row[1]:row[1]+row[2]]

def repack(prior, official, destination, repo, base, candidate):
    if destination.exists() or destination.resolve() in {prior.resolve(), official.resolve()}:
        raise ValueError("Destination must be fresh and isolated")
    def git(*args):
        return subprocess.check_output(["git", "-C", str(repo), *args]).decode()
    if git("rev-parse", "HEAD").strip() != candidate:
        raise ValueError("Candidate checkout drift")
    scripts = git("diff", "--name-only", base, candidate, "--", "scripts").splitlines()
    if not scripts or any(not name.endswith(".gd") for name in scripts):
        raise ValueError("Only compiled changed GDScripts supported")
    if git("diff", "--name-only", base, candidate, "--", "art", "content", "shaders", "web", "project.godot", "export_presets.cfg", "*.tscn"):
        raise ValueError("Unsupported original resource/project changes")
    wanted = {script+"c" for script in scripts}
    a, b = prior.read_bytes(), official.read_bytes()
    old, new = indexed(a), indexed(b)
    if old.keys()!=new.keys() or a[:24]!=b[:24] or not wanted<=old.keys():
        raise ValueError("Pack metadata/path schema differs")
    classmap = ".godot/global_script_class_cache.cfg"
    classes = lambda data: sorted(re.findall(r"\{[^{}]*\}", data.decode(), re.S))
    if classes(payload(a, old[classmap]))!=classes(payload(b, new[classmap])):
        raise ValueError("Global class definitions changed")
    added_refs = {}
    for script in scripts:
        before, after = git("show", base+":"+script), git("show", candidate+":"+script)
        refs = lambda text: set(re.findall(r'(?:res|uid)://[^"\s]+', text))
        additions = refs(after)-refs(before)
        for ref in additions:
            path = ref.removeprefix("res://")
            if not ref.startswith("res://") or not any(opt in old for opt in (path, path+"c", path+".remap")):
                raise ValueError(f"New unavailable dependency: {script} {ref}")
        if additions:
            added_refs[script] = sorted(additions)
    data = bytearray()
    entries, changed = [], {}
    for key, row in old.items():
        use_new = key in wanted
        selected = new[key] if use_new else row
        value = payload(b if use_new else a, selected)
        if use_new:
            if selected[0]!=row[0] or sha(value)==sha(payload(a,row)):
                raise ValueError(f"Changed GDScript not proven: {key}")
            changed[key]={"official_candidate_sha":sha(value),"prior_sha":sha(payload(a,row)),"bytes":len(value)}
        entries.append((selected[0],len(data),len(value),selected[3]))
        data += value
    write_pack(destination,a,data,entries)
    out=destination.read_bytes()
    rows=indexed(out)
    if rows.keys()!=old.keys():
        raise ValueError("Output resource list changed")
    for key,row in rows.items():
        use_new=key in wanted
        selected=new[key] if use_new else old[key]
        if payload(out,row)!=payload(b if use_new else a,selected) or row[0]!=selected[0] or row[3]!=selected[3]:
            raise ValueError(f"Output payload or metadata drift: {key}")
    return {"mode":"isolated_native_qa_repack","base":base,"candidate":candidate,"original_sha":sha(a),"official_export_sha":sha(b),"output_sha":sha(out),"entries":len(rows),"changed_compiled":changed,"unchanged_original_entries":len(rows)-len(wanted),"original_uid_exact":True,"class_map_exact":True,"new_literal_dependencies":added_refs}

def main():
    p=argparse.ArgumentParser(description=__doc__)
    for field in ("prior","official","destination","repo"):
        p.add_argument("--"+field,required=True,type=Path)
    for field in ("base","candidate"):
        p.add_argument("--"+field,required=True)
    a=p.parse_args()
    print(json.dumps(repack(a.prior,a.official,a.destination,a.repo,a.base,a.candidate),indent=2))
if __name__=="__main__":
    main()
