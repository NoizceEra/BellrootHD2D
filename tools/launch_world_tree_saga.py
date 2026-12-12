#!/usr/bin/env python3
"""Launch the isolated native World Tree Saga + existing Outer Realms candidate.
No production connection or normal save modification. No late-game fixture."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess

ROOT=Path(__file__).resolve().parents[1]
FLAGS=["--qa-world-tree-saga","--qa-underroot-charter","--qa-underroot-routes","--qa-underroot-deep-combat","--qa-underroot-persistence","--qa-great-plains"]

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--profile",type=Path,default=Path(os.getenv("LOCALAPPDATA",str(Path.home()/".local/share")))/"Bellroot"/"WorldTreeSaga")
    parser.add_argument("--godot",default=shutil.which("godot") or shutil.which("godot4"))
    parser.add_argument("--lite",action="store_true")
    parser.add_argument("--check",action="store_true",help="run native profile smoke in a fresh temporary folder, not the persistent profile")
    args=parser.parse_args()
    if not args.godot:parser.error("Godot 4 executable not found; pass --godot")
    if os.getenv("BELLROOT_WORLD_URL"):parser.error("Unset BELLROOT_WORLD_URL before starting an isolated campaign")
    env=os.environ.copy()
    if args.check:
        import tempfile
        with tempfile.TemporaryDirectory(prefix="bellroot-campaign-") as tmp:
            env["BELLROOT_QA_SAVE_ROOT"]=str(Path(tmp).resolve())
            return subprocess.call([args.godot,"--headless","--path",str(ROOT),"--script","res://tools/world_tree_saga_profile_smoke.gd","--",*FLAGS,*(["--lite"] if args.lite else [])],env=env)
    profile=args.profile.expanduser().resolve()
    profile.mkdir(parents=True,exist_ok=True)
    env["BELLROOT_QA_SAVE_ROOT"]=str(profile)
    print("Isolated World Tree Saga save:",profile/"underroot-wave03.json",flush=True)
    return subprocess.call([args.godot,"--path",str(ROOT),"--",*FLAGS,*(["--lite"] if args.lite else [])],env=env)

if __name__=="__main__":raise SystemExit(main())
