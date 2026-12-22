#!/usr/bin/env python3
"""Cross-platform runner for Bellroot's tools/*_smoke.gd SceneTree smokes.

Generalizes tools/run_cloudgrove_smokes.ps1 (24 smokes, Windows-only) to all
smokes on any OS. Each smoke runs headless with an isolated
BELLROOT_QA_SAVE_ROOT and no BELLROOT_WORLD_URL, so QA saves never touch a
player profile or a shared world.

Result classification (exit codes are the contract; output is a cross-check):
  PASS    exit 0 and no FAIL / SCRIPT ERROR / "failures: N>0" in output
  SKIP    exit 2 (the smokes' environmental gate, e.g. a missing fixture or
          an unset QA root) with no failure markers in output -- reported,
          never silently counted as a pass. Failure markers win over exit 2:
          a smoke that quit(failures) with exactly 2 failures used to land
          here and the run still exited 0.
  FAIL    any other exit, or failure markers despite exit 0/2
  TIMEOUT exceeded --timeout; counts as a failure unless --timeout-ok

Usage:
  python3 tools/run_smokes.py --list
  python3 tools/run_smokes.py --filter 'underroot_*' --timeout 180
  python3 tools/run_smokes.py --shard 1/4 --json build/qa/smokes-1.json
  python3 tools/run_smokes.py --batch tools/qa_batches/core_qa.txt
Batch files (orphan burn-down, #780): one smoke stem per line,
# comments and blanks ignored; see tools/qa_batches/.
Godot binary: --godot, else $BELLROOT_GODOT, else $GODOT, else `godot` on PATH.
Exit code: 0 when nothing FAILed (SKIPs allowed), 1 otherwise, 2 on usage error.
"""
import argparse
import fnmatch
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# Failure markers as the smokes actually print them: "FAIL ...", "X_FAIL:",
# "failures: 2", "2 failure(s)", "FAILURES 2". "0 failures" must not match.
FAIL_RE = re.compile(
    r"SCRIPT ERROR|^FAIL|_FAIL\b|FAIL:|failures?:\s*[1-9]|[1-9]\d* failure\(s\)"
    r"|FAILURES?\s+[1-9]", re.M)
RESULT_RE = re.compile(r"PASS|FAIL|failures")


def discover(patterns):
    names = sorted(p.stem for p in (ROOT / "tools").glob("*_smoke.gd"))
    if patterns:
        names = [n for n in names if any(fnmatch.fnmatch(n, pat) or pat in n for pat in patterns)]
    return names


def load_batch(path):
    """Smoke stems from a batch manifest, order preserved, deduped."""
    names = []
    for line in Path(path).read_text().splitlines():
        name = line.split("#", 1)[0].strip()
        if name.endswith(".gd"):
            name = name[:-3]
        if name and name not in names:
            names.append(name)
    return names


def classify(code, text):
    if FAIL_RE.search(text):
        return "FAIL"
    if code == 2:
        return "SKIP"
    if code == 0:
        return "PASS"
    return "FAIL"


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--godot", default=os.environ.get("BELLROOT_GODOT") or os.environ.get("GODOT") or shutil.which("godot"))
    ap.add_argument("--batch", action="append", default=[], metavar="PATH",
                    help="run smokes listed in a batch manifest (repeatable)")
    ap.add_argument("--filter", action="append", default=[], metavar="GLOB",
                    help="only smokes matching this glob/substring (repeatable)")
    ap.add_argument("--exclude", action="append", default=[], metavar="GLOB")
    ap.add_argument("--shard", metavar="I/N", help="run shard I of N (1-based, for parallel lanes)")
    ap.add_argument("--timeout", type=int, default=150, help="per-smoke timeout seconds (default 150)")
    ap.add_argument("--timeout-ok", action="store_true", help="TIMEOUT does not fail the run (old ps1 behaviour)")
    ap.add_argument("--json", metavar="PATH", help="write a JSON report to PATH")
    ap.add_argument("--list", action="store_true", help="list selected smokes and exit")
    ap.add_argument("--keep-logs", metavar="DIR", help="keep per-smoke logs in DIR (default: temp dir, printed)")
    args = ap.parse_args()

    names = discover(args.filter)
    if args.batch:
        wanted = []
        for batch in args.batch:
            try:
                wanted += [n for n in load_batch(batch) if n not in wanted]
            except OSError as exc:
                ap.error(f"--batch {batch}: {exc}")
        missing = [n for n in wanted if n not in names]
        if missing:
            ap.error(f"--batch references unknown smokes: {', '.join(missing)}")
        names = [n for n in wanted if n in names]
    if args.exclude:
        names = [n for n in names if not any(fnmatch.fnmatch(n, pat) or pat in n for pat in args.exclude)]
    if args.shard:
        try:
            i, n = (int(x) for x in args.shard.split("/"))
            assert 1 <= i <= n
        except (ValueError, AssertionError):
            ap.error("--shard must be I/N with 1 <= I <= N")
        names = names[i - 1::n]
    if args.list:
        print("\n".join(names))
        print(f"{len(names)} smokes selected", file=sys.stderr)
        return 0
    if not names:
        print("no smokes matched", file=sys.stderr)
        return 2
    if not args.godot:
        print("no Godot binary: pass --godot or set BELLROOT_GODOT/GODOT", file=sys.stderr)
        return 2

    log_dir = Path(args.keep_logs) if args.keep_logs else Path(tempfile.mkdtemp(prefix="bellroot_smokes_"))
    log_dir.mkdir(parents=True, exist_ok=True)
    rows = []
    for name in names:
        save_root = log_dir / name / "save"
        save_root.mkdir(parents=True, exist_ok=True)
        env = dict(os.environ, BELLROOT_QA_SAVE_ROOT=str(save_root))
        env.pop("BELLROOT_WORLD_URL", None)
        started = time.monotonic()
        try:
            proc = subprocess.run(
                [args.godot, "--headless", "--path", str(ROOT), "--script", f"res://tools/{name}.gd"],
                capture_output=True, text=True, timeout=args.timeout, env=env)
            code, text = proc.returncode, proc.stdout + proc.stderr
            result = classify(code, text)
        except subprocess.TimeoutExpired as exc:
            code = None
            text = ((exc.stdout or b"").decode(errors="replace") if isinstance(exc.stdout, bytes) else (exc.stdout or ""))
            result = "TIMEOUT"
        secs = round(time.monotonic() - started, 1)
        (log_dir / f"{name}.log").write_text(text, errors="replace")
        lines = [ln.strip() for ln in text.splitlines() if RESULT_RE.search(ln)]
        rows.append({"smoke": name, "exit": code, "result": result, "seconds": secs,
                     "line": lines[-1][:160] if lines else ""})
        print(f"{result:7} {name} ({secs}s) {rows[-1]['line']}", flush=True)

    counts = {r: sum(1 for row in rows if row["result"] == r) for r in ("PASS", "FAIL", "SKIP", "TIMEOUT")}
    print(f"{len(rows)} smokes: {counts['PASS']} pass, {counts['FAIL']} fail, "
          f"{counts['SKIP']} skip, {counts['TIMEOUT']} timeout. Logs: {log_dir}")
    if args.json:
        out = Path(args.json)
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(json.dumps({"counts": counts, "rows": rows}, indent=1))
    failed = counts["FAIL"] + (0 if args.timeout_ok else counts["TIMEOUT"])
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
