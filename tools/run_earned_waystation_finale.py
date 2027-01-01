"""Certify both exact earned final Waystation continuations."""
import argparse, hashlib, json, os, pathlib, shutil, subprocess
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE
ROOT=pathlib.Path(__file__).resolve().parents[1]
INPUT={"preserve":"331bf704e04a9df2e99a5bd398ebccf24d056fbaba27a8fcbff027bd1e90b572","share":"a37fe809fbf60f7c7fdeb1459ff8ea80871faffc4610bb8aeffa751c9566f70d"}
MARKER="EARNED_WAYSTATION_FINALE "
ORDER=["fox_scout","owl_liaison","automaton_watch","fox_keeper","courier","owl_watch","waystation"]
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def classify(source,output,text,code,choice):
    lines=text.splitlines(); rows=[x[len(MARKER):] for x in lines if x.startswith(MARKER)]
    report=json.loads(rows[0]) if len(rows)==1 else {}
    old,new=(json.loads(p.read_bytes()) for p in (source,output)); a,b=old["flags"],new["flags"]
    changed={k for k in a.keys()|b.keys() if a.get(k)!=b.get(k)}
    top={k for k in old.keys()|new.keys() if old.get(k)!=new.get(k)}
    events=report.get("watch_events",[])
    criteria={
      "exit":code==0,
      "immutable_input":digest(source)==INPUT[choice]==report.get("input_sha256"),
      "actual_standalone":report.get("standalone") is True,
      "actual_marker":len(rows)==1 and report.get("passed") is True and report.get("failures")==0 and report.get("alive") is True and report.get("checks",0)>=30,
      "clean_log":not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text) and not any(l.startswith(("ERROR:","WARNING:","SCRIPT ERROR:")) and l!="WARNING: Bellroot save could not be committed; previous checkpoint retained" for l in lines) and lines.count("WARNING: Bellroot save could not be committed; previous checkpoint retained")==1,
      "same_choice":a["underroot_act"]==b["underroot_act"]=={"schema":1,"stage":4,"choice":choice} and report.get("choice")==report.get("requested")==choice,
      "records":a["underroot_plains"]==b["underroot_plains"]=={"schema":1,"records":ORDER[:4]} and a["underroot_windgrass"]=={"schema":1,"records":ORDER[4:-1]} and b["underroot_windgrass"]=={"schema":1,"records":ORDER[4:]} and report.get("records")==ORDER,
      "actual_walk":"PASS ordinary walk to reciprocal Windgrass gate" in lines and "PASS ordinary walk to actual Sedge shrine" in lines and "PASS ordinary walk to final Waystation report" in lines and report.get("visited",0)>=3,
      "actual_shrine":all("PASS "+v in lines for v in ("actual visible shrine prompt","actual note prompt","earn Sedge note durably through actual scene","actual shrine repeat prompt","shrine repeat idempotent")),
      "actual_save_failure":"PASS failed final save refuses completion, exact durable checkpoint retained" in lines,
      "actual_finale":"PASS actual earned report completes and opens epilogue only after durable save" in lines and report.get("complete") is True,
      "actual_credits":"PASS actual title, completion and credits" in lines and all("PASS actual chapter card "+v in lines for v in ["The first bell","The inner roads","The charter","The roads that remember","The open sky"]),
      "earned_story":"PASS earned bridge, Sedge reunion, note, companion and UNAA echoes" in lines and "PASS correct choice, unearned optional scene not claimed, local continuation" in lines,
      "actual_glimpse":"PASS ordinary final scene completion durably recorded once" in lines and report.get("glimpse") is True,
      "durable_replay":"PASS repeat Waystation conversation records earned oral history once without replay or rewards" in lines and "PASS actual durable final reload, no forced epilogue" in lines and "PASS actual replay preserves earned ending" in lines and "PASS replay is read-only, glimpse not repeated" in lines,
      "exact_chests":b["chests"]==a["chests"]+["plains_waystation_lantern_seen","story_glimpse_seen"],
      "no_watch_rewards":events==[] and a["plains_watch"]==b["plains_watch"],
      "no_xp":old["level"]==new["level"]==report.get("level")==38 and old["xp"]==new["xp"]==report.get("xp")==1965,
      "no_coins":a["coins"]==b["coins"]==report.get("coins")==10887,
      "no_loot":a["bag"]==b["bag"] and a["mastery"]==b["mastery"],
      "same_identity":old["class"]==new["class"]=="bow" and old["builds"]==new["builds"] and a["gear"]==b["gear"] and a["companion"]==b["companion"]=="drizzlet",
      "same_archive":all(a[k]==b[k] for k in ("underroot_unaa","underroot_expedition","quests")),
      "earned_testimony":b["testimonies"]==a["testimonies"]+["windgrass-waystation"],
      "exact_scope":changed=={"exterior_camp","underroot_windgrass","chests","testimonies"} and b["exterior_camp"]=="great_plains_windgrass" and old.keys()==new.keys() and top<={"_checksum","saved_at","flags"},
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
        log=scratch/"run.log";fixture=scratch/"earned_waystation_finale.gd";shutil.copyfile(pathlib.Path(__file__).with_name(fixture.name),fixture)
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
