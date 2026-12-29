"""Independent verification of an actually earned tagged warm pipes, hum and Relay Keeper route."""
import argparse, hashlib, json, os, pathlib, shutil, subprocess
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT=pathlib.Path(__file__).resolve().parents[1]
INPUT="d4090cc73649f08c4afb4dc4d4145e65544ecac6656db723925e69de40f9f9df"
MARKER="EARNED_RELAY "
GROUPS=[("underroot_warm_pipes",[1,2,3]),("underroot_hum_named",[1,2,3,"unnamed"])]
KEYS=[k for prefix,suffix in GROUPS for k in [*(f"{prefix}_{n}" for n in suffix),prefix]]
PROMPTS=["Read the posted rhyme","Turn the white wheel","Turn the blue wheel","Turn the red wheel","Ask the grandmother about the hum","Ask the pipe-fitter about the hum","Ask the apprentice about the hum","Leave it unnamed, with all three accounts"]
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def classify(source,output,text,code):
    rows=[x[len(MARKER):] for x in text.splitlines() if x.startswith(MARKER)]
    report=json.loads(rows[0]) if len(rows)==1 else {}
    old,new=(json.loads(p.read_bytes()) for p in [source,output])
    a,b=old["flags"],new["flags"]
    top={k for k in old.keys()|new.keys() if old.get(k)!=new.get(k)}
    flags={k for k in a.keys()|b.keys() if a.get(k)!=b.get(k)}
    battle=report.get("battle",[])
    ledger_a=a["underroot_expedition"]; ledger_b=b["underroot_expedition"]
    delta=ledger_b["events"][len(ledger_a["events"]):]
    criteria={
        "exit":code==0,
        "immutable_input":digest(source)==INPUT==report.get("input_sha256"),
        "one_marker":len(rows)==1,
        "native_success":report.get("passed") is True and report.get("failures")==0 and report.get("alive") is True and type(report.get("checks")) is int and report["checks"]>=60,
        "actual_standalone":report.get("standalone") is True,
        "clean_log":not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text) and not any(l.startswith(("ERROR:","WARNING:","SCRIPT ERROR:")) for l in text.splitlines()),
        "ordered_spots":[s[5:] for s in report.get("stages",[]) if s.startswith("[E]  ")]==PROMPTS and report.get("visited",0)>=20,
        "exact_legwork_keys":b.get("chests")==a.get("chests",[])+KEYS,
        "prior_ledger":ledger_b==report.get("snapshot") and ledger_b["events"][:len(ledger_a["events"])]==ledger_a["events"] and ledger_a["equipped"]==ledger_b["equipped"] and ledger_b["schema"]==ledger_a["schema"],
        "exact_relay_defeat":delta==[["defeat","vault_relay"]],
        "prior_archive":a.get("underroot_unaa")==b.get("underroot_unaa")=={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]} and report.get("records")==b["underroot_unaa"]["records"],
        "stage_once":a.get("underroot_act")=={"schema":1,"stage":1,"choice":""} and b.get("underroot_act")=={"schema":1,"stage":2,"choice":""} and report.get("vault_stage")==2 and report.get("vault_ready") is True,
        "charter":a.get("underroot_charter")==b.get("underroot_charter")=={"schema":"underroot-charter-v1","accepted":True} and report.get("charter")=="accepted",
        "earned_identity":old["class"]==new["class"]=="bow" and old["builds"]==new["builds"] and a["gear"]==b["gear"] and a["companion"]==b["companion"]==report.get("companion")=="drizzlet",
        "earned_xp":old["level"]==new["level"]==report.get("level")==34 and old["xp"]==new["xp"]==report.get("xp")==687,
        "earned_chimes":a["coins"]==b["coins"]==report.get("coins")==8387,
        "earned_mastery":b["mastery"]==a["mastery"],
        "exact_flag_scope":flags=={"chests","underroot_expedition","underroot_act"},
        "exact_top_scope":old.keys()==new.keys() and top<={"_checksum","saved_at","flags"},
        "safe_checkpoint":old["pos"]==new["pos"]==[3,8.5],
        "actual_combat":len(battle)==1 and battle[0].get("foe")=="vault_relay" and battle[0].get("start_hp")==85 and type(battle[0].get("casts")) is int and battle[0]["casts"]>0 and "PASS actual full health Relay Keeper" in text and "PASS actual combat defeats Relay Keeper" in text,
        "actual_clue":"PASS read clue without grant" in text,
        "actual_choices":report.get("name_choice")=="unnamed" and report.get("valves") is True and "PASS actual nursery book choice unnamed" in text and report.get("night_choice")=="chair",
        "next_gate":report.get("next")=="hushers" and "PASS repeat cannot advance, next genuine hushers prerequisite" in text,
        "reload":"PASS reload durable relay and stage two" in text and "PASS earned build economy and prior story preserved" in text,
    }
    return {"status":"PASS" if all(criteria.values()) else "FAIL","exit":code,"criteria":criteria,"report":report,"input_sha256":digest(source),"output_sha256":digest(output),"changed_save_fields":sorted(top),"changed_flag_fields":sorted(flags),"ledger_delta":delta}
def run(args):
    args.evidence.mkdir(parents=True,exist_ok=False)
    src=args.evidence/"input.json";shutil.copyfile(args.save,src)
    if digest(src)!=INPUT: raise ValueError("not the exact earned Bow checkpoint")
    scratch=args.evidence/"bow"
    for d in ("home","appdata","localappdata","cache","config","data","save"):(scratch/d).mkdir(parents=True)
    output=scratch/"save"/"continued.json";shutil.copyfile(src,output)
    env=dict(os.environ,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_WORLD_URL="off",BELLROOT_QA_EXPECT_PROMPTS="candidate",HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
    log=scratch/"run.log"
    fixture=args.evidence/"earned_relay_route.gd";shutil.copyfile(ROOT/"tools"/fixture.name,fixture)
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
