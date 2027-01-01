"""Certify both exact earned borrowed-lamp and long-bridge continuations."""
import argparse, hashlib, json, os, pathlib, shutil, subprocess
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE
ROOT=pathlib.Path(__file__).resolve().parents[1]
INPUT={"preserve":"d00fbe96cdc89abfe3b92155488a8e8d81fef29a93535038a9ee70d20f5586c8","share":"c9083492d0d53d254abc698e661523cb5539dc5b013d6037ecf3e11a2486e26c"}
MARKER="EARNED_BORROWED_LAMP_BRIDGE "
WAVES=[["shrill","shrill"],["snarl","shrill","knell"]]
BASE_XP={"snarl":60,"shrill":62,"knell":75}
ORDER=["fox_scout","owl_liaison","automaton_watch","fox_keeper","courier","owl_watch"]
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def fire_order(choice):return [1,3,2] if choice=="preserve" else [3,1,2]
def expected_keys(choice):
    return ["plains_scout_lamp_1","plains_scout_lamp",*(f"plains_scout_fires_{i}" for i in fire_order(choice)),"plains_scout_fires",*(f"plains_scout_tally_{i}" for i in range(1,5)),"plains_scout_tally","plains_scout_edge_1","plains_scout_edge","plains_bridge_held"]
def classify(source,output,text,code,choice):
    lines=text.splitlines(); rows=[x[len(MARKER):] for x in lines if x.startswith(MARKER)]
    report=json.loads(rows[0]) if len(rows)==1 else {}
    old,new=(json.loads(p.read_bytes()) for p in (source,output)); a,b=old["flags"],new["flags"]
    changed={k for k in a.keys()|b.keys() if a.get(k)!=b.get(k)}
    top={k for k in old.keys()|new.keys() if old.get(k)!=new.get(k)}
    events=report.get("watch_events",[]); ids=[e.get("id") for e in events]
    watch_valid=ids in ([],["thistlebeard_bison"]) and all(e.get("rewarded") is True and e.get("ledger") is True and e.get("hp",1)<=0 for e in events)
    delta=240 if ids==["thistlebeard_bison"] else 0; coin_delta=60 if delta else 0
    expected_bag=dict(a["bag"])
    if delta:expected_bag["thistle_fleece"]=expected_bag.get("thistle_fleece",0)+1
    expected_watch={"schema":1,"cleared":a["plains_watch"]["cleared"]+ids}
    waves=report.get("battle",[])
    wave_valid=len(waves)==2
    for i,row in enumerate(waves):
        if i>=2:wave_valid=False;break
        foes=row.get("foes",[]); lvl=row.get("hero_level",0)
        if not (lvl==38 and row.get("wave")==i+1 and row.get("casts",0)>0 and [f.get("kind") for f in foes]==WAVES[i]):wave_valid=False;continue
        exp=[int(BASE_XP[k]*(1+.18*(lvl-3))) for k in WAVES[i]]
        if [f.get("xp") for f in foes]!=exp or not all(f.get("hp",0)==f.get("max_hp",-1)>0 for f in foes):wave_valid=False
    typed=[json.loads(l[len("RELOAD TYPED "):]) for l in lines if l.startswith("RELOAD TYPED ")]
    stages=["scout_lamp:0",*("scout_fires:"+str(i-1) for i in fire_order(choice)),*("scout_tally:"+str(i) for i in range(4)),"scout_edge:0","bridge_held"]
    criteria={
      "exit":code==0,
      "immutable_input":digest(source)==INPUT[choice]==report.get("input_sha256"),
      "actual_standalone":report.get("standalone") is True,
      "actual_marker":len(rows)==1 and report.get("passed") is True and report.get("failures")==0 and report.get("alive") is True and report.get("checks",0)>=55,
      "clean_log":not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text) and not any(l.startswith(("ERROR:","WARNING:","SCRIPT ERROR:")) for l in lines),
      "same_choice":a["underroot_act"]==b["underroot_act"]=={"schema":1,"stage":4,"choice":choice} and report.get("choice")==report.get("requested")==choice and report.get("vault_stage")==4,
      "records":a["underroot_plains"]==b["underroot_plains"]=={"schema":1,"records":ORDER[:4]} and a["underroot_windgrass"]==b["underroot_windgrass"]=={"schema":1,"records":ORDER[4:]} and report.get("records")==ORDER,
      "actual_camp":"PASS actual Outer Watch camp reload" in lines and report.get("visited",0)>=10 and a["exterior_camp"]==b["exterior_camp"]=="great_plains_frontier" and old["pos"]==new["pos"]==[3,8.5],
      "early_refusal":"PASS bridge refuses before borrowed lamp without state grant" in lines,
      "lamp":"PASS durable spot scout_lamp 0" in lines,
      "fire_circuit":all(f"PASS durable spot scout_fires {i}" in lines for i in range(3)) and "PASS actual partial fire circuit reload" in lines,
      "ordered_tally":all(f"PASS durable spot scout_tally {i}" in lines for i in range(4)) and "PASS out-of-order tally inaccessible" in lines and "PASS actual partial tally reload" in lines,
      "edge":"PASS durable spot scout_edge 0" in lines and "PASS all required watch duties complete; bridge now earned" in lines,
      "actual_stages":report.get("stages")==stages,
      "actual_bridge_waves":wave_valid and all(f"PASS actual bridge wave spawned {i}" in lines and f"PASS actual legal bridge wave defeated {i}" in lines and f"PASS no bridge rewards or premature commit {i}" in lines for i in (1,2)),
      "dawn":"PASS switch dialogue no early dawn grant" in lines and "PASS bridge held exactly once and durably" in lines and "PASS post-bridge repeat idempotent; final report still owed" in lines,
      "exact_chests":b["chests"]==a["chests"]+expected_keys(choice),
      "next_final_report":report.get("current")=="" and report.get("owed")=="" and report.get("bridge_held") is True and report.get("complete") is False,
      "exact_watch":watch_valid and b["plains_watch"]==expected_watch and all(any(id in ln for ln in lines if ln.startswith("WATCH DEFEATED ")) for id in ids),
      "exact_xp":old["level"]==new["level"]==report.get("level")==38 and old["xp"]==1965 and new["xp"]==report.get("xp")==1965+delta,
      "exact_coins":a["coins"]==10887 and b["coins"]==report.get("coins")==10887+coin_delta,
      "exact_loot":b["bag"]==expected_bag and a["mastery"]==b["mastery"] and a["renaissance"]==b["renaissance"] and a["gear_seen"]==b["gear_seen"],
      "same_identity":old["class"]==new["class"]=="bow" and old["builds"]==new["builds"] and a["gear"]==b["gear"] and a["companion"]==b["companion"]=="drizzlet",
      "same_archive":all(a[k]==b[k] for k in ("underroot_unaa","underroot_expedition","testimonies","quests")),
      "durable_reload":typed==[{"camp_expedition_equal":True,"live_equal":True,"disk_general_equal":True,"unchanged_bytes":True}] and "PASS actual Outer Watch checkpoint reload retains choice and durable bridge" in lines and "PASS exact earned save reload; no duplicate rewards" in lines,
      "exact_scope":changed==({"chests"}|({"plains_watch","coins","bag"} if delta else set())) and old.keys()==new.keys() and top<={"_checksum","saved_at","flags","xp"},
    }
    return {"status":"PASS" if all(criteria.values()) else "FAIL","exit":code,"criteria":criteria,"report":report,"input_sha256":digest(source),"output_sha256":digest(output),"changed_save_fields":sorted(top),"changed_flag_fields":sorted(changed)}
def run(args):
    args.evidence.mkdir(parents=True,exist_ok=False)
    results={}
    for choice in args.choices:
        source=args.preserve if choice=="preserve" else args.share
        src=args.evidence/(choice+"-input.json");shutil.copyfile(source,src)
        if digest(src)!=INPUT[choice]:raise ValueError("not the exact earned branch checkpoint")
        scratch=args.evidence/choice
        for d in ("home","appdata","localappdata","cache","config","data","save"):(scratch/d).mkdir(parents=True)
        output=scratch/"save"/"continued.json";shutil.copyfile(src,output)
        env=dict(os.environ,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_QA_CHOICE=choice,BELLROOT_WORLD_URL="off",HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
        log=scratch/"run.log";fixture=scratch/"earned_borrowed_lamp_bridge_route.gd";shutil.copyfile(pathlib.Path(__file__).with_name(fixture.name),fixture)
        with log.open("wb") as f:
            try:code=subprocess.run([str(args.exe),"--headless","--main-pack",str(args.pack),"--script",str(fixture),"--","--lite","--world-url=off"],cwd=scratch,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=args.timeout).returncode
            except subprocess.TimeoutExpired:code=None
        rec=classify(src,output,log.read_text(encoding="utf8",errors="replace"),code,choice)
        rec.update(log_sha256=digest(log),pack_sha256=digest(args.pack),exe_sha256=digest(args.exe),fixture_sha256=digest(fixture))
        (scratch/"receipt.json").write_text(json.dumps(rec,indent=2),encoding="utf8")
        print(json.dumps(rec),flush=True);results[choice]=rec
    same=False
    if len(results)==2:
        preserve,share=(json.loads((args.evidence/c/"save/continued.json").read_bytes()) for c in ("preserve","share"))
        same={x for x in preserve["flags"]["chests"] if x!="plains_scout_book_whole"}=={x for x in share["flags"]["chests"] if x!="plains_scout_book_brief"} and all(preserve["flags"].get(k)==share["flags"].get(k) for k in ("underroot_plains","underroot_windgrass","underroot_unaa","underroot_expedition","gear","companion","exterior_camp")) and preserve["flags"]["underroot_act"]["choice"]=="preserve" and share["flags"]["underroot_act"]["choice"]=="share"
    pair={"status":"PASS" if all(r["status"]=="PASS" for r in results.values()) and (same or len(results)==1) else "FAIL","equivalent_except_choice":same,"branches":results}
    (args.evidence/"receipt.json").write_text(json.dumps(pair,indent=2),encoding="utf8")
    return 0 if pair["status"]=="PASS" else 1
if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    for k in ("exe","pack","preserve","share","evidence"):p.add_argument("--"+k,type=pathlib.Path,required=True)
    p.add_argument("--choices",nargs="+",choices=["preserve","share"],default=["preserve","share"])
    p.add_argument("--timeout",type=int,default=1900)
    raise SystemExit(run(p.parse_args()))
