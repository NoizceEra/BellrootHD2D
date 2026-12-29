#!/usr/bin/env python3
"""Native capital entry from hash-pinned earned Chapter II receipts.

Original logs and output saves are independently reclassified, then copied
into disposable isolated profiles. The scene test uses ordinary movement,
actual proximity events and the authored charter passage. No input save is changed.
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
from run_earned_regent import QUEST_REWARDS, POST_KEYS, TURTLE_KEYS, EARLY_KEYS
from run_earned_cloud_final import classify as prior_case, KEYS as CLOUD_KEYS
from run_earned_callings import CALLINGS, STARTER_GEAR
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT=Path(__file__).resolve().parents[1]
MARKER="CITY_EARNED_QA_RESULT "
STEPS=["passage","arrival","guide","crown","archive","petition"]
KEYS=["lebellia_charter","lebellia_council","lebellia_records"]
PETITION="lebellia_talla_petition_heard"

def inspect_input(entry, source_root, calling):
    log,save=(confined(source_root,entry[k]) for k in ("log","save"))
    if save.name!="continued.json" or digest(log)!=entry["log_sha256"] or digest(save)!=entry["save_sha256"]:
        raise ValueError("Prior Cloud finale log/save identity mismatch")
    prior=prior_case(log.read_text(encoding="utf8",errors="replace"),entry["case"]["exit"],calling,entry["input_save_sha256"],save)
    if prior["status"]!="PASS" or prior["report"]!=entry["case"]["report"] or prior["output_save_sha256"]!=entry["save_sha256"]:
        raise ValueError("Previous earned Cloud finale receipt failed strict reclassification")
    data=json.loads(save.read_bytes());flags=data["flags"]
    if any(k in flags["testimonies"] for k in KEYS) or PETITION in flags["chests"] or "Lebellia" in flags.get("discovered_regions",[]):
        raise ValueError("Prior save not at exact charter testimony objective")
    return save,entry["save_sha256"]

def classify(text,code,calling,input_sha,output_save):
    result={"calling":calling,"stage":"lebellia_earned_entry","exit":code,"status":"FAIL"}
    markers=[line[len(MARKER):] for line in text.splitlines() if line.startswith(MARKER)]
    try:r=json.loads(markers[0]) if len(markers)==1 else {}
    except (ValueError,TypeError):r={}
    if not isinstance(r,dict):return result
    result["report"]=r;gear=r.get("gear")
    choice="tie" if calling in CALLINGS and CALLINGS.index(calling)%2==0 else "free"
    if not (code==0 and calling in CALLINGS and r.get("calling")==calling and r.get("input_sha256")==input_sha and r.get("passed") is True
            and r.get("alive") is True and type(r.get("failures")) is int and r["failures"]==0 and type(r.get("checks")) is int and r["checks"]>=30
            and type(r.get("visited")) is int and r["visited"]>0 and type(r.get("level")) is int and r["level"]>=8
            and r.get("steps")==STEPS and r.get("choice")==choice and r.get("city_owed")=="counts" and r.get("objective")=="III - The Charter of Open Roads"
            and r.get("voice_counts")==[1,2,3] and r.get("arrival") is True
            and isinstance(gear,dict) and (gear.get("weapon"),gear.get("armour"))==STARTER_GEAR[calling] and r.get("companion")=="drizzlet"
            and not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text)):
        return result
    try:
        data=json.loads(output_save.read_bytes());flags=data["flags"];chest=flags["chests"];pos=data["pos"]
        count_choice=CALLINGS.index(calling)%3+1
        valid=(data["class"]==calling and data["level"]==r["level"] and data["xp"]==r["xp"] and flags["gear"]==gear and flags["coins"]==r["coins"] and flags["sky_rep"]==r["rep"]
               and flags["companion"]=="drizzlet" and flags["bells_restored"]==BELLS and flags["chorus"] is True
               and all(flags["quests"][q]["done"] is True for q in FINALE) and all(chest.count(k)==1 for k in [*EARLY_KEYS,*TURTLE_KEYS,*POST_KEYS,*CLOUD_KEYS,PETITION])
               and chest.count("willowmere_count_first_"+str(count_choice))==1 and not any("willowmere_count_first_"+str(i) in chest for i in (1,2,3) if i!=count_choice)
               and flags["discovered_regions"].count("Willowmere")==1 and flags["discovered_regions"].count("Cloudgrove")==1 and flags.get("cloudgrove_intro_seen") is True
               and flags["discovered_regions"].count("Lebellia")==1 and flags.get("lebellia_intro_seen") is True and all(flags["testimonies"].count(k)==1 for k in KEYS) and flags.get("sky")==choice and flags["dungeons"]["undercroft"]==1
               and all(flags["quests"][q]["done"] is True and flags["quests"][q]["n"]>=n for q,n,*_ in QUEST_REWARDS)
               and (float(pos[0])-3)**2+(float(pos[1])-8.5)**2<.09)
        if valid:result["status"]="PASS";result["output_save_sha256"]=digest(output_save)
    except (OSError,ValueError,TypeError,KeyError,AttributeError,IndexError):pass
    return result


def unchanged_lineage(original, output):
    """No additional quests, builds, items, currency or power are earned here."""
    try:
        old,new=(json.loads(p.read_bytes()) for p in (original,output))
        a,b=old["flags"],new["flags"]
        changed={"chests","testimonies","discovered_regions","lebellia_intro_seen"}
        return (all(old[k]==new.get(k) for k in old if k not in {"_checksum","saved_at","pos","flags"})
                and a["chests"]+[PETITION]==b["chests"]
                and a["testimonies"]+KEYS==b["testimonies"]
                and a["discovered_regions"]+["Lebellia"]==b["discovered_regions"]
                and b["lebellia_intro_seen"] is True
                and {k:v for k,v in a.items() if k not in changed}=={k:v for k,v in b.items() if k not in changed})
    except (OSError,ValueError,TypeError,KeyError,AttributeError):return False


def run(godot,calling,verified,run_dir,timeout):
    original,sha=verified; scratch=run_dir/calling;scratch.mkdir()
    for d in ("home","cache","config","data","save","appdata","localappdata"):(scratch/d).mkdir()
    save=scratch/"save"/"continued.json"; shutil.copyfile(original,save)
    if digest(save)!=sha:raise ValueError("Copied input hash mismatch")
    env=dict(os.environ,BELLROOT_QA_CALLING=calling,BELLROOT_QA_INPUT_SHA256=sha,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_WORLD_URL="off",HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
    log=scratch/"run.log"
    with log.open("wb") as dest:
        try:rc=subprocess.run([godot,"--headless","--path",str(ROOT),"--script","res://tools/lebellia_earned_entry_route.gd","--","--lite","--world-url=off"],env=env,stdout=dest,stderr=subprocess.STDOUT,timeout=timeout).returncode
        except subprocess.TimeoutExpired:rc=None
    if digest(original)!=sha:raise ValueError("Original save changed; stop certification")
    result=classify(log.read_text(encoding="utf8",errors="replace"),rc,calling,sha,save)
    if result["status"]=="PASS" and not unchanged_lineage(original,save):
        result["status"]="FAIL";result["lineage_mismatch"]=True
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
    output=Path(tempfile.mkdtemp(prefix="bellroot_earned_city_entry_",dir=a.output)).resolve()
    with ThreadPoolExecutor(max_workers=min(a.jobs,len(callings))) as pool:results=list(pool.map(lambda c:run(exe,c,verified[c],output,a.timeout),callings))
    (output/"summary.json").write_text(json.dumps({"engine":engine,"stage":"lebellia_earned_entry","prior_manifest_sha256":digest(a.manifest),"cases":results},indent=2),encoding="utf8")
    print(f"{sum(r['status']=='PASS' for r in results)}/{len(results)} passed; {output}")
    return 0 if all(r["status"]=="PASS" for r in results) else 1

if __name__=="__main__":raise SystemExit(main())
