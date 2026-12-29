#!/usr/bin/env python3
"""Replay the surviving hash-pinned Wave13 Bow through the real survey handoff.

Only synthetic, previously verified campaign QA archives qualify. The other four
Wave16 archives were unavailable; neither granted flags nor reconstructed state
can substitute for earned saves. Every prior stage's raw log and persisted save
is reclassified and chained before the next real gameplay process.
"""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

import run_earned_city_entry as entry
import run_earned_city_council as council
import run_earned_city_record as record
import run_earned_city_rook as rook
from run_earned_chorus import digest, confined
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT = Path(__file__).resolve().parents[1]
INITIAL_SAVE_SHA = "c85040e8c3ee917def0825574c84880c8b8b028506165c3a103d04dec375410d"
INITIAL_LOG_SHA = "b69244d35a8df4c74bcdc595f4361b93c94ee33b06ecfab90558f90c8fc47b6e"
PRIOR_STAGE_INPUT_SHA = "4455cd927022925dd99f7226d678b718f876d01fdaf363251495e26eb5fcf081"
STAGES = (("council", council), ("record", record), ("rook", rook))
MARKER = "CITY_SURVEY_QA_RESULT "

def initial(source):
    save = confined(source, "bow/save/continued.json")
    log = confined(source, "bow/run.log")
    summary = json.loads(confined(source, "summary.json").read_bytes())
    if digest(save) != INITIAL_SAVE_SHA or digest(log) != INITIAL_LOG_SHA:
        raise ValueError("Original earned Wave13 log/save identity mismatch")
    cases = summary.get("cases", [])
    if len(cases) != 1 or cases[0].get("input_save_sha256") != PRIOR_STAGE_INPUT_SHA:
        raise ValueError("Original Wave13 receipt mismatch")
    previous = cases[0]
    checked = entry.classify(log.read_text(encoding="utf8", errors="replace"), previous["exit"], "bow", PRIOR_STAGE_INPUT_SHA, save)
    if checked.get("status") != "PASS" or checked.get("report") != previous.get("report") or checked.get("output_save_sha256") != INITIAL_SAVE_SHA:
        raise ValueError("Original earned Wave13 reclassification failed")
    return save, previous


def verify_replay(source, chain_root, chain_manifest):
    origin, previous = initial(source)
    data = json.loads(chain_manifest.read_bytes())
    rows = data.get("stages", [])
    if [r.get("stage") for r in rows] != [s for s,m in STAGES]:
        raise ValueError("Recovered replay does not contain all three real stages")
    for (stage, module), row in zip(STAGES, rows):
        got = row["case"]
        save = confined(chain_root, f"{stage}/bow/save/continued.json")
        log = confined(chain_root, f"{stage}/bow/run.log")
        sha = digest(origin)
        if sha != row["input_sha256"] or sha != got["input_save_sha256"] or digest(log) != got["log_sha256"] or digest(save) != got["output_save_sha256"]:
            raise ValueError(f"Recovered {stage} hashes mismatch")
        checked = module.classify(log.read_text(encoding="utf8", errors="replace"), got["exit"], "bow", sha, origin, save)
        if checked.get("status") != "PASS" or checked.get("report") != got.get("report") or checked.get("output_save_sha256") != got["output_save_sha256"]:
            raise ValueError(f"Recovered {stage} failed strict reclassification")
        origin = save
    return origin


# Pinned Wave13 Bow enters Lv32, leaves Lv33; night-yard waves spawn player level
# minus 2, so all six authored Discord foes are tier 3 (6% gear roll per kill).
# LootGuide.gear_candidates and Town.drop_gear favour an unowned piece; with
# seven eligible options and at most six kills, no duplicate can be earned.
SURVEY_GEAR = frozenset(("w_bow3", "a_medium3", "head_3", "gloves_3", "boots_3", "ring_3", "amulet_3"))


def survey_gear_delta(old, new):
    a, b = old["flags"], new["flags"]
    before, after = a["bag"], b["bag"]
    expected = dict(before)
    expected["shard"] = expected.get("shard", 0) + 6
    drops = set(after) - set(expected)
    # Exact pinned initial and final level/weapon/armour keep the audited gear
    # tier and affinity contract narrow; this is not a general loot validator.
    eligible = (old["level"] == 32 and new["level"] == 33
                and a["gear"].get("weapon") == "w_bow0"
                and a["gear"].get("armour") == "a_medium0"
                and not (SURVEY_GEAR & (set(before) | set(a["gear"].values()) | set(a.get("bank", {})))))
    units = all(type(after[k]) in (int, float) and after[k] == 1 for k in drops)
    album = a["gear_seen"]
    canonical = sorted(set(album) | drops)
    ok = (eligible and drops <= SURVEY_GEAR and len(drops) <= 6 and units
          and set(album).isdisjoint(SURVEY_GEAR) and album == sorted(set(album))
          and after == {**expected, **dict.fromkeys(drops, 1)}
          and b["gear_seen"] == canonical)
    return ok, sorted(drops)

def classify_survey(text, code, sha, source, output):
    rows = [x[len(MARKER):] for x in text.splitlines() if x.startswith(MARKER)]
    result = {"status":"FAIL", "exit":code, "input_sha256":sha}
    try:
        r = json.loads(rows[0]) if len(rows) == 1 else {}
        old,new = (json.loads(p.read_bytes()) for p in (source,output))
        a,b = old["flags"],new["flags"]
        expected = [f"lebellia_survey_walked_{i}" for i in range(1,4)]+["lebellia_survey_walked"]+[f"lebellia_street_bells_{i}" for i in range(1,5)]+["lebellia_street_bells","lebellia_night_yard_1","lebellia_night_yard"]
        loot_ok, gear_drops = survey_gear_delta(old, new)
        expected_creatures = dict(a["renaissance"]["creatures"])
        for kind, count in {"shrill":3,"snarl":2,"knell":1}.items():
            expected_creatures[kind] = expected_creatures.get(kind, 0) + count
        save_changed = {k for k in old.keys() | new.keys() if old.get(k)!=new.get(k)}
        flags_changed = {k for k in a.keys() | b.keys() if a.get(k)!=b.get(k)}
        checks = {
            "exit_zero":code==0, "one_marker":len(rows)==1,
            "pass":r.get("passed") is True and r.get("failures")==0 and r.get("alive") is True and type(r.get("checks")) is int and r["checks"]>=40,
            "no_diag":not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text),
            "expected_steps":r.get("steps")==["reentry","survey","bells","gatehold"],
            "gated":r.get("denied_survey") is True,
            "puzzles":r.get("survey_order")==[0,1,2] and r.get("bell_counts")==[0,1,2,3,4],
            "combat":r.get("waves")==[2,2,2] and r.get("spawned")==r.get("defeated")==6 and r.get("hold_casts",0)>0,
            "next":r.get("city_owed")=="northwatch" and r.get("objective")=="III - The Charter of Open Roads",
            "input_exact":r.get("input_sha256")==sha and digest(source)==sha,
            "flags_exact":b["chests"]==a["chests"]+expected,
            "identity":old["class"]==new["class"]==r.get("calling")=="bow",
            "retained":a["gear"]==b["gear"]==r.get("gear") and a["companion"]==b["companion"]==r.get("companion")=="drizzlet" and a["sky"]==b["sky"]==r.get("choice") and a["testimonies"]==b["testimonies"] and all(b["quests"].get(key)==value for key,value in a["quests"].items()),
            "reward_report":new["level"]==r.get("level")==33 and old["xp"]==303 and new["xp"]==r.get("xp")==690 and b["coins"]==r.get("coins") and b["coins"]==a["coins"]+590,
            "earned_loot_only":loot_ok and b["renaissance"]=={**a["renaissance"],"creatures":expected_creatures} and b["mastery"].get("bow",0)>a["mastery"].get("bow",0) and {k:v for k,v in a["mastery"].items() if k!="bow"}=={k:v for k,v in b["mastery"].items() if k!="bow"},
            "no_unrelated_state":set(old)==set(new) and set(a)==set(b) and save_changed <= {"_checksum","flags","level","saved_at","xp","pos"} and flags_changed == ({"bag","chests","coins","mastery","renaissance"} | ({"gear_seen"} if gear_drops else set())),
            "location":(float(new["pos"][0])-3)**2+(float(new["pos"][1])-8.5)**2<.09,
        }
        result.update(report=r, criteria=checks, gear_drops=gear_drops, flags_added=b["chests"][len(a["chests"]):], changed_save_fields=[k for k in old if old[k]!=new.get(k)], changed_flag_fields=[k for k in a if a[k]!=b.get(k)], output_sha256=digest(output))
        if all(checks.values()):result["status"]="PASS"
    except (ValueError,TypeError,KeyError,AttributeError,OSError,IndexError):pass
    return result


def run_survey(exe, source, root, timeout):
    sha = digest(source); scratch=root/"survey"/"bow"; scratch.mkdir(parents=True)
    for d in ("home","cache","config","data","save","appdata","localappdata"):(scratch/d).mkdir()
    output=scratch/"save"/"continued.json";shutil.copyfile(source,output)
    if digest(output)!=sha:raise ValueError("Copied input hash mismatch")
    log=scratch/"run.log"
    env=dict(os.environ,BELLROOT_QA_CALLING="bow",BELLROOT_QA_INPUT_SHA256=sha,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_WORLD_URL="off",HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
    with log.open("wb") as f:
        try:rc=subprocess.run([exe,"--headless","--path",str(ROOT),"--script","res://tools/lebellia_earned_survey_route.gd","--","--lite","--world-url=off"],env=env,stdout=f,stderr=subprocess.STDOUT,timeout=timeout).returncode
        except subprocess.TimeoutExpired:rc=None
    if digest(source)!=sha:raise ValueError("Original input mutated")
    result=classify_survey(log.read_text(encoding="utf8",errors="replace"),rc,sha,source,output)
    result["log_sha256"]=digest(log)
    return result


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--godot",required=True);p.add_argument("--source",type=Path,required=True);p.add_argument("--output",type=Path,required=True);p.add_argument("--timeout",type=int,default=660)
    p.add_argument("--chain-root",type=Path);p.add_argument("--chain-manifest",type=Path);p.add_argument("--chain-sha")
    a=p.parse_args()
    if len({bool(a.chain_root),bool(a.chain_manifest),bool(a.chain_sha)})!=1 or a.timeout<=0:p.error("All or none of recovery root, manifest and exact SHA; positive timeout")
    if a.chain_manifest and digest(a.chain_manifest)!=a.chain_sha:p.error("Recovered chain manifest SHA mismatch")
    exe=str(Path(a.godot).resolve());engine=subprocess.check_output([exe,"--version"],text=True).strip()
    if engine!="4.7.2.stable.official.ed1daf0bf":p.error("Pinned official Godot required")
    root=Path(tempfile.mkdtemp(prefix="bellroot_earned_recovered_survey_",dir=a.output)).resolve()
    origin,previous=initial(a.source)
    results={"engine":engine,"input_wave13":{"save_sha256":INITIAL_SAVE_SHA,"log_sha256":INITIAL_LOG_SHA,"case":previous},"stages":[]}
    if a.chain_root:
        origin=verify_replay(a.source,a.chain_root,a.chain_manifest)
        results["recovered_chain_sha256"]=digest(a.chain_manifest)
        results["stages"]=json.loads(a.chain_manifest.read_bytes())["stages"]
    else:
        for stage,module in STAGES:
            d=root/stage;d.mkdir();sha=digest(origin)
            got=module.run(exe,"bow",(origin,sha),d,a.timeout)
            results["stages"].append({"stage":stage,"input_sha256":sha,"case":got})
            (root/"RECOVERED_BOW_CHAIN.json").write_text(json.dumps(results,indent=2),encoding="utf8")
            if got["status"]!="PASS":return 1
            origin=d/"bow/save/continued.json"
    results["survey"]=run_survey(exe,origin,root,a.timeout)
    (root/"SURVEY_EVIDENCE.json").write_text(json.dumps(results,indent=2),encoding="utf8")
    print(json.dumps(results["survey"]));print(root)
    return 0 if results["survey"]["status"]=="PASS" else 1
if __name__=="__main__":raise SystemExit(main())
