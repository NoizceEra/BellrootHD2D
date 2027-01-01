#!/usr/bin/env python3
"""Run the exact packed starter/earned-Continue/asset mount smoke twice."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess

from test_cloud_trial_pack_export import later_pack

EARNED_SHA = "cd285bdcaf72061da35d85e31874e0fe42fe1d019a4d9cc35461be7f23b3963b"

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ("exe","baseline","candidate","earned","evidence"):
        parser.add_argument("--"+name,type=Path,required=True)
    a=parser.parse_args()
    if sha(a.earned)!=EARNED_SHA:
        raise ValueError("not exact earned Wave34 final QA checkpoint")
    a.evidence.mkdir(parents=True,exist_ok=False)
    results={}
    fixture=Path(__file__).resolve().with_name("late_region_actor_pack_smoke.gd")
    for label,folder in (("baseline",a.baseline),("candidate",a.candidate)):
        scratch=a.evidence/label
        for f in ("save","appdata","localappdata","home","cache","data","config"):
            (scratch/f).mkdir(parents=True)
        env=dict(os.environ,BELLROOT_QA_SAVE_ROOT=str((scratch/"save").resolve()),
                 BELLROOT_W35_FAR=str(later_pack(folder).resolve()),BELLROOT_W35_EARNED=str(a.earned.resolve()),
                 BELLROOT_W35_BASELINE="1" if label=="baseline" else "0",
                 APPDATA=str((scratch/"appdata").resolve()),LOCALAPPDATA=str((scratch/"localappdata").resolve()),
                 HOME=str((scratch/"home").resolve()),USERPROFILE=str((scratch/"home").resolve()),
                 XDG_CACHE_HOME=str((scratch/"cache").resolve()),XDG_CONFIG_HOME=str((scratch/"config").resolve()),
                 XDG_DATA_HOME=str((scratch/"data").resolve()))
        env.pop("BELLROOT_WORLD_URL",None)
        cmd=[str(a.exe.resolve()),"--headless","--main-pack",str((folder/"index.pck").resolve()),"--script",str(fixture),"--",
             "--qa-world-tree-saga","--qa-underroot-charter","--qa-underroot-routes","--qa-underroot-deep-combat","--qa-underroot-persistence","--qa-great-plains"]
        log=a.evidence/(label+".log")
        with log.open("wb") as out:
            result=subprocess.run(cmd,cwd=scratch,env=env,stdout=out,stderr=subprocess.STDOUT,timeout=240)
        text=log.read_text(encoding="utf8",errors="replace")
        match=re.search(r"REGIONAL_ACTOR_PACK (\d+) checks; (\d+) failures",text)
        errors=[line for line in text.splitlines() if "ERROR:" in line or "REGIONAL_ACTOR_FAIL" in line]
        results[label]={"exit":result.returncode,"checks":int(match[1]) if match else 0,"failures":int(match[2]) if match else None,
                        "errors":errors,"boot_sha":sha(folder/"index.pck"),"far_sha":sha(later_pack(folder)),"earned_sha":sha(a.earned),"fixture_sha":sha(fixture),"log_sha":sha(log)}
        print(json.dumps(results[label]),flush=True)
        if result.returncode or not match or int(match[1])!=106 or int(match[2]) or len(re.findall(r"^REGIONAL_ACTOR_PASS ",text,re.M))!=106 or errors:
            (a.evidence/"receipt.json").write_text(json.dumps(results,indent=2)+"\n",encoding="utf8")
            raise RuntimeError(f"{label} failed; preserve {log}")
    (a.evidence/"receipt.json").write_text(json.dumps(results,indent=2)+"\n",encoding="utf8")

if __name__=="__main__":main()
