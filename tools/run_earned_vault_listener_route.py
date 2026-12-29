"""Preserve and verify an actual tagged standalone earned Vault Listening Sentinel continuation."""
import argparse, hashlib, json, os, pathlib, shutil, subprocess
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT = pathlib.Path(__file__).resolve().parents[1]
INPUT = "ffee7b62b864100c72751d852381375bc2ba3db3797a67cd74a29bf9fa2f1d1b"
MARKER = "EARNED_VAULT_LISTENER "

CHARTER={"schema":"underroot-charter-v1","accepted":True}
EVENTS=[["visit","underroot_accord","marl"],["visit","underroot_accord","rook"],["observe","spring"],["visit","underroot_lumenwater","spring"],["craft","accord_lantern"],["visit","underroot_accord","forge"],["visit","underroot_archive","machine"],["visit","underroot_accord","marl"],["spare"],["consume"]]
EXPEDITION={"schema":1,"events":EVENTS,"equipped":{}}
BAG={"reed_fibre":2,"lantern_resin":1,"silt_pearl":2,"rootglass":2,"accord_lantern":1}
UNAA={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
STAGES=["underroot_landing","underroot_refuge","underroot_hushbell","underroot_refuge","lamp_0","underroot_landing","lamp_1","underroot_refuge","underroot_lumenwater","lamp_2","underroot_archive","underroot_annex","underroot_vault","listener_defeated","listening_hall"]
FOES=["bonewatch","root_husk","sporeling","root_crawler","lantern_moth","brass_revenant","vault_listener"]
DROPS={"bonewatch":"bone_dust","root_husk":"memory_thread"}
LAMPS=["underroot_three_lamps_1","underroot_three_lamps_2","underroot_three_lamps_3","underroot_three_lamps"]
STAGE={"schema":1,"stage":1,"choice":""}
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()

def classify(source,output,text,code):
    rows=[x[len(MARKER):] for x in text.splitlines() if x.startswith(MARKER)]
    report=json.loads(rows[0]) if len(rows)==1 else {}
    old,new=(json.loads(p.read_bytes()) for p in [source,output])
    a,b=old["flags"],new["flags"]
    changes={k for k in old.keys()|new.keys() if old.get(k)!=new.get(k)}
    flag_changes={k for k in a.keys()|b.keys() if a.get(k)!=b.get(k)}
    exp=b.get("underroot_expedition",{})
    suffix=exp.get("events",[])[len(EVENTS):]
    defeated=[e[1] for e in suffix if len(e)==2 and e[0]=="defeat"]
    valid_defeats=len(defeated)==len(suffix)==len(set(defeated)) and all(e in FOES for e in defeated) and "vault_listener" in defeated
    bag=dict(BAG)
    for foe in defeated:
        if foe in DROPS:bag[DROPS[foe]]=bag.get(DROPS[foe],0)+1
    battles=report.get("battle",[])
    criteria={
        "exit":code==0,
        "immutable_input":digest(source)==INPUT==report.get("input_sha256"),
        "one_marker":len(rows)==1,
        "native_success":report.get("passed") is True and report.get("failures")==0 and report.get("alive") is True and type(report.get("checks")) is int and report["checks"]>=60,
        "actual_standalone":report.get("standalone") is True,
        "clean_log":not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text) and not any(l.startswith(("ERROR:","WARNING:","SCRIPT ERROR:")) for l in text.splitlines()),
        "ordered_steps":report.get("stages")==STAGES and type(report.get("visited")) is int and report["visited"]>=20,
        "charter_once":a.get("underroot_charter")==b.get("underroot_charter")==CHARTER and report.get("charter")=="accepted",
        "expedition_prefix":a.get("underroot_expedition")==EXPEDITION and exp.get("events",[])[:len(EVENTS)]==EVENTS and exp.get("schema")==1 and exp.get("equipped")=={} and exp==report.get("snapshot"),
        "actual_defeats":valid_defeats,
        "exact_satchel":report.get("bag")==bag,
        "actual_records":a.get("underroot_unaa")==b.get("underroot_unaa")==UNAA and report.get("records")==UNAA["records"],
        "exact_story_flags":a["chests"]+LAMPS==b["chests"] and report.get("lamps")==3,
        "progress_value":old["level"]==new["level"]==report.get("level")==33 and old["xp"]==new["xp"]==report.get("xp")==690 and a["coins"]==b["coins"]==report.get("coins")==7880,
        "earned_identity":old["class"]==new["class"]=="bow" and a["gear"]==b["gear"] and a["companion"]==b["companion"]==report.get("companion")=="drizzlet",
        "exact_flag_changes":flag_changes=={"underroot_expedition","chests","underroot_act"},
        "exact_top_level":old.keys()==new.keys() and changes<={"_checksum","flags","saved_at"},
        "safe_checkpoint":old["pos"]==new["pos"]==[3,8.5],
        "actual_lamps":all("PASS earned lamp "+name in text and "PASS durable lamp "+name in text for name in ["Refuge lamp","Landing lamp","Water lamp"]),
        "normal_casts":len(battles)==1 and battles[0].get("foe")=="vault_listener" and type(battles[0].get("casts")) is int and battles[0]["casts"]>0 and battles[0].get("start_hp")==55 and battles[0].get("alive") is True and "PASS normal target cycle selects sentinel" in text and "PASS actual combat defeats Listening Sentinel" in text,
        "stage_once":not a.get("underroot_act") and b.get("underroot_act")==STAGE and report.get("vault_ready") is True and report.get("vault_stage")==1 and "PASS repeat cannot advance, next real night prerequisite" in text,
        "night_navigation":"PASS actual stage-one waypoint guides player to Night Shift" in text,
        "durable_reload":"PASS reload durable lamps, Listener and stage one" in text,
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
    fixture=args.evidence/"earned_vault_listener_route.gd";shutil.copyfile(ROOT/"tools"/fixture.name,fixture)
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
