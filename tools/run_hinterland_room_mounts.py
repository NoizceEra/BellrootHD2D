#!/usr/bin/env python3
"""Replay actual packed room/geometry tests in isolated native processes.

This is a synthetic gate/mount test, not a fresh earned hero playthrough.
The baseline has a known preexisting Town lookup for sky_archivist/historian
while in a starter interior at x600. Retain both logs and explicitly compare
these signatures. Unexpected engine errors or check failures fail closed.
"""
import argparse
from collections import Counter
import json
import os
from pathlib import Path
import re
import subprocess

KNOWN = {
    "ERROR: Resource file not found: res://art/capital_pixel/sky_archivist.png (expected type: unknown)",
    "ERROR: Resource file not found: res://art/capital_pixel/sky_historian.png (expected type: unknown)",
}

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--exe",type=Path,required=True)
    p.add_argument("--baseline",type=Path,required=True)
    p.add_argument("--candidate",type=Path,required=True)
    p.add_argument("--evidence",type=Path,required=True)
    a=p.parse_args()
    a.evidence.mkdir(parents=True,exist_ok=False)
    script=Path(__file__).resolve().with_name("hinterland_reused_room_pack_smoke.gd")
    results={}
    for label,folder,extra in (("baseline",a.baseline,["--expect-resident"]),("candidate",a.candidate,[])):
        scratch=a.evidence/label
        scratch.mkdir()
        (scratch/"appdata").mkdir()
        env=os.environ.copy()
        env["APPDATA"]=str(scratch/"appdata")
        env["BELLROOT_QA_SAVE_ROOT"]=str(scratch)
        env.pop("BELLROOT_WORLD_URL",None)
        command=[str(a.exe.resolve()),"--headless","--main-pack",str((folder/"index.pck").resolve()),
                 "--script",str(script),"--",str(next((folder/"packs").glob("later-*.pck")).resolve()),
                 "--world-url=off","--chimecross-playtest",*extra]
        log=a.evidence/(label+".log")
        with log.open("wb") as out:
            run=subprocess.run(command,cwd=scratch,env=env,stdout=out,stderr=subprocess.STDOUT,timeout=240)
        text=log.read_text(errors="replace")
        match=re.search(r"HINTERLAND_REUSE (\d+) checks; (\d+) failures",text)
        errors=Counter(line for line in text.splitlines() if line.startswith("ERROR:"))
        results[label]={"exit":run.returncode,"checks":int(match[1]) if match else 0,
                        "failures":int(match[2]) if match else None,
                        "errors":dict(errors)}
        if run.returncode or not match or int(match[1])<604 or int(match[2]) or "SCRIPT ERROR" in text or set(errors)-KNOWN:
            raise RuntimeError(f"{label} failed; see {log}")
    if set(results["candidate"]["errors"]) - set(results["baseline"]["errors"]):
        raise RuntimeError("new candidate engine error signature")
    output=json.dumps(results,indent=2)+"\n"
    (a.evidence/"receipt.json").write_text(output,encoding="utf8")
    print(output,end="")
if __name__=="__main__":
    main()

