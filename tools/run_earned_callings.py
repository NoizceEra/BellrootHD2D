#!/usr/bin/env python3
"""Run the no-grant Chimecross opening for each starting calling in fresh profiles.

Each run gets a disposable, previously nonexistent save path and an isolated XDG
profile; never use a real character or publish a result as campaign certification.
The simulation is headless/speeded up, not a device or browser benchmark.
"""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile

from run_smokes import FAIL_RE

ROOT = Path(__file__).resolve().parents[1]
CALLINGS = ("bellstaff", "bow", "blades", "hammer", "windhook")
MARKER = "CALLINGS_QA_RESULT "


def classify_case(text, code, calling):
    records = [line[len(MARKER):] for line in text.splitlines() if line.startswith(MARKER)]
    result = {"calling": calling, "exit": code, "status": "FAIL"}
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
        # A process exit or generic PASS line is insufficient; also require
        # concrete, coherent earned outcome evidence from this exact calling.
        if (code == 0 and report.get("calling") == calling
                and report.get("passed") is True and report.get("alive") is True
                and type(report.get("failures")) is int and report["failures"] == 0
                and integer("checks", 1) and integer("level", 2)
                and integer("kills", 4) and integer("wood", 1)
                and isinstance(casts, list) and len(casts) == 4
                and all(type(c) is int and c >= 0 for c in casts) and casts[0] > 0
                and isinstance(report.get("gear"), dict) and not FAIL_RE.search(text)):
            result["status"] = "PASS"
    return result


def run(godot, calling, run_dir, timeout):
    scratch = run_dir / calling
    scratch.mkdir()
    for kind in ("cache", "config", "data", "save", "appdata", "localappdata"):
        (scratch / kind).mkdir()
    env = dict(os.environ, BELLROOT_QA_CALLING=calling,
               BELLROOT_QA_SAVE_ROOT=str(scratch / "save"),
               XDG_CACHE_HOME=str(scratch / "cache"),
               XDG_CONFIG_HOME=str(scratch / "config"),
               XDG_DATA_HOME=str(scratch / "data"),
               APPDATA=str(scratch / "appdata"),
               LOCALAPPDATA=str(scratch / "localappdata"))
    env.pop("BELLROOT_WORLD_URL", None)
    try:
        p = subprocess.run([godot, "--headless", "--path", str(ROOT),
                            "--script", "res://tools/chimecross_earned_callings_smoke.gd",
                            "--", "--lite", "--world-url=off"], capture_output=True, text=True,
                           timeout=timeout, env=env)
        text, code = p.stdout + p.stderr, p.returncode
    except subprocess.TimeoutExpired as exc:
        def decode(s):
            return s.decode(errors="replace") if isinstance(s, bytes) else (s or "")
        text, code = decode(exc.stdout) + decode(exc.stderr), None
    (scratch / "run.log").write_text(text, errors="replace")
    result = classify_case(text, code, calling)
    print(json.dumps(result), flush=True)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", required=True, help="Pinned Godot 4.7.2 binary")
    parser.add_argument("--calling", action="append", choices=CALLINGS)
    parser.add_argument("--output", type=Path, help="Parent directory for a new isolated run")
    parser.add_argument("--timeout", type=int, default=200, help="Per-case timeout seconds")
    args = parser.parse_args()
    godot = str(Path(args.godot).resolve())
    engine = subprocess.run([godot, "--version"], capture_output=True, text=True, check=True)
    version = engine.stdout.strip()
    if not version.startswith("4.7.2.stable.official."):
        parser.error("Pinned official Godot 4.7.2 required, got " + version)
    output = tempfile.mkdtemp(prefix="bellroot_earned_callings_", dir=args.output)
    run_dir = Path(output).resolve()
    rows = [run(godot, c, run_dir, args.timeout) for c in dict.fromkeys(args.calling or CALLINGS)]
    (run_dir / "summary.json").write_text(json.dumps({"engine": version, "cases": rows}, indent=2))
    print(f"{sum(r['status'] == 'PASS' for r in rows)}/{len(rows)} passed; {run_dir}")
    return 0 if all(r["status"] == "PASS" for r in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())
