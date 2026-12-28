#!/usr/bin/env python3
"""Audit the actual emitted Godot Web PCKs, including remapped imports.

No source-file-size inference and no fetch. The optional --critical-limit-mib
makes a measured boot budget exit non-zero, suitable for a release gate once
its limit is agreed. Sizes are decoded package bytes, NOT network or GPU usage.
"""
import argparse
from collections import Counter
import json
from pathlib import Path
from split_web_pack import read_pack, sources


def inspect(path):
    data=path.read_bytes()
    entries=read_pack(data)
    groups=Counter(); paths=Counter()
    for entry,source in zip(entries,sources(data,entries)):
        groups['/'.join(source.split('/')[:2])]+=entry[2]
        paths[source]+=entry[2]
    return {
        'file':path.name,'package_bytes':len(data),'entries':len(entries),
        'group_bytes':dict(groups.most_common()),'largest_paths':dict(paths.most_common(30)),
        'payload_bytes':sum(e[2] for e in entries),
    }


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('boot',type=Path)
    p.add_argument('--wasm',type=Path)
    p.add_argument('--later',type=Path)
    p.add_argument('--critical-limit-mib',type=float)
    p.add_argument('--out',type=Path)
    a=p.parse_args()
    result={'boot':inspect(a.boot)}
    if a.wasm:result['wasm_bytes']=a.wasm.stat().st_size
    if a.later:result['later']=inspect(a.later)
    critical=result['boot']['package_bytes']+result.get('wasm_bytes',0)
    result['critical_decoded_bytes']=critical
    if a.critical_limit_mib is not None:
        result['critical_limit_bytes']=round(a.critical_limit_mib*1024*1024)
        result['within_limit']=critical<=result['critical_limit_bytes']
    text=json.dumps(result,indent=2)+'\n'
    if a.out:a.out.write_text(text,encoding='utf8')
    print(text,end='')
    return 0 if result.get('within_limit',True) else 1

if __name__=='__main__':raise SystemExit(main())
