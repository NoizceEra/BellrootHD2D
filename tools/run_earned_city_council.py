#!/usr/bin/env python3
"""Continue genuine earned capital saves through notices, council and archive.
Never edit the original save; reclassify and hash-pin each prior receipt.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
from run_earned_chorus import digest, confined
from run_earned_city_entry import classify as prior_case
from run_earned_callings import CALLINGS
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT=Path(__file__).resolve().parents[1]
MARKER="CITY_COUNCIL_QA_RESULT "
STEPS=["reentry","counts","hearing","ledger","letter"]
PRIOR_MANIFEST="7ea3e539d3ebda07490d0055caef4c26b1d868688e0cb655bd852ec95c079748"
COUNTS="lebellia_road_counts"
LEAF="lebellia_ledger_leaf_read"
LETTER="lebellia_ledger_wren_letter_read"

def choice_order(calling):
    return ("one",[2,0,1]) if CALLINGS.index(calling)%2==0 else ("many",[1,2,0])

def expected_added(calling):
    side,order=choice_order(calling)
    return [f"{COUNTS}_{i+1}" for i in order]+[COUNTS,"lebellia_hearing_spoke_"+side,LEAF,LETTER]

def inspect_input(entry, source_root, calling):
    log,save=(confined(source_root,entry[k]) for k in ("log","save"))
    if save.name!="continued.json" or digest(log)!=entry["log_sha256"] or digest(save)!=entry["save_sha256"]:
        raise ValueError("Prior city entry log/save identity mismatch")
    prior=prior_case(log.read_text(encoding="utf8",errors="replace"),entry["case"]["exit"],calling,entry["input_save_sha256"],save)
    if prior["status"]!="PASS" or prior["report"]!=entry["case"]["report"] or prior["output_save_sha256"]!=entry["save_sha256"]:
        raise ValueError("Prior earned city entry failed strict reclassification")
    chests=json.loads(save.read_bytes())["flags"]["chests"]
    if any(k.startswith((COUNTS,"lebellia_hearing_spoke_")) or k in (LEAF,LETTER) for k in chests):
        raise ValueError("Prior save is beyond exact counts objective")
    return save,entry["save_sha256"]

def unchanged_lineage(original,output,calling):
    try:
        old,new=(json.loads(p.read_bytes()) for p in (original,output))
        a,b=old["flags"],new["flags"]
        ignored={"_checksum","saved_at","pos","flags"}
        return ({k:v for k,v in old.items() if k not in ignored}=={k:v for k,v in new.items() if k not in ignored}
            and a["chests"]+expected_added(calling)==b["chests"]
            and {k:v for k,v in a.items() if k!="chests"}=={k:v for k,v in b.items() if k!="chests"}
            and (float(new["pos"][0])-3)**2+(float(new["pos"][1])-8.5)**2<.09)
    except (OSError,ValueError,TypeError,KeyError,AttributeError,IndexError):
        return False

def classify(text,code,calling,input_sha,original,save):
    result={"calling":calling,"stage":"lebellia_earned_council","exit":code,"status":"FAIL"}
    markers=[line[len(MARKER):] for line in text.splitlines() if line.startswith(MARKER)]
    try:r=json.loads(markers[0]) if len(markers)==1 else {}
    except (ValueError,TypeError):r={}
    if not isinstance(r,dict) or calling not in CALLINGS:return result
    result["report"]=r
    side,order=choice_order(calling)
    if not (code==0 and r.get("calling")==calling and r.get("input_sha256")==input_sha and r.get("passed") is True
            and r.get("alive") is True and type(r.get("failures")) is int and r["failures"]==0
            and type(r.get("checks")) is int and r["checks"]>=40 and type(r.get("visited")) is int and r["visited"]>0
            and r.get("steps")==STEPS and r.get("count_order")==order and r.get("blocked_hearing") is True
            and r.get("council")==side and r.get("city_owed")=="record" and r.get("objective")=="III - The Charter of Open Roads"
            and not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text)):return result
    try:
        data=json.loads(save.read_bytes());f=data["flags"]
        if (data["class"]==calling and data["level"]==r["level"] and data["xp"]==r["xp"] and f["gear"]==r["gear"]
            and f["companion"]==r["companion"]=="drizzlet" and f["coins"]==r["coins"] and f["sky_rep"]==r["rep"] and f["sky"]==r["choice"]
            and unchanged_lineage(original,save,calling)):
            result["status"]="PASS";result["output_save_sha256"]=digest(save)
    except (OSError,ValueError,TypeError,KeyError,AttributeError,IndexError):pass
    return result

def run(godot,calling,verified,run_dir,timeout):
    original,sha=verified;scratch=run_dir/calling;scratch.mkdir()
    for d in ("home","cache","config","data","save","appdata","localappdata"):(scratch/d).mkdir()
    save=scratch/"save"/"continued.json";shutil.copyfile(original,save)
    if digest(save)!=sha:raise ValueError("Copied input hash mismatch")
    env=dict(os.environ,BELLROOT_QA_CALLING=calling,BELLROOT_QA_INPUT_SHA256=sha,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_WORLD_URL="off",HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
    log=scratch/"run.log"
    with log.open("wb") as dest:
        try:rc=subprocess.run([godot,"--headless","--path",str(ROOT),"--script","res://tools/lebellia_earned_council_route.gd","--","--lite","--world-url=off"],env=env,stdout=dest,stderr=subprocess.STDOUT,timeout=timeout).returncode
        except subprocess.TimeoutExpired:rc=None
    if digest(original)!=sha:raise ValueError("Original input mutated; stop certification")
    result=classify(log.read_text(encoding="utf8",errors="replace"),rc,calling,sha,original,save)
    result.update(log_sha256=digest(log),input_save_sha256=sha);print(json.dumps(result),flush=True);return result

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--godot",required=True);p.add_argument("--manifest",type=Path,required=True);p.add_argument("--source-root",type=Path,required=True)
    p.add_argument("--calling",action="append",choices=CALLINGS);p.add_argument("--jobs",type=int,choices=range(1,4),default=1);p.add_argument("--output",type=Path);p.add_argument("--timeout",type=int,default=660)
    a=p.parse_args()
    if digest(a.manifest)!=PRIOR_MANIFEST:p.error("Prior city entry manifest hash mismatch")
    exe=str(Path(a.godot).resolve());engine=subprocess.run([exe,"--version"],capture_output=True,text=True,check=True).stdout.strip()
    if not engine.startswith("4.7.2.stable.official.") or a.timeout<=0:p.error("Pinned official Godot 4.7.2 and positive timeout required")
    manifest=json.loads(a.manifest.read_bytes());callings=list(dict.fromkeys(a.calling or CALLINGS));verified={}
    for c in callings:
        entries=[r for r in manifest["cases"] if r["calling"]==c]
        if len(entries)!=1:p.error("Require one prior verified receipt per calling")
        verified[c]=inspect_input(entries[0],a.source_root,c)
    output=Path(tempfile.mkdtemp(prefix="bellroot_earned_city_council_",dir=a.output)).resolve()
    with ThreadPoolExecutor(max_workers=min(a.jobs,len(callings))) as pool:results=list(pool.map(lambda c:run(exe,c,verified[c],output,a.timeout),callings))
    (output/"summary.json").write_text(json.dumps({"engine":engine,"stage":"lebellia_earned_council","prior_manifest_sha256":digest(a.manifest),"cases":results},indent=2),encoding="utf8")
    print(f"{sum(r['status']=='PASS' for r in results)}/{len(results)} passed; {output}")
    return 0 if all(r["status"]=="PASS" for r in results) else 1
if __name__=="__main__":raise SystemExit(main())
