"""Preserve and verify an actual tagged standalone functional Deep Accord route continuation."""
import argparse, hashlib, json, os, pathlib, shutil, subprocess
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT = pathlib.Path(__file__).resolve().parents[1]
INPUT = "c963e29fec7d32d8d9f7a5f339ead60e32f998142c277cb33ae59489b46e4730"
MARKER = "EARNED_ACCORD_ROUTE "

CHARTER={"schema":"underroot-charter-v1","accepted":True}
EVENTS=[["visit","underroot_accord","marl"],["visit","underroot_accord","rook"],["observe","spring"],["visit","underroot_lumenwater","spring"],["craft","accord_lantern"],["visit","underroot_accord","forge"],["visit","underroot_archive","machine"],["visit","underroot_accord","marl"],["spare"],["consume"]]
EXPEDITION={"schema":1,"events":EVENTS,"equipped":{}}
BAG={"reed_fibre":2,"lantern_resin":1,"silt_pearl":2,"rootglass":2,"accord_lantern":1}
UNAA={"schema":1,"records":["boot","accord_ledger"]}
STAGES=["underroot_landing","underroot_refuge","underroot_hushbell","underroot_accord","accord_witness","rat_testimony","underroot_hushbell","underroot_refuge","underroot_lumenwater","lumen_sample","underroot_refuge","underroot_hushbell","underroot_accord","lantern_craft","manual_checkpoint","reload","underroot_landing","underroot_refuge","underroot_hushbell","underroot_accord","underroot_archive","machine_record","underroot_accord","report","repair_key","underroot_archive","unaa_boot","underroot_accord","accord_ledger"]
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()

def classify(source,output,text,code):
    rows=[x[len(MARKER):] for x in text.splitlines() if x.startswith(MARKER)]
    report=json.loads(rows[0]) if len(rows)==1 else {}
    old,new=(json.loads(p.read_bytes()) for p in [source,output])
    a,b=old["flags"],new["flags"]
    changes={k for k in old.keys()|new.keys() if old.get(k)!=new.get(k)}
    flag_changes={k for k in a.keys()|b.keys() if a.get(k)!=b.get(k)}
    criteria={
        "exit":code==0,
        "immutable_input":digest(source)==INPUT==report.get("input_sha256"),
        "one_marker":len(rows)==1,
        "native_success":report.get("passed") is True and report.get("failures")==0 and report.get("alive") is True and type(report.get("checks")) is int and report["checks"]>=95,
        "actual_standalone":report.get("standalone") is True,
        "clean_log":not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text) and not any(l.startswith(("ERROR:","WARNING:","SCRIPT ERROR:")) for l in text.splitlines()),
        "ordered_steps":report.get("stages")==STAGES and type(report.get("visited")) is int and report["visited"]>25,
        "charter_once":a.get("underroot_charter")==b.get("underroot_charter")==CHARTER and report.get("charter")=="accepted",
        "exact_expedition":a.get("underroot_expedition")=={"schema":1,"events":[],"equipped":{}} and b.get("underroot_expedition")==EXPEDITION==report.get("snapshot"),
        "actual_awakened":b.get("underroot_unaa")==UNAA and report.get("actual_unaa_awake") is True and report.get("records")==UNAA["records"] and a.get("underroot_unaa") is None,
        "exact_satchel":report.get("bag")==BAG,
        "exact_story_flags":a["chests"]==b["chests"],
        "progress_value":old["level"]==new["level"]==report.get("level")==33 and old["xp"]==new["xp"]==report.get("xp")==690 and a["coins"]==b["coins"]==report.get("coins")==7880,
        "earned_identity":old["class"]==new["class"]=="bow" and a["gear"]==b["gear"] and a["companion"]==b["companion"]==report.get("companion")=="drizzlet",
        "exact_flag_changes":flag_changes=={"underroot_expedition","underroot_unaa"},
        "exact_top_level":old.keys()==new.keys() and changes<={"_checksum","flags","saved_at"},
        "safe_checkpoint":old["pos"]==new["pos"]==[3,8.5],
        "actual_prompt_and_copy":"PASS actual matching site prompt marl" in text and "PASS actual matching site prompt rook" in text and "PASS actual matching site prompt forge" in text and "PASS actual matching site prompt machine" in text and "PASS gather dialogue identifies separate expedition satchel" in text,
        "checkpoint_and_repeat":"PASS reload restores gathered and crafted satchel" in text and "PASS repeat spring does not grant duplicate materials" in text and "PASS repeat Rook grants no duplicate key" in text,
    }
    return {"status":"PASS" if all(criteria.values()) else "FAIL","exit":code,"criteria":criteria,"report":report,"input_sha256":digest(source),"output_sha256":digest(output),"changed_save_fields":sorted(changes),"changed_flag_fields":sorted(flag_changes)}
def run(args):
    args.evidence.mkdir(parents=True,exist_ok=False)
    src=args.evidence/"input.json";shutil.copyfile(args.save,src)
    if digest(src)!=INPUT: raise ValueError("not the exact earned Bow checkpoint")
    scratch=args.evidence/"bow"
    for d in ("home","appdata","localappdata","cache","config","data","save"):(scratch/d).mkdir(parents=True)
    output=scratch/"save"/"continued.json";shutil.copyfile(src,output)
    env=dict(os.environ,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_WORLD_URL="off",BELLROOT_QA_EXPECT_PROMPTS="candidate",HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
    log=scratch/"run.log"
    fixture=args.evidence/"earned_accord_route.gd";shutil.copyfile(ROOT/"tools"/fixture.name,fixture)
    with log.open("wb") as f:
        try:code=subprocess.run([str(args.exe),"--headless","--main-pack",str(args.pack),"--script",str(fixture),"--","--lite","--world-url=off"],cwd=scratch,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=args.timeout).returncode
        except subprocess.TimeoutExpired:code=None
    rec=classify(src,output,log.read_text(encoding="utf8",errors="replace"),code)
    rec.update(log_sha256=digest(log), pack_sha256=digest(args.pack), exe_sha256=digest(args.exe), fixture_sha256=digest(fixture))
    (args.evidence/"receipt.json").write_text(json.dumps(rec,indent=2),encoding="utf8")
    print(json.dumps(rec),flush=True)
    return 0 if rec["status"]=="PASS" else 1
if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    for k in ("exe","pack","save","evidence"):p.add_argument("--"+k,type=pathlib.Path,required=True)
    p.add_argument("--timeout",type=int,default=1900)
    raise SystemExit(run(p.parse_args()))
