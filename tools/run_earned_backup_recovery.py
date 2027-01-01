"""Actual isolated tagged-native recovery matrix for exact Wave35 earned QA saves.

No imported player saves or flags. Inputs are specific verified synthetic
checkpoints; scratch contains all corrupted/committed test files. Baseline
is expected to fail only exterior title-region/tooltip assertions.
"""
import argparse, hashlib, json, os, pathlib, subprocess, sys
INPUTS={"bellstaff":("d93e93d05aef21ac04d42c5e87419dfec93c2a2f2791bd10eb5468a1fc82b221","2655bf901051563ac32728dc1643852cceeaedfd9708258b9ff8ad88ad24bc6d"),"blades":("dc07c3270c8dbbbdb926c8f29e41d7b0c9e923672f9d8a3abce038657ead337d","5fbbddaa8aeb3e7c158e79fb35d7715af766875af7730b8a85e2197dffbe7a7c"),"hammer":("41b7a60dca61d657da02399d33045da9f174b290d3c20ba19f3193cec3738e72","54e5380be0554afe9d9b037194118bddd3322ffe1b7141d7fa3c7789ea6643ec"),"windhook":("64fd2549750291619fb702dcd1ac97943c77dfd886a19af1384d60334f303332","54f24673e776af07b62df0b63349fd6f99aca0dffbd72ed5682e9b8b4fd211b2")}
STARTER="28b145b18f0d49f7796e7bc3a1a6b66535ea40c2a4a0ed3f105ae1ffd7d92483"
CASES={"bellstaff-truncated":("bellstaff","truncated"),"blades-tampered":("blades","tampered"),"blades-primary":("blades","primary"),"hammer-stage":("hammer","stage"),"windhook-loss":("windhook","loss"),"windhook-primary":("windhook","primary"),"windhook-starter":("windhook","starter")}
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def run(args):
    fixture=pathlib.Path(__file__).with_name("earned_backup_recovery_smoke.gd")
    assert digest(args.pack)==args.pack_sha
    args.evidence.mkdir(parents=True,exist_ok=False)
    out={}
    for name in args.cases or CASES:
        calling,case=CASES[name]
        scratch=args.evidence/name;scratch.mkdir()
        for d in ("home","appdata","localappdata","cache","config","data","save"):(scratch/d).mkdir()
        b=args.inputs/f"{calling}-bridge.json";f=args.inputs/f"{calling}-final.json";starter=args.inputs/"windhook-starter.json"
        assert (digest(b),digest(f))==INPUTS[calling]
        if case=="starter":assert digest(starter)==STARTER
        env=dict(os.environ,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_RECOVERY_CASE=case,BELLROOT_RECOVERY_FINAL=str(f),BELLROOT_RECOVERY_BRIDGE=str(b),BELLROOT_RECOVERY_STARTER=str(starter),BELLROOT_RECOVERY_FINAL_SHA=digest(f),BELLROOT_RECOVERY_BRIDGE_SHA=digest(b),BELLROOT_WORLD_URL="off",HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
        log=scratch/"run.log"
        with log.open("wb") as handle:
            try: code=subprocess.run([str(args.exe),"--headless","--main-pack",str(args.pack),"--script",str(fixture),"--","--lite","--world-url=off"],cwd=scratch,env=env,stdout=handle,stderr=subprocess.STDOUT,timeout=args.timeout).returncode
            except subprocess.TimeoutExpired:code=None
        lines=log.read_text(encoding="utf-8",errors="replace").splitlines()
        reports=[json.loads(l.removeprefix("RECOVERY_RESULT ")) for l in lines if l.startswith("RECOVERY_RESULT ")]
        passes=[l.removeprefix("RECOVERY_PASS ") for l in lines if l.startswith("RECOVERY_PASS ")]
        failures=[l.removeprefix("RECOVERY_FAIL ") for l in lines if l.startswith("RECOVERY_FAIL ")]
        errors=[l for l in lines if l.startswith(("SCRIPT ERROR:","ERROR:","WARNING:")) and l!="WARNING: Bellroot save could not be committed; previous checkpoint retained"]
        titles=[json.loads(l.removeprefix("RECOVERY_TITLE ")) for l in lines if l.startswith("RECOVERY_TITLE ")]
        warn=lines.count("WARNING: Bellroot save could not be committed; previous checkpoint retained")
        expected_failures=["title zone matches actual authored restored exterior camp","actual tooltip identifies recovered exterior destination"] if args.expect_baseline and case not in ("loss","starter") else []
        expected_warn=0 if case in ("loss","starter") else 1
        ok=(len(reports)==1 and reports[0]["case"]==case and reports[0]["checks"]==len(passes)+len(failures) and reports[0]["failures"]==len(failures) and not errors and failures==expected_failures and warn==expected_warn and code==(1 if expected_failures else 0) and (digest(b),digest(f))==INPUTS[calling])
        rec={"status":"PASS" if ok else "FAIL","exit":code,"actual_pass":len(passes),"actual_failures":failures,"errors":errors,"save_warnings":warn,"titles":titles,"report":reports,"fixture_sha256":digest(fixture),"native_sha256":args.pack_sha,"input_bridge_sha256":digest(b),"input_final_sha256":digest(f),"log_sha256":digest(log)}
        (scratch/"receipt.json").write_text(json.dumps(rec,indent=2),encoding="utf-8")
        out[name]=rec;print(name,rec["status"],len(passes),failures,titles,flush=True)
    summary={"status":"PASS" if all(x["status"]=="PASS" for x in out.values()) else "FAIL","cases":out,"actual_passes":sum(x["actual_pass"] for x in out.values()),"expected_baseline_title_failures":sum(len(x["actual_failures"]) for x in out.values())}
    (args.evidence/"matrix.json").write_text(json.dumps(summary,indent=2),encoding="utf-8")
    return 0 if summary["status"]=="PASS" else 1
if __name__=="__main__":
    ap=argparse.ArgumentParser();ap.add_argument("--exe",required=True,type=lambda p:pathlib.Path(p).resolve());ap.add_argument("--pack",required=True,type=lambda p:pathlib.Path(p).resolve());ap.add_argument("--pack-sha",required=True);ap.add_argument("--inputs",required=True,type=lambda p:pathlib.Path(p).resolve());ap.add_argument("--evidence",required=True,type=lambda p:pathlib.Path(p).resolve());ap.add_argument("--cases",nargs="+",choices=list(CASES));ap.add_argument("--expect-baseline",action="store_true");ap.add_argument("--timeout",type=int,default=240);sys.exit(run(ap.parse_args()))
