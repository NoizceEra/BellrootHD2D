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
  python3 tools/run_smokes.py --plan tools/qa_plans/ui_foundation.json
Batch files (orphan burn-down, #780): one smoke stem per line,
# comments and blanks ignored; see tools/qa_batches/.
Plans are strict named launch matrices; they pin the engine version, allow
multiple profiles of one smoke, and any skip/timeout fails the overall gate.
Godot binary: --godot, else $BELLROOT_GODOT, else $GODOT, else `godot` on PATH.
Exit code: 0 when nothing FAILed (SKIPs allowed outside plan mode),
1 otherwise, 2 on usage/configuration error.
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
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# Failure markers as the smokes actually print them: "FAIL ...", "X_FAIL:",
# "failures: 2", "2 failure(s)", "FAILURES 2". "0 failures" must not match.
FAIL_RE = re.compile(
    r"SCRIPT ERROR|^FAIL|_FAIL\b|FAIL:|failures?:\s*[1-9]|[1-9]\d* failure\(s\)"
    r"|FAILURES?\s+[1-9]", re.M)
RESULT_RE = re.compile(r"PASS|FAIL|failures")
# Some Godot script loader failures use an engine ERROR line rather
# than a SCRIPT ERROR line. Strict plans reject those too, without
# conflating unrelated known rendering warnings with script failures.
STRICT_SCRIPT_ERROR_RE = re.compile(
    r"^(?:SCRIPT ERROR:|Parse Error:|ERROR:.*(?:Failed to load script|Parse error))", re.M | re.I)

# Only explicitly offline QA flags known to the game. No URLs, endpoints,
# arbitrary engine flags, or profile/save path arguments can enter a plan.
PLAN_ARGS = {
    "--lite", "--mobile", "--share",
    "--qa-underroot-charter", "--qa-underroot-routes", "--qa-great-plains",
}
CASE_ID_RE = re.compile(r"^[a-z0-9][a-z0-9_-]{0,79}$")
VERSION_RE = re.compile(r"^\d+\.\d+(?:\.\d+)?$")


@dataclass(frozen=True)
class Case:
    name: str
    smoke: str
    display: str = "headless"
    args: tuple = ()
    success: tuple = ()
    forbidden: tuple = ()


def load_plan(path, known_smokes):
    """Validate an exact named offline QA matrix. No partial selection."""
    raw = json.loads(Path(path).read_text(encoding="utf-8"))
    if not isinstance(raw, dict) or set(raw) != {"schema", "godot_version", "cases"} or type(raw["schema"]) is not int or raw["schema"] != 1:
        raise ValueError("plan must have schema=1, godot_version and cases")
    version = raw["godot_version"]
    if not isinstance(version, str) or not VERSION_RE.fullmatch(version):
        raise ValueError("plan godot_version must be a numeric engine version")
    if not isinstance(raw["cases"], list) or not raw["cases"]:
        raise ValueError("plan requires at least one case")
    cases = []
    seen = set()
    for entry in raw["cases"]:
        required = {"name", "smoke", "display", "args", "success"}
        if not isinstance(entry, dict) or set(entry) not in (required, required | {"forbidden"}):
            raise ValueError("each plan case requires name, smoke, display, args, success; optional forbidden")
        name, smoke = entry["name"], entry["smoke"]
        if not isinstance(name, str) or not CASE_ID_RE.fullmatch(name) or name in seen:
            raise ValueError(f"invalid or duplicate case name: {name!r}")
        if not isinstance(smoke, str) or smoke not in known_smokes:
            raise ValueError(f"unknown smoke: {smoke!r}")
        if entry["display"] not in ("headless", "graphical"):
            raise ValueError(f"invalid display mode for {name}")
        flags = entry["args"]
        if not isinstance(flags, list) or any(not isinstance(f, str) or f not in PLAN_ARGS for f in flags):
            raise ValueError(f"unsupported offline QA argument in {name}")
        if len(set(flags)) != len(flags):
            raise ValueError(f"duplicate offline QA argument in {name}")
        success = entry["success"]
        if not isinstance(success, list) or not success or any(
                not isinstance(s, str) or not s.strip() or len(s) > 160 or "\n" in s or "\r" in s
                for s in success):
            raise ValueError(f"missing or invalid completion evidence for {name}")
        if len(set(success)) != len(success):
            raise ValueError(f"duplicate completion evidence in {name}")
        forbidden = entry.get("forbidden", [])
        if not isinstance(forbidden, list) or any(
                not isinstance(s, str) or not s.strip() or len(s) > 160 or "\n" in s or "\r" in s
                for s in forbidden):
            raise ValueError(f"invalid forbidden evidence for {name}")
        if len(set(forbidden)) != len(forbidden) or set(forbidden).intersection(success):
            raise ValueError(f"duplicate or contradictory forbidden evidence in {name}")
        cases.append(Case(name, smoke, entry["display"], tuple(flags), tuple(success), tuple(forbidden)))
        seen.add(name)
    return version, cases


def case_user_args(case, isolated=False):
    # main.gd uses this flag only to select a disposable path before the
    # title UI probes for Continue. A QA save-root alone does not do so.
    return (["--chimecross-playtest"] if isolated else []) + list(case.args)


def case_command(godot, case, root=ROOT, isolated=False):
    args = [godot]
    if case.display == "headless":
        args.append("--headless")
    else:
        # The shipped web game uses the compatibility renderer. This is a
        # native graphical layout proxy, not a web/device performance result.
        args.extend(["--rendering-method", "gl_compatibility", "--audio-driver", "Dummy"])
    args.extend(["--path", str(root), "--script", f"res://tools/{case.smoke}.gd"])
    user_args = case_user_args(case, isolated)
    if user_args:
        args += ["--", *user_args]
    return args


def display_available(env, platform=sys.platform):
    return not platform.startswith("linux") or bool(env.get("DISPLAY") or env.get("WAYLAND_DISPLAY"))


def engine_version(godot):
    proc = subprocess.run([godot, "--version"], capture_output=True, text=True,
                          encoding="utf-8", errors="replace", timeout=30)
    if proc.returncode != 0:
        raise ValueError("could not read Godot version")
    # The stable version string begins with the numeric version and
    # includes e.g. '.stable.official.<hash>'.
    return proc.stdout.strip()


def matches_engine_version(actual, expected):
    match = re.match(r"^(\d+\.\d+(?:\.\d+)?)(?:\.|$)", actual)
    return bool(match and match.group(1) == expected)


def case_save_environment(log_dir, name, isolated):
    env = dict(os.environ)
    # Reusing --keep-logs must not reuse a previous fixture or save.
    case_root = Path(tempfile.mkdtemp(prefix=f"{name}_", dir=log_dir))
    save_root = case_root / "save"
    save_root.mkdir()
    env["BELLROOT_QA_SAVE_ROOT"] = str(save_root)
    env.pop("BELLROOT_WORLD_URL", None)
    if isolated:
        # Legacy smoke scripts sometimes use user:// for local options or
        # disposable saves. Separate native user-data/config/cache roots
        # as well as the explicit QA save root; never read live credentials.
        for key, subdir in (
            ("XDG_DATA_HOME", "xdg_data"), ("XDG_CONFIG_HOME", "xdg_config"),
            ("XDG_CACHE_HOME", "xdg_cache"), ("APPDATA", "appdata"),
            ("LOCALAPPDATA", "localappdata"),
        ):
            folder = case_root / subdir
            folder.mkdir()
            env[key] = str(folder)
        home = case_root / "home"
        home.mkdir()
        env["HOME"] = str(home)
        env["USERPROFILE"] = str(home)
    return env, save_root


def failed_count(counts, strict, timeout_ok=False):
    return counts["FAIL"] + (0 if timeout_ok and not strict else counts["TIMEOUT"]) + (counts["SKIP"] if strict else 0)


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
    ap.add_argument("--plan", metavar="PATH",
                    help="strict pinned-engine named QA plan; every case must pass")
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

    strict = bool(args.plan)
    if strict and (args.batch or args.filter or args.exclude or args.shard or args.timeout_ok):
        ap.error("--plan is an exact gate and cannot be combined with partial selection or --timeout-ok")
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
    version = None
    if strict:
        try:
            expected_version, cases = load_plan(args.plan, set(names))
        except (ValueError, OSError) as exc:
            ap.error(f"--plan {args.plan}: {exc}")
    else:
        cases = [Case(name, name) for name in names]
    if args.list:
        if strict:
            for case in cases:
                print(f"{case.name}: {case.smoke} [{case.display}] {' '.join(case_user_args(case, isolated=True))}")
        else:
            print("\n".join(names))
        print(f"{len(cases)} cases selected" if strict else f"{len(names)} smokes selected", file=sys.stderr)
        return 0
    if not cases:
        print("no smokes matched", file=sys.stderr)
        return 2
    if not args.godot:
        print("no Godot binary: pass --godot or set BELLROOT_GODOT/GODOT", file=sys.stderr)
        return 2

    if strict:
        try:
            version = engine_version(args.godot)
        except (OSError, ValueError, subprocess.SubprocessError) as exc:
            ap.error(f"cannot verify Godot version: {exc}")
        if not matches_engine_version(version, expected_version):
            ap.error(f"plan requires Godot {expected_version}, got {version}")
        print(f"Strict QA: {len(cases)} cases, Godot {version}; skips and timeouts fail")
    log_dir = (Path(args.keep_logs) if args.keep_logs else Path(tempfile.mkdtemp(prefix="bellroot_smokes_"))).resolve()
    log_dir.mkdir(parents=True, exist_ok=True)
    rows = []
    for case in cases:
        name = case.name
        env, save_root = case_save_environment(log_dir, name, strict)
        started = time.monotonic()
        if case.display == "graphical" and not display_available(env):
            code, result, text = None, "SKIP", "Graphical case requires a real or virtual display; no display available. SKIP"
        else:
            try:
                proc = subprocess.run(
                    case_command(args.godot, case, isolated=strict),
                    capture_output=True, text=True, encoding="utf-8", errors="replace",
                    timeout=args.timeout, env=env)
                code, text = proc.returncode, proc.stdout + proc.stderr
                result = classify(code, text)
                if strict and STRICT_SCRIPT_ERROR_RE.search(text):
                    result = "FAIL"
                    text += "\nFAIL: Godot script/load error detected\n"
                if strict and result == "PASS":
                    observed_forbidden = [s for s in case.forbidden if s in text]
                    if observed_forbidden:
                        result = "FAIL"
                        text += f"\nFAIL: forbidden evidence observed: {observed_forbidden!r}\n"
                if strict and result == "PASS":
                    missing = [s for s in case.success if s not in text]
                    if missing:
                        result = "FAIL"
                        text += f"\nFAIL: completion evidence absent: {missing!r}\n"
            except subprocess.TimeoutExpired as exc:
                code = None
                text = ((exc.stdout or b"").decode(errors="replace") if isinstance(exc.stdout, bytes) else (exc.stdout or ""))
                text += ((exc.stderr or b"").decode(errors="replace") if isinstance(exc.stderr, bytes) else (exc.stderr or ""))
                result = "TIMEOUT"
            except OSError as exc:
                code, result, text = None, "FAIL", f"FAIL: cannot launch Godot: {exc}"
        secs = round(time.monotonic() - started, 1)
        (log_dir / f"{name}.log").write_text(text, encoding="utf-8", errors="replace")
        lines = [ln.strip() for ln in text.splitlines() if RESULT_RE.search(ln)]
        rows.append({"smoke": case.smoke, "exit": code, "result": result, "seconds": secs,
                     "line": lines[-1][:160] if lines else text.strip()[:160] if result != "PASS" else ""})
        if strict:
            rows[-1].update({"case": name, "display": case.display,
                             "args": case_user_args(case, isolated=True),
                             "required_completion": list(case.success),
                             "forbidden_evidence": list(case.forbidden),
                             "save_root": str(save_root), "log": str(log_dir / f"{name}.log")})
        print(f"{result:7} {name} ({secs}s) {rows[-1]['line']}", flush=True)

    counts = {r: sum(1 for row in rows if row["result"] == r) for r in ("PASS", "FAIL", "SKIP", "TIMEOUT")}
    print(f"{len(rows)} {'cases' if strict else 'smokes'}: {counts['PASS']} pass, {counts['FAIL']} fail, "
          f"{counts['SKIP']} skip, {counts['TIMEOUT']} timeout. Logs: {log_dir}")
    if args.json:
        out = Path(args.json)
        out.parent.mkdir(parents=True, exist_ok=True)
        report = {"counts": counts, "rows": rows}
        if strict:
            report.update({"strict": True, "engine_version": version, "plan": str(Path(args.plan).resolve())})
        out.write_text(json.dumps(report, indent=1), encoding="utf-8")
    failed = failed_count(counts, strict, args.timeout_ok)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
