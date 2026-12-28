#!/usr/bin/env python3
"""Native Regent quests from hash-pinned earned Cloud Post receipts.

Original logs and output saves are independently reclassified, then copied
into disposable isolated profiles. The scene test uses ordinary movement,
actual proximity events and the authored seed-pod. No input save is changed.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from run_earned_chorus import digest, confined, BELLS, FINALE
from run_earned_cloud_post import classify as prior_case, KEYS as POST_KEYS, TURTLE_KEYS, EARLY_KEYS
from run_earned_callings import CALLINGS, STARTER_GEAR
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT=Path(__file__).resolve().parents[1]
MARKER="REGENT_QA_RESULT "
STEPS=["supplies","invest","accept_cg_chimes","accept_cg_watch","finish_cg_chimes","finish_cg_watch","accept_cg_anchor","undercroft","finish_cg_anchor","choice"]
QUEST_REWARDS=[("cg_chimes",5,340,140,100,{"potion_blue":3}),("cg_watch",5,340,140,100,{"potion_red":3}),("cg_anchor",1,700,400,150,{"shard":4})]

def inspect_input(entry, source_root, calling):
    log,save=(confined(source_root,entry[k]) for k in ("log","save"))
    if save.name!="continued.json" or digest(log)!=entry["log_sha256"] or digest(save)!=entry["save_sha256"]:
        raise ValueError("Prior Cloud Post log/save identity mismatch")
    prior=prior_case(log.read_text(encoding="utf8",errors="replace"),entry["case"]["exit"],calling,entry["input_save_sha256"],save)
    if prior["status"]!="PASS" or prior["report"]!=entry["case"]["report"] or prior["output_save_sha256"]!=entry["save_sha256"]:
        raise ValueError("Previous earned Cloud Post receipt failed strict reclassification")
    data=json.loads(save.read_bytes());flags=data["flags"]
    if flags.get("sky","")!="" or any(q in flags["quests"] for q,*_ in QUEST_REWARDS):
        raise ValueError("Prior save not at exact Regent prerequisites")
    return save,entry["save_sha256"]

def classify(text,code,calling,input_sha,output_save):
    result={"calling":calling,"stage":"cloudgrove_earned_regent","exit":code,"status":"FAIL"}
    markers=[line[len(MARKER):] for line in text.splitlines() if line.startswith(MARKER)]
    try:r=json.loads(markers[0]) if len(markers)==1 else {}
    except (ValueError,TypeError):r={}
    if not isinstance(r,dict):return result
    result["report"]=r;gear=r.get("gear");tracked=r.get("tracked",{});rewards=r.get("rewards",[]);floors=r.get("floors",[])
    choice="tie" if calling in CALLINGS and CALLINGS.index(calling)%2==0 else "free"
    if not (code==0 and calling in CALLINGS and r.get("calling")==calling and r.get("input_sha256")==input_sha and r.get("passed") is True
            and r.get("alive") is True and type(r.get("failures")) is int and r["failures"]==0 and type(r.get("checks")) is int and r["checks"]>=45
            and type(r.get("visited")) is int and r["visited"]>0 and type(r.get("level")) is int and r["level"]>=8
            and r.get("steps")==STEPS and r.get("choice")==choice and r.get("owed")=="perches" and r.get("objective")=="II - The Owls' Post"
            and isinstance(tracked,dict) and isinstance(rewards,list) and len(rewards)==3 and isinstance(floors,list) and len(floors)==4
            and isinstance(r.get("casts"),list) and len(r["casts"])==4 and all(type(x) is int and x>=0 for x in r["casts"]) and sum(r["casts"])>0
            and isinstance(gear,dict) and (gear.get("weapon"),gear.get("armour"))==STARTER_GEAR[calling] and r.get("companion")=="drizzlet"
            and not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text)):
        return result
    try:
        for (q,count,xp,coins,rep,items),receipt in zip(QUEST_REWARDS,rewards):
            if type(tracked.get(q)) is not int or tracked[q]<count or receipt!={"q":q,"kills":tracked[q],"xp":xp,"coins":coins,"rep":rep,"items":items}:return result
        supplies=r["supplies"]
        if [x["item"] for x in supplies]!=["potion_red"]*3+["potion_blue"]*2 or any(x["qty"]!=5 or type(x["cost"]) is not int or x["cost"]<=0 for x in supplies):return result
        build=r["build"]
        if build["skills_spent"]!=13 or type(build["attrs_spent"]) is not int or build["attrs_spent"]<20 or any(build["talents"].get(k)!=v for k,v in {"vigor":3,"ward":3,"second_wind":1,"power":3,"focus":3}.items()):return result
        if tracked["cg_anchor"]!=1 or [f["floor"] for f in floors]!=[1,2,3,4] or floors[-1]["foes"]!=1:return result
        if any(type(f["foes"]) is not int or f["foes"]<1 or type(f["coins"]) is not int or f["coins"]<=0 for f in floors):return result
        data=json.loads(output_save.read_bytes());flags=data["flags"];chest=flags["chests"];pos=data["pos"]
        count_choice=CALLINGS.index(calling)%3+1
        valid=(data["class"]==calling and data["level"]==r["level"] and data["xp"]==r["xp"] and flags["gear"]==gear and flags["coins"]==r["coins"] and flags["sky_rep"]==r["rep"]
               and flags["companion"]=="drizzlet" and flags["bells_restored"]==BELLS and flags["chorus"] is True
               and all(flags["quests"][q]["done"] is True for q in FINALE) and all(chest.count(k)==1 for k in [*EARLY_KEYS,*TURTLE_KEYS,*POST_KEYS])
               and chest.count("willowmere_count_first_"+str(count_choice))==1 and not any("willowmere_count_first_"+str(i) in chest for i in (1,2,3) if i!=count_choice)
               and flags["discovered_regions"].count("Willowmere")==1 and flags["discovered_regions"].count("Cloudgrove")==1 and flags.get("cloudgrove_intro_seen") is True
               and flags.get("sky")==choice and flags["dungeons"]["undercroft"]==1
               and data["builds"][calling]["attrs"]==build["attrs"] and data["builds"][calling]["talents"]==build["talents"]
               and all(flags["quests"][q]["done"] is True and flags["quests"][q]["n"]==tracked[q] for q,*_ in QUEST_REWARDS)
               and (float(pos[0])-30)**2+(float(pos[1])+197.9)**2<9)
        if valid:result["status"]="PASS";result["output_save_sha256"]=digest(output_save)
    except (OSError,ValueError,TypeError,KeyError,AttributeError,IndexError):pass
    return result


def run(godot,calling,verified,run_dir,timeout):
    original,sha=verified; scratch=run_dir/calling;scratch.mkdir()
    for d in ("home","cache","config","data","save","appdata","localappdata"):(scratch/d).mkdir()
    save=scratch/"save"/"continued.json"; shutil.copyfile(original,save)
    if digest(save)!=sha:raise ValueError("Copied input hash mismatch")
    env=dict(os.environ,BELLROOT_QA_CALLING=calling,BELLROOT_QA_INPUT_SHA256=sha,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_WORLD_URL="off",HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
    log=scratch/"run.log"
    with log.open("wb") as dest:
        try:rc=subprocess.run([godot,"--headless","--path",str(ROOT),"--script",("res://tools/cloudgrove_earned_regent_bellstaff_route.gd" if calling=="bellstaff" else "res://tools/cloudgrove_earned_regent_route.gd"),"--","--lite","--world-url=off"],env=env,stdout=dest,stderr=subprocess.STDOUT,timeout=timeout).returncode
        except subprocess.TimeoutExpired:rc=None
    if digest(original)!=sha:raise ValueError("Original save changed; stop certification")
    result=classify(log.read_text(encoding="utf8",errors="replace"),rc,calling,sha,save)
    result.update(log_sha256=digest(log),input_save_sha256=sha); print(json.dumps(result),flush=True);return result


def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument("--godot",required=True);p.add_argument("--manifest",type=Path,required=True);p.add_argument("--source-root",type=Path,required=True);p.add_argument("--calling",action="append",choices=CALLINGS);p.add_argument("--jobs",type=int,choices=range(1,4),default=1);p.add_argument("--output",type=Path);p.add_argument("--timeout",type=int,default=660);a=p.parse_args()
    exe=str(Path(a.godot).resolve());engine=subprocess.run([exe,"--version"],capture_output=True,text=True,check=True).stdout.strip()
    if not engine.startswith("4.7.2.stable.official.") or a.timeout<=0:p.error("Pinned official Godot 4.7.2 and positive timeout required")
    manifest=json.loads(a.manifest.read_bytes());callings=list(dict.fromkeys(a.calling or CALLINGS));verified={}
    for c in callings:
        entries=[r for r in manifest["cases"] if r["calling"]==c]
        if len(entries)!=1:p.error("Require one verified previous receipt per calling")
        verified[c]=inspect_input(entries[0],a.source_root,c)
    output=Path(tempfile.mkdtemp(prefix="bellroot_earned_regent_",dir=a.output)).resolve()
    with ThreadPoolExecutor(max_workers=min(a.jobs,len(callings))) as pool:results=list(pool.map(lambda c:run(exe,c,verified[c],output,a.timeout),callings))
    (output/"summary.json").write_text(json.dumps({"engine":engine,"stage":"cloudgrove_earned_regent","prior_manifest_sha256":digest(a.manifest),"cases":results},indent=2),encoding="utf8")
    print(f"{sum(r['status']=='PASS' for r in results)}/{len(results)} passed; {output}")
    return 0 if all(r["status"]=="PASS" for r in results) else 1

if __name__=="__main__":raise SystemExit(main())