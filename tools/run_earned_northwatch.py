#!/usr/bin/env python3
"""Replay a verified earned Northwatch checkpoint without manufacturing state."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import zipfile

from run_earned_chorus import digest
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT = Path(__file__).resolve().parents[1]
ARCHIVE_SHA = "b4eb27986306a413beb4f73b24fdfa557198b4ad645fc5c0b2c8790e64dd31bf"
SAVE_SHA = "7acb7b915d0e37f24dfd66a9f70e6772a78eed5436060c3c65856dd71b675109"
MARKER = "CITY_NORTHWATCH_QA_RESULT "
FLAGS = ["lebellia_northwatch_road_open", "lebellia_underroot_lift_descended"]

def classify(text, code, source, output):
    result = {"status": "FAIL", "exit": code}
    try:
        rows = [line[len(MARKER):] for line in text.splitlines() if line.startswith(MARKER)]
        report = json.loads(rows[0]) if len(rows) == 1 else {}
        old, new = (json.loads(p.read_bytes()) for p in (source, output))
        a, b = old["flags"], new["flags"]
        changed = {key for key in old.keys() | new.keys() if old.get(key) != new.get(key)}
        flag_changed = {key for key in a.keys() | b.keys() if a.get(key) != b.get(key)}
        distances = report.get("repeat_distances", [])
        checks = {
            "exit_zero": code == 0, "one_marker": len(rows) == 1,
            "genuine_input": digest(source) == SAVE_SHA == report.get("input_sha256"),
            "successful_native": report.get("passed") is True and report.get("failures") == 0 and report.get("alive") is True and type(report.get("checks")) is int and report["checks"] >= 30,
            "no_diagnostics": not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text),
            "steps": report.get("steps") == ["reentry", "northwatch", "lift"],
            "gating": report.get("gated_lift") is True and report.get("city_owed") == "" and report.get("underroot_open") is True and report.get("charter") == "unoffered",
            "narrow_repeat": len(distances) == 2 and all(type(d) in (int, float) and 0 <= d <= 1.1 for d in distances),
            "flags_exact": b["chests"] == a["chests"] + FLAGS and all(b["chests"].count(f) == 1 for f in FLAGS),
            "identity": old["class"] == new["class"] == report.get("calling") == "bow",
            "no_reward": old["level"] == new["level"] == report.get("level") == 33 and old["xp"] == new["xp"] == report.get("xp") == 690 and a["coins"] == b["coins"] == report.get("coins") == 7880,
            "earned_gear": a["gear"] == b["gear"] == report.get("gear") and a["companion"] == b["companion"] == report.get("companion") == "drizzlet" and a["sky"] == b["sky"] == report.get("choice"),
            "only_story_state": old.keys() == new.keys() and a.keys() == b.keys() and changed <= {"_checksum","flags","saved_at"} and flag_changed == {"chests"},
            "mainland_checkpoint": old["pos"] == new["pos"] == [3,8.5],
        }
        result.update(report=report, criteria=checks, output_sha256=digest(output), input_sha256=digest(source), flags_added=b["chests"][len(a["chests"]):], changed_save_fields=sorted(changed), changed_flag_fields=sorted(flag_changed))
        if all(checks.values()):
            result["status"] = "PASS"
    except (ValueError, TypeError, KeyError, AttributeError, OSError, IndexError):
        pass
    return result

def run(exe, archive, evidence, timeout):
    if digest(archive) != ARCHIVE_SHA:
        raise ValueError("Archive hash mismatch")
    evidence.mkdir(parents=True, exist_ok=False)
    with zipfile.ZipFile(archive) as z:
        if z.testzip() is not None:
            raise ValueError("Archive CRC failure")
        (evidence/"input.json").write_bytes(z.read("survey/bow/save/continued.json"))
    src=evidence/"input.json"
    if digest(src) != SAVE_SHA:
        raise ValueError("Earned save hash mismatch")
    scratch=evidence/"bow"
    for d in ("home","cache","config","data","save","appdata","localappdata"):
        (scratch/d).mkdir(parents=True)
    output=scratch/"save"/"continued.json"
    shutil.copyfile(src, output)
    env=dict(os.environ,BELLROOT_QA_CALLING="bow",BELLROOT_QA_INPUT_SHA256=SAVE_SHA,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_WORLD_URL="off",HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
    log=scratch/"run.log"
    with log.open("wb") as f:
        try:
            code=subprocess.run([exe,"--headless","--path",str(ROOT),"--script","res://tools/lebellia_earned_northwatch_route.gd","--","--lite","--world-url=off"],env=env,stdout=f,stderr=subprocess.STDOUT,timeout=timeout).returncode
        except subprocess.TimeoutExpired:
            code=None
    result=classify(log.read_text(encoding="utf8",errors="replace"),code,src,output)
    result["log_sha256"]=digest(log)
    result["archive_sha256"]=digest(archive)
    (evidence/"receipt.json").write_text(json.dumps(result,indent=2),encoding="utf8")
    print(json.dumps(result),flush=True)
    return 0 if result["status"] == "PASS" else 1

if __name__ == "__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", required=True)
    parser.add_argument("--archive", type=Path, required=True)
    parser.add_argument("--evidence", type=Path, required=True)
    parser.add_argument("--timeout", type=int, default=660)
    args=parser.parse_args()
    raise SystemExit(run(args.godot,args.archive.resolve(),args.evidence.resolve(),args.timeout))
