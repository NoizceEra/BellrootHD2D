#!/usr/bin/env python3
"""Continue previously certified Other Bells saves, never edit an input save.

Manifest records are hash-pinned paths relative to --source-root, using the
Other Bells evidence manifest schema (cases[].case/log/log_sha256/save/
save_sha256). Each original log must independently pass the existing earned
classifier. New isolated profiles are used for all actual continuation runs.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from run_earned_callings import CALLINGS, STARTER_GEAR, classify_case as prior_case
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT = Path(__file__).resolve().parents[1]
MARKER = "CHORUS_QA_RESULT "
STAGES = ("gauges_ropes", "chorus", "crossing")
STEPS = ("gauges", "ropes", "orchard", "table_ask", "table_memories", "table_lay", "table_seat", "table_supper")
DONE_KEYS = ("chimecross_rain_gauges", "chimecross_bell_ropes", "chimecross_orchard_watch", "chimecross_table_asked", "chimecross_table_memories", "chimecross_table_laid", "chimecross_table_place", "chimecross_table_supper")
BELLS = ["rimewarden", "fogwarden", "stormwarden"]
FINALE = ["m24_watch", "m24_lantern"]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def confined(root, relative):
    path = (root / relative).resolve(strict=True)
    if not path.is_relative_to(root.resolve()) or not path.is_file():
        raise ValueError("Input path must be a file within explicit QA source root")
    return path


def inspect_input(entry, source_root, calling):
    """Revalidate real prior output and exact immutable save rather than trust flags alone."""
    log, save = (confined(source_root, entry[key]) for key in ("log", "save"))
    if save.name != f"earned-otherbells-{calling}.json" or digest(log) != entry["log_sha256"] or digest(save) != entry["save_sha256"]:
        raise ValueError("Prior log/save identity mismatch")
    prior = prior_case(log.read_text(encoding="utf-8", errors="replace"), entry["case"]["exit"], calling, "otherbells")
    if prior["status"] != "PASS" or prior["report"] != entry["case"]["report"]:
        raise ValueError("Previous earned receipt failed strict reclassification")
    data = json.loads(save.read_bytes())
    flags = data["flags"]
    if not (data["class"] == calling and data["level"] == prior["report"]["level"] and data["xp"] == prior["report"]["xp"]
            and flags["bells_restored"] == BELLS and flags["done"] is True and flags["chorus"] is False
            and flags["gear"] == prior["report"]["gear"] and flags["companion"] == "drizzlet"
            and not any(k in flags.get("chests", []) for k in DONE_KEYS)):
        raise ValueError("Prior save not at exact Other Bells handoff")
    return save, entry["save_sha256"], data


def classify(text, code, calling, stage, input_sha, output_save):
    result = {"calling": calling, "stage": stage, "exit": code, "status": "FAIL"}
    markers = [line[len(MARKER):] for line in text.splitlines() if line.startswith(MARKER)]
    try:
        r = json.loads(markers[0]) if len(markers)==1 else {}
    except (ValueError, TypeError):
        r = {}
    if not isinstance(r, dict):
        return result
    result["report"] = r
    gear = r.get("gear")
    expected = list(STEPS[:2] if stage=="gauges_ropes" else STEPS)
    def pos_int(key):
        return type(r.get(key)) is int and r[key]>0
    def quest_done(data,q):
        return data.get("quests",{}).get(q,{}).get("done") is True
    if code != 0 or stage not in STAGES or r.get("stage") != stage or r.get("calling") != calling or r.get("input_sha256") != input_sha or r.get("passed") is not True or r.get("alive") is not True or r.get("failures") != 0 or type(r.get("failures")) is not int or not pos_int("checks") or not pos_int("visited") or not pos_int("level") or r.get("steps") != expected or r.get("bells") != BELLS or r.get("companion") != "drizzlet" or not isinstance(gear,dict) or (gear.get("weapon"),gear.get("armour")) != STARTER_GEAR.get(calling) or FAIL_RE.search(text) or STRICT_SCRIPT_ERROR_RE.search(text):
        return result
    expected_choice="open" if calling in ("bow","windhook") else "road"
    if stage=="gauges_ropes":
        if r.get("objective")!="The Chorus" or r.get("table_choice") != "" or r.get("orchard_waves") != [] or r.get("orchard_spawned")!=0 or r.get("orchard_defeated")!=0 or r.get("chorus") is not False or r.get("chorus_reward") is not False or r.get("crossing_rewards") != [] or r.get("owed") != "orchard" or r.get("finale") is not False:
            return result
    else:
        if r.get("objective")!=("A Light at the Garden Wall" if stage=="crossing" else "The Last Lantern Watch") or r.get("chorus") is not True or r.get("chorus_reward") is not True or not pos_int("orchard_casts") or r.get("orchard_waves") != [2,3,3] or r.get("orchard_spawned")!=8 or r.get("orchard_defeated")!=8 or r.get("table_choice") != expected_choice or r.get("owed") != "" or r.get("crossing_rewards") != (FINALE if stage=="crossing" else []) or r.get("finale") is not (stage=="crossing"):
            return result
    try:
        data = json.loads(output_save.read_bytes())
        flags = data["flags"]
        chest = flags["chests"]
        done = DONE_KEYS[:2] if stage=="gauges_ropes" else DONE_KEYS
        valid = (data["class"]==calling and data["level"]==r["level"] and data["xp"]==r["xp"] and flags["gear"]==gear
                 and flags["bells_restored"]==BELLS and flags["companion"]=="drizzlet" and flags["chorus"] is (stage!="gauges_ropes")
                 and all(chest.count(k)==1 for k in done) and (all(quest_done(flags,q) for q in FINALE) if stage=="crossing" else not any(quest_done(flags,q) for q in FINALE)))
        if valid and stage!="gauges_ropes":
            valid=chest.count("chimecross_table_place_"+expected_choice)==1 and ("chimecross_table_place_"+("road" if expected_choice=="open" else "open")) not in chest
        if valid and stage=="crossing":
            valid = flags["quests"]["m24_watch"]["n"]>=3
        if valid:
            result["status"]="PASS"
            result["output_save_sha256"]=digest(output_save)
    except (OSError, ValueError, TypeError, KeyError, AttributeError):
        pass
    return result


def run(godot, calling, stage, verified, run_dir, timeout):
    save, sha, data = verified
    scratch=run_dir/calling
    scratch.mkdir()
    for d in ("home","cache","config","data","save","appdata","localappdata"):
        (scratch/d).mkdir()
    new_save=scratch/"save"/"continued.json"
    shutil.copyfile(save,new_save)
    if digest(new_save)!=sha:
        raise ValueError("Copied input hash mismatch")
    env=dict(os.environ,BELLROOT_QA_CALLING=calling,BELLROOT_QA_INPUT_SHA256=sha,
             BELLROOT_QA_CHORUS_STAGE=stage,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_WORLD_URL="off",
             HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),
             LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),
             XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
    log=scratch/"run.log"
    with log.open("wb") as dest:
        try:
            rc=subprocess.run([godot,"--headless","--path",str(ROOT),"--script","res://tools/chimecross_earned_chorus_route.gd","--","--lite","--world-url=off"],env=env,stdout=dest,stderr=subprocess.STDOUT,timeout=timeout).returncode
        except subprocess.TimeoutExpired:
            rc=None
    if digest(save)!=sha:
        raise ValueError("Original save changed; stop certification")
    result=classify(log.read_text(encoding="utf-8",errors="replace"),rc,calling,stage,sha,new_save)
    result.update(log_sha256=digest(log),input_save_sha256=sha)
    print(json.dumps(result),flush=True)
    return result


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot",required=True)
    parser.add_argument("--manifest",type=Path,required=True)
    parser.add_argument("--source-root",type=Path,required=True,help="Explicit QA directory to resolve manifest paths under")
    parser.add_argument("--stage",choices=STAGES,default="crossing")
    parser.add_argument("--calling",action="append",choices=CALLINGS)
    parser.add_argument("--jobs",type=int,choices=range(1,4),default=1)
    parser.add_argument("--output",type=Path)
    parser.add_argument("--timeout",type=int,default=420)
    args=parser.parse_args()
    exe=str(Path(args.godot).resolve())
    engine=subprocess.run([exe,"--version"],capture_output=True,text=True,check=True).stdout.strip()
    if not engine.startswith("4.7.2.stable.official.") or args.timeout<=0:
        parser.error("Pinned official Godot 4.7.2 and positive timeout required")
    manifest=json.loads(args.manifest.read_bytes())
    callings=list(dict.fromkeys(args.calling or CALLINGS))
    verified={}
    for calling in callings:
        entries=[r for r in manifest["cases"] if r["case"]["calling"]==calling]
        if len(entries)!=1:
            parser.error("Require one verified prior receipt per calling")
        verified[calling]=inspect_input(entries[0],args.source_root,calling)
    output=Path(tempfile.mkdtemp(prefix="bellroot_earned_chorus_",dir=args.output)).resolve()
    with ThreadPoolExecutor(max_workers=min(args.jobs,len(callings))) as pool:
        results=list(pool.map(lambda c:run(exe,c,args.stage,verified[c],output,args.timeout),callings))
    (output/"summary.json").write_text(json.dumps({"engine":engine,"stage":args.stage,"prior_manifest_sha256":digest(args.manifest),"cases":results},indent=2),encoding="utf-8")
    print(f"{sum(r['status']=='PASS' for r in results)}/{len(results)} passed; {output}")
    return 0 if all(r["status"]=="PASS" for r in results) else 1


if __name__=="__main__":
    raise SystemExit(main())