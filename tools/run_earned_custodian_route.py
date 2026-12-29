"""Independent verification of an actually earned tagged Hushers and Custodian route."""
import argparse, hashlib, json, os, pathlib, shutil, subprocess
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT=pathlib.Path(__file__).resolve().parents[1]
INPUT="d0ff66f1854d32c53e320cce3f3ca0e8a2797d264f4c25f1b33586156323d2d7"
MARKER="EARNED_CUSTODIAN "
GROUPS=[("underroot_hush_quieted",[1]),("underroot_air_grates",[3,4,5,2,1]),("underroot_two_voices",[1,2])]
KEYS=[k for prefix,suffix in GROUPS for k in [*(f"{prefix}_{n}" for n in suffix),prefix]]
PROMPTS=["Read the chalked note","Turn the moss grate","Turn the iron grate","Turn the root grate","Hear the one who would keep it","Hear the one who would share it"]
WAVES=[["shrill","knell"],["snarl","snarl"],["knell","shrill","snarl"]]
BASE_XP={"snarl":60,"shrill":62,"knell":75}
LEVEL=34; REMAIN=687; EARNED=0; CHIMES=0
for wave in WAVES:
    xp=[int(BASE_XP[foe]*(1+0.18*(LEVEL-3))) for foe in wave]
    EARNED+=sum(xp); CHIMES+=sum(int(x*.25) for x in xp); REMAIN+=sum(xp)
    while REMAIN>=60+LEVEL*60:
        REMAIN-=60+LEVEL*60; LEVEL+=1
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def classify(source,output,text,code):
    rows=[x[len(MARKER):] for x in text.splitlines() if x.startswith(MARKER)]
    report=json.loads(rows[0]) if len(rows)==1 else {}
    old,new=(json.loads(p.read_bytes()) for p in [source,output])
    a,b=old["flags"],new["flags"]
    top={k for k in old.keys()|new.keys() if old.get(k)!=new.get(k)}
    flags={k for k in a.keys()|b.keys() if a.get(k)!=b.get(k)}
    old_creatures=a["renaissance"]["creatures"]; creatures=b["renaissance"]["creatures"]
    expected_creatures=dict(old_creatures)
    for wave in WAVES:
        for foe in wave:expected_creatures[foe]=expected_creatures.get(foe,0)+1
    old_bag=a["bag"]; bag=b["bag"]
    gear_candidates={"w_bow3","a_medium3","head_3","gloves_3","boots_3","ring_3","amulet_3"}
    loot_delta={k:bag.get(k,0)-old_bag.get(k,0) for k in bag.keys()|old_bag.keys() if bag.get(k,0)!=old_bag.get(k,0)}
    optional={k:v for k,v in loot_delta.items() if k!="shard"}
    expected_seen=set(a["gear_seen"])|set(optional)
    xp=a["mastery"]["bow"]+EARNED
    stages=report.get("stages",[])
    battle=report.get("battle",[])
    criteria={
        "exit":code==0,
        "immutable_input":digest(source)==INPUT==report.get("input_sha256"),
        "one_marker":len(rows)==1,
        "native_success":report.get("passed") is True and report.get("failures")==0 and report.get("alive") is True and type(report.get("checks")) is int and report["checks"]>=90,
        "actual_standalone":report.get("standalone") is True,
        "clean_log":not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text) and not any(l.startswith(("ERROR:","WARNING:","SCRIPT ERROR:")) for l in text.splitlines()),
        "ordered_spots":[s[5:] for s in stages if s.startswith("[E]  ")]==PROMPTS and stages.count("hushers")==1 and report.get("visited",0)>=25,
        "exact_legwork_keys":b.get("chests")==a.get("chests",[])+KEYS,
        "prior_ledger":b["underroot_expedition"]==report.get("snapshot") and b["underroot_expedition"]["events"][:len(a["underroot_expedition"]["events"])]==a["underroot_expedition"]["events"] and b["underroot_expedition"]["equipped"]==a["underroot_expedition"]["equipped"],
        "exact_custodian_defeat":b["underroot_expedition"]["events"][len(a["underroot_expedition"]["events"]):]==[["defeat","vault_custodian"]],
        "prior_archive":a.get("underroot_unaa")==b.get("underroot_unaa")=={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]} and report.get("records")==b["underroot_unaa"]["records"],
        "stage_once":a.get("underroot_act")=={"schema":1,"stage":2,"choice":""} and b.get("underroot_act")=={"schema":1,"stage":3,"choice":""} and report.get("vault_stage")==3 and report.get("vault_ready") is True,
        "charter":a.get("underroot_charter")==b.get("underroot_charter")=={"schema":"underroot-charter-v1","accepted":True} and report.get("charter")=="accepted",
        "earned_identity":old["class"]==new["class"]=="bow" and old["builds"]==new["builds"] and a["gear"]==b["gear"] and a["companion"]==b["companion"]==report.get("companion")=="drizzlet",
        "earned_xp":old["level"]==34 and old["xp"]==687 and new["level"]==report.get("level")==LEVEL and new["xp"]==report.get("xp")==REMAIN,
        "earned_chimes":a["coins"]==8387 and b["coins"]==report.get("coins")==8387+CHIMES,
        "earned_mastery":b["mastery"]==dict(a["mastery"],bow=xp),
        "seven_defeats":creatures==expected_creatures,
        "earned_loot":loot_delta.get("shard")==7 and set(optional)<=gear_candidates and all(type(v) in (float,int) and v>0 and int(v)==v for v in optional.values()) and sum(optional.values())<=7 and set(b["gear_seen"])==expected_seen and len(b["gear_seen"])==len(expected_seen),
        "exact_flag_scope":flags in ({"chests","coins","mastery","renaissance","bag","underroot_expedition","underroot_act"},{"chests","coins","mastery","renaissance","bag","gear_seen","underroot_expedition","underroot_act"}),
        "exact_top_scope":old.keys()==new.keys() and top<={"_checksum","saved_at","flags","level","xp"},
        "safe_checkpoint":old["pos"]==new["pos"]==[3,8.5],
        "actual_combat":len(battle)==4 and all(battle[i].get("wave")==i+1 and battle[i].get("foes")==len(WAVES[i]) and type(battle[i].get("casts")) is int and battle[i]["casts"]>0 and f"PASS genuine field wave {i+1}" in text and f"PASS actual wave defeated {i+1}" in text for i in range(3)) and battle[-1].get("foe")=="vault_custodian" and battle[-1].get("start_hp")==180 and battle[-1].get("casts",0)>0 and "PASS actual combat defeats Vault Custodian" in text,
        "actual_clue":"PASS read clue without grant" in text,
        "actual_choice_gate":report.get("choice")=="" and "PASS actual Custodian opens preserve/share choice" in text and report.get("night_choice")=="chair" and report.get("name_choice")=="unnamed",
        "next_gate":report.get("next")=="" and report.get("hushers") is True and report.get("grates")==5 and report.get("voices")==2 and "PASS heard two voices without Custodian grant" in text,
        "reload":"PASS reload durable Custodian and stage three" in text and "PASS earned build economy and prior story preserved" in text,
    }
    return {"status":"PASS" if all(criteria.values()) else "FAIL","exit":code,"criteria":criteria,"report":report,"input_sha256":digest(source),"output_sha256":digest(output),"changed_save_fields":sorted(top),"changed_flag_fields":sorted(flags)}

def run(args):
    args.evidence.mkdir(parents=True,exist_ok=False)
    src=args.evidence/"input.json";shutil.copyfile(args.save,src)
    if digest(src)!=INPUT: raise ValueError("not the exact earned Bow checkpoint")
    scratch=args.evidence/"bow"
    for d in ("home","appdata","localappdata","cache","config","data","save"):(scratch/d).mkdir(parents=True)
    output=scratch/"save"/"continued.json";shutil.copyfile(src,output)
    env=dict(os.environ,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_WORLD_URL="off",BELLROOT_QA_EXPECT_PROMPTS="candidate",HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
    log=scratch/"run.log"
    fixture=args.evidence/"earned_custodian_route.gd";shutil.copyfile(ROOT/"tools"/fixture.name,fixture)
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
