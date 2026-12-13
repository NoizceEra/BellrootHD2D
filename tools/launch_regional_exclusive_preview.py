#!/usr/bin/env python3
"""Launch a throwaway, solo Bellroot enemy playtest without touching campaign saves."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
FLAGS = ("--qa-world-tree-saga", "--qa-underroot-charter", "--qa-underroot-routes",
         "--qa-underroot-deep-combat", "--qa-underroot-persistence", "--qa-great-plains",
         "--regional-exclusive-preview")

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("encounter", choices=(
        "marmot", "choir", "sailwhorl", "willowsnap_gharial", "spoutling_gargoyle", "rushclaw_grazer",
        "candlecap_mole", "hushdraft_fennec", "reedglass_strider", "marchbox", "fossilfern_titan", "thistlebeard_bison",
        "cobblepeck", "thundercomb_roc", "lilyglass_lurker", "hedge_herald", "veinlight_borewyrm", "prairie_dustcloak",
    ))
    p.add_argument("--kit", choices=("bellstaff", "bow", "blades", "hammer", "windhook"), default="bellstaff")
    p.add_argument("--godot", default=shutil.which("godot") or shutil.which("godot4"))
    p.add_argument("--lite", action="store_true")
    verification = p.add_mutually_exclusive_group()
    verification.add_argument("--check", action="store_true", help="headless launch check")
    verification.add_argument("--combat-check", action="store_true", help="headless real combat and drop check for all Wave 2 and later foes")
    args = p.parse_args()
    if args.combat_check and args.encounter in ("marmot", "choir"):
        p.error("Use the individual Wave 1 combat smokes for that encounter.")
    if not args.godot:
        p.error("Godot 4.7.2 not found; pass --godot with its executable path.")
    if os.environ.get("BELLROOT_WORLD_URL"):
        p.error("Unset BELLROOT_WORLD_URL for the solo preview.")
    with tempfile.TemporaryDirectory(prefix="bellroot-exclusive-pilot-") as temp:
        folder = Path(temp).resolve()
        user = folder / "user-data"
        user.mkdir()
        env = os.environ.copy()
        env["APPDATA" if os.name == "nt" else "XDG_DATA_HOME"] = str(user)
        env["BELLROOT_QA_SAVE_ROOT"] = str(folder)
        env["BELLROOT_EXCLUSIVE_ENCOUNTER"] = args.encounter
        env["BELLROOT_EXCLUSIVE_KIT"] = args.kit
        env["BELLROOT_EXCLUSIVE_CHECK"] = "1" if args.check or args.combat_check else "0"
        env["BELLROOT_EXCLUSIVE_COMBAT_CHECK"] = "1" if args.combat_check else "0"
        cmd = [args.godot]
        if args.check or args.combat_check:
            cmd += ["--headless", "--fixed-fps", "60", "--quit-after", "6500"]
        cmd += ["--path", str(ROOT), "--script", "res://tools/regional_exclusive_preview_start.gd", "--", *FLAGS]
        if args.lite:
            cmd.append("--lite")
        print(f"Bellroot local only: {args.encounter}. Temporary save is discarded when you close it.",flush=True)
        return subprocess.call(cmd, env=env)

if __name__ == "__main__":
    raise SystemExit(main())
