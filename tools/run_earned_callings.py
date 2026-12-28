#!/usr/bin/env python3
"""Run the no-grant Chimecross route through Homecoming or the Other Bells for each calling.

Each run gets a disposable, previously nonexistent save path and an isolated XDG
profile; never use a real character or publish a result as campaign certification.
The simulation is headless/speeded up, not a device or browser benchmark.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import math
import os
from pathlib import Path
import subprocess
import tempfile

from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT = Path(__file__).resolve().parents[1]
CALLINGS = ("bellstaff", "bow", "blades", "hammer", "windhook")
STAGES = ("opening", "bellsmith", "water", "homecoming", "otherbells")
GUARDIANS = ("rimewarden", "fogwarden", "stormwarden")
MATERIALS = ("wood1", "wood2", "wood3", "silver1", "silver2")
STARTER_GEAR = {
    "bellstaff": ("w_staff0", "a_light0"), "bow": ("w_bow0", "a_medium0"),
    "blades": ("w_sword0", "a_medium0"), "hammer": ("w_hammer0", "a_heavy0"),
    "windhook": ("w_hook0", "a_medium0"),
}
MARKER = "CALLINGS_QA_RESULT "


def classify_case(text, code, calling, stage="opening"):
    records = [line[len(MARKER):] for line in text.splitlines() if line.startswith(MARKER)]
    result = {"calling": calling, "stage": stage, "exit": code, "status": "FAIL"}
    try:
        report = json.loads(records[0]) if len(records) == 1 else {}
    except (ValueError, TypeError):
        report = {}
    if isinstance(report, dict):
        result["report"] = report
        def integer(key, minimum):
            value = report.get(key)
            return type(value) is int and value >= minimum
        casts = report.get("casts_by_slot")
        gear = report.get("gear")
        taken = report.get("taken")
        starter = STARTER_GEAR.get(calling)
        opening_ok = integer("wood", 1) and report.get("rain_bell") is False
        bellsmith_ok = (
            report.get("materials_verified") is True and report.get("durable_bell") is True
            and report.get("rain_bell") is True and integer("wood", 0) and report["wood"] == 0
            and integer("silver", 0) and report["silver"] == 0
            and isinstance(taken, list) and all(taken.count(item) == 1 for item in MATERIALS)
            and integer("potions_bought", 1)
        )
        water_earned = (
            report.get("durable_south") is True and report.get("durable_water") is True
            and report.get("sluices") == ["south", "north"] and report.get("tower_open") is True
        )
        water_ok = water_earned and report.get("warden") is False and report.get("objective") == "The Bell Tower"
        homecoming_ok = (water_earned and report.get("warden") is True and report.get("durable_warden") is True
                         and report.get("homecoming") is True and report.get("durable_homecoming") is True
                         and integer("warden_casts", 1) and type(report.get("warden_start_hp")) in (float, int)
                         and math.isfinite(report["warden_start_hp"]) and report["warden_start_hp"] > 0)
        guardians_ok = (homecoming_ok and report.get("durable_guardians") == list(GUARDIANS)
                        and report.get("chorus") is False and report.get("objective") == "The Chorus"
                        and isinstance(report.get("guardian_casts"), dict)
                        and set(report["guardian_casts"]) == set(GUARDIANS)
                        and all(type(v) is int and v > 0 for v in report["guardian_casts"].values())
                        and isinstance(report.get("guardian_full_hp"), dict)
                        and set(report["guardian_full_hp"]) == set(GUARDIANS)
                        and all(type(v) in (int, float) and 0 < v < math.inf for v in report["guardian_full_hp"].values()))
        stage_ok = (opening_ok if stage == "opening" else
                    bellsmith_ok and (report.get("sluices") == [] if stage == "bellsmith" else (homecoming_ok and report.get("objective") == "The Other Bells") if stage == "homecoming" else guardians_ok if stage == "otherbells" else water_ok))
        # A process exit or generic PASS line is insufficient; also require
        # concrete, coherent earned outcome evidence from this exact calling.
        if (code == 0 and stage in STAGES and report.get("stage") == stage
                and starter is not None and report.get("calling") == calling
                and report.get("passed") is True and report.get("alive") is True
                and report.get("opening_verified") is True
                and type(report.get("failures")) is int and report["failures"] == 0
                and integer("checks", 1) and integer("level", 2)
                and integer("kills", 4)
                and stage_ok
                and isinstance(casts, list) and len(casts) == 4
                and all(type(c) is int and c >= 0 for c in casts) and casts[0] > 0
                and isinstance(gear, dict) and (gear.get("weapon"), gear.get("armour")) == starter
                and report.get("chorling") == "drizzlet" and not FAIL_RE.search(text)
                and not STRICT_SCRIPT_ERROR_RE.search(text)):
            result["status"] = "PASS"
    return result


def run(godot, calling, run_dir, timeout, stage="opening"):
    scratch = run_dir / calling
    scratch.mkdir()
    for kind in ("home", "cache", "config", "data", "save", "appdata", "localappdata"):
        (scratch / kind).mkdir()
    env = dict(os.environ, BELLROOT_QA_CALLING=calling, BELLROOT_QA_STAGE=stage,
               BELLROOT_QA_SAVE_ROOT=str(scratch / "save"),
               XDG_CACHE_HOME=str(scratch / "cache"),
               XDG_CONFIG_HOME=str(scratch / "config"),
               XDG_DATA_HOME=str(scratch / "data"),
               HOME=str(scratch / "home"), USERPROFILE=str(scratch / "home"),
               APPDATA=str(scratch / "appdata"),
               LOCALAPPDATA=str(scratch / "localappdata"))
    env.pop("BELLROOT_WORLD_URL", None)
    # Keep chronological progress on disk even on a timeout or a long walk.
    log = scratch / "run.log"
    with log.open("wb") as out:
        try:
            p = subprocess.run([godot, "--headless", "--path", str(ROOT),
                                "--script", "res://tools/chimecross_earned_callings_smoke.gd",
                                "--", "--lite", "--world-url=off"], stdout=out,
                               stderr=subprocess.STDOUT, timeout=timeout, env=env)
            code = p.returncode
        except subprocess.TimeoutExpired:
            code = None
    text = log.read_text(encoding="utf-8", errors="replace")
    result = classify_case(text, code, calling, stage)
    print(json.dumps(result), flush=True)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", required=True, help="Pinned Godot 4.7.2 binary")
    parser.add_argument("--calling", action="append", choices=CALLINGS)
    parser.add_argument("--jobs", type=int, choices=range(1, 6), default=1, help="Bounded parallel isolated profiles (default serial)")
    parser.add_argument("--stage", choices=STAGES, default="opening", help="Continue a fresh opening through Rain Bell, Water Routes, Warden/Homecoming, or all three Other Bells and durable reload")
    parser.add_argument("--output", type=Path, help="Parent directory for a new isolated run")
    parser.add_argument("--timeout", type=int, help="Per-case timeout seconds (defaults: opening 200, bellsmith 420, water 660, homecoming 900, otherbells 1450)")
    args = parser.parse_args()
    godot = str(Path(args.godot).resolve())
    engine = subprocess.run([godot, "--version"], capture_output=True, text=True, check=True)
    version = engine.stdout.strip()
    if not version.startswith("4.7.2.stable.official."):
        parser.error("Pinned official Godot 4.7.2 required, got " + version)
    output = tempfile.mkdtemp(prefix="bellroot_earned_callings_", dir=args.output)
    run_dir = Path(output).resolve()
    timeout = args.timeout if args.timeout is not None else ({"opening": 200, "bellsmith": 420, "water": 660, "homecoming": 900, "otherbells": 1450}[args.stage])
    if timeout <= 0:
        parser.error("Use a positive timeout")
    callings = list(dict.fromkeys(args.calling or CALLINGS))
    if args.jobs == 1:
        rows = [run(godot, c, run_dir, timeout, args.stage) for c in callings]
    else:
        with ThreadPoolExecutor(max_workers=min(args.jobs, len(callings))) as pool:
            rows = list(pool.map(lambda c: run(godot, c, run_dir, timeout, args.stage), callings))
    (run_dir / "summary.json").write_text(json.dumps({"engine": version, "stage": args.stage, "cases": rows}, indent=2))
    print(f"{sum(r['status'] == 'PASS' for r in rows)}/{len(rows)} passed; {run_dir}")
    return 0 if all(r["status"] == "PASS" for r in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())
