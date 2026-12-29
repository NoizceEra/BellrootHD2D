"""Independent verification of an actually earned tagged Night Shift route."""
import argparse, hashlib, json, os, pathlib, shutil, subprocess
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT=pathlib.Path(__file__).resolve().parents[1]
INPUT="dd8403b8e438c31587dd176ecfe5c48fef9f112dd127eae33a21a6f8fcfd1a9c"
MARKER="EARNED_NIGHT_SHIFT "
GROUPS=[("underroot_night_asked",[1]),("underroot_night_gathered",[1,2,3]),("underroot_night_round",[1,2,3,4]),("underroot_night_stones",[2,1,3,4]),("underroot_night_draught",[1]),("underroot_night_watch",[1,2,"chair"]),("underroot_night_hatched",[1])]
NIGHT_KEYS=[k for prefix,suffix in GROUPS for k in [*(f"{prefix}_{n}" for n in suffix),prefix]]
PROMPTS=["Speak with Nurse Saffra","Ask for the deep blanket","Gather river stones","Find the rota slate","Ask for someone to warm","Ask for someone to turn","Ask for someone to hum","Ask for someone to sit","Read the slate's small print","Bed the flat stone","Bed the round stone","Bed the speckled stone","Bed the apprentice's stone","Ask Ollen about Saffra","Ask the grandmother about Saffra","Give her the chair beside the shelf","Sit with the eggs"]
WAVES=[["snarl","shrill"],["knell","shrill","snarl"]]
BASE_XP={"snarl":60,"shrill":62,"knell":75}
XP=[int(BASE_XP[foe]*(1+0.18*30)) for wave in WAVES for foe in wave]
EARNED=sum(XP)
CHIMES=sum(max(1,int(x*.25)) for x in XP)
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
        "native_success":report.get("passed") is True and report.get("failures")==0 and report.get("alive") is True and type(report.get("checks")) is int and report["checks"]>=180,
        "actual_standalone":report.get("standalone") is True,
        "clean_log":not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text) and not any(l.startswith(("ERROR:","WARNING:","SCRIPT ERROR:")) for l in text.splitlines()),
        "ordered_spots":[s[5:] for s in stages if s.startswith("[E]  ")]==PROMPTS and stages.count("night_draught")==1 and report.get("visited",0)>=55,
        "exact_night_keys":b.get("chests")==a.get("chests",[])+NIGHT_KEYS,
        "prior_ledger":a.get("underroot_expedition")==b.get("underroot_expedition")==report.get("snapshot"),
        "prior_archive":a.get("underroot_unaa")==b.get("underroot_unaa")=={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]} and report.get("records")==b["underroot_unaa"]["records"],
        "stage_once":a.get("underroot_act")==b.get("underroot_act")=={"schema":1,"stage":1,"choice":""} and report.get("vault_stage")==1 and report.get("vault_ready") is True,
        "charter":a.get("underroot_charter")==b.get("underroot_charter")=={"schema":"underroot-charter-v1","accepted":True} and report.get("charter")=="accepted",
        "earned_identity":old["class"]==new["class"]=="bow" and old["builds"]==new["builds"] and a["gear"]==b["gear"] and a["companion"]==b["companion"]==report.get("companion")=="drizzlet",
        "earned_xp":old["level"]==33 and old["xp"]==690 and new["level"]==report.get("level")==34 and new["xp"]==report.get("xp")==690+EARNED-2040,
        "earned_chimes":a["coins"]==7880 and b["coins"]==report.get("coins")==7880+CHIMES,
        "earned_mastery":b["mastery"]==dict(a["mastery"],bow=xp),
        "five_defeats":creatures==expected_creatures,
        "earned_loot":loot_delta.get("shard")==5 and set(optional)<=gear_candidates and all(type(v) in (float,int) and v>0 and int(v)==v for v in optional.values()) and sum(optional.values())<=5 and set(b["gear_seen"])==expected_seen and len(b["gear_seen"])==len(expected_seen),
        "exact_flag_scope":flags in ({"chests","coins","mastery","renaissance","bag"},{"chests","coins","mastery","renaissance","bag","gear_seen"}),
        "exact_top_scope":old.keys()==new.keys() and top<={"_checksum","saved_at","flags","level","xp"},
        "safe_checkpoint":old["pos"]==new["pos"]==[3,8.5],
        "actual_combat":len(battle)==2 and all(battle[i].get("wave")==i+1 and battle[i].get("foes")==len(WAVES[i]) and type(battle[i].get("casts")) is int and battle[i]["casts"]>0 and f"PASS genuine field wave {i+1}" in text and f"PASS actual wave defeated {i+1}" in text for i in range(2)),
        "actual_clue":"PASS read clue without grant" in text,
        "actual_choices":report.get("night_choice")=="chair" and report.get("night_hatch") is True and "PASS actual night watch choice chair" in text,
        "next_gate":report.get("next")=="valves" and "PASS Night Shift earned, warm pipes next, no relay grant" in text,
        "reload":"PASS reload durable Night Shift and stage one" in text and "PASS earned build economy and prior story preserved" in text,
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
    fixture=args.evidence/"earned_night_shift_route.gd";shutil.copyfile(ROOT/"tools"/fixture.name,fixture)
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
