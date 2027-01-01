"""Run both exact earned watch-horn/scout continuations on the tagged native pack."""
import argparse, hashlib, json, os, pathlib, shutil, subprocess
from collections import Counter
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE
ROOT=pathlib.Path(__file__).resolve().parents[1]
INPUT={"preserve":"4fd785d8ba6c411a5f9e7b3347ceaa57d2b8ae26dab3255ee4443adef7c2cf2a","share":"0583d5b73538bb51506ceb77bfcbea24ac39abc379f33a1f9e1464b57703dfbc"}
MARKER="EARNED_WATCH_SCOUT "
ORDER=["fox_scout","owl_liaison","automaton_watch","fox_keeper","courier","owl_watch"]
def expected_keys(choice):
    keys=[*(f"plains_watch_horns_{i}" for i in [2,4,3,5,1]),"plains_watch_horns"]
    for stem,order in [("plains_scout_asked",[1]),("plains_scout_signs",[1,2,3,4]),("plains_scout_whistle",[3,1,4,2]),("plains_scout_hold",[1]),("plains_scout_found",[1])]:
        keys.extend([*(f"{stem}_{i}" for i in order),stem])
    keys.extend(["plains_scout_book_1","plains_scout_book_2","plains_scout_book_"+("whole" if choice=="preserve" else "brief"),"plains_scout_book","plains_scout_fire_1","plains_scout_fire"])
    return keys

WAVES=[["shrill","snarl"],["knell","shrill","shrill"],["snarl","knell"]]
BASE_XP={"snarl":60,"shrill":62,"knell":75}
GEAR={"w_bow3","a_medium3","head_3","gloves_3","boots_3","ring_3","amulet_3"}
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def classify(source,output,text,code,choice):
    rows=[x[len(MARKER):] for x in text.splitlines() if x.startswith(MARKER)]
    report=json.loads(rows[0]) if len(rows)==1 else {}
    old,new=(json.loads(p.read_bytes()) for p in (source,output))
    a,b=old["flags"],new["flags"]
    top={k for k in old.keys()|new.keys() if old.get(k)!=new.get(k)}
    flags={k for k in a.keys()|b.keys() if a.get(k)!=b.get(k)}
    events=report.get("watch_events",[])
    ids=[e.get("id") for e in events]
    watch_valid=ids in ([],["thistlebeard_bison"]) and all(e.get("rewarded") is True and e.get("ledger") is True and e.get("hp",1)<=0 for e in events)
    watch_xp,watch_coins=(240,60) if ids==["thistlebeard_bison"] else (0,0)
    waves=report.get("battle",[])
    lines=text.splitlines()
    watch_marks=[i for i,line in enumerate(lines) if line.startswith("WATCH DEFEATED ")]
    typed_rows=[json.loads(line[len("RELOAD TYPED "):]) for line in lines if line.startswith("RELOAD TYPED ")]
    typed_ok=typed_rows==[{"camp_expedition_equal":True,"live_equal":True,"disk_general_equal":True,"unchanged_bytes":True}]
    earned=coins=0
    wave_valid=len(waves)==len(WAVES)
    for i,row in enumerate(waves):
        if i>=len(WAVES):wave_valid=False;break
        foes=row.get("foes",[])
        lv=row.get("hero_level_at_spawn",0)
        wave_index=next((j for j,line in enumerate(lines) if line==f"PASS genuine field wave {i+1}"),None)
        expected_level=old["level"]
        remaining=old["xp"]+earned+(watch_xp if wave_index is not None and any(j<wave_index for j in watch_marks) else 0)
        while remaining>=60+expected_level*60:
            remaining-=60+expected_level*60;expected_level+=1
        if not (wave_index is not None and lv==expected_level and row.get("wave")==i+1 and row.get("casts",0)>0 and [f.get("kind") for f in foes]==WAVES[i] and 37<=lv<=39):
            wave_valid=False;continue
        xp=[int(BASE_XP[k]*(1+.18*(lv-3))) for k in WAVES[i]]
        if [f.get("xp") for f in foes]!=xp or not all(f.get("hp",0)==f.get("max_hp",-1)>0 for f in foes):wave_valid=False
        earned+=sum(xp);coins+=sum(int(v*.25) for v in xp)
    level=old["level"];xp=old["xp"]+earned+watch_xp
    while xp>=60+level*60:
        xp-=60+level*60;level+=1
    expected_creatures=Counter(a["renaissance"]["creatures"]);expected_creatures.update(k for wave in WAVES for k in wave)
    loot_delta={k:b["bag"].get(k,0)-a["bag"].get(k,0) for k in a["bag"].keys()|b["bag"].keys() if a["bag"].get(k,0)!=b["bag"].get(k,0)}
    gear={k:n for k,n in loot_delta.items() if k not in ("shard","thistle_fleece")}
    expected_seen=set(a["gear_seen"])|set(gear)
    watch_scope={"plains_watch"} if ids else set()
    expected_watch={"schema":1,"cleared":["rushclaw_grazer"]+ids}
    criteria={
      "exit":code==0,
      "immutable_input":digest(source)==INPUT[choice]==report.get("input_sha256"),
      "actual_standalone":report.get("standalone") is True,
      "actual_marker":len(rows)==1 and report.get("passed") is True and report.get("failures")==0 and report.get("alive") is True and report.get("checks",0)>=60,
      "clean_log":not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text) and not any(l.startswith(("ERROR:","WARNING:","SCRIPT ERROR:")) for l in text.splitlines()),
      "same_choice":a.get("underroot_act")==b.get("underroot_act")=={"schema":1,"stage":4,"choice":choice} and report.get("choice")==report.get("requested")==choice and report.get("vault_stage")==4,
      "records":a["underroot_plains"]==b["underroot_plains"]=={"schema":1,"records":ORDER[:4]} and a["underroot_windgrass"]==b["underroot_windgrass"]=={"schema":1,"records":ORDER[4:]} and report.get("records")==ORDER,
      "actual_camp":"PASS actual Outer Watch camp reload" in text and report.get("visited",0)>=10 and a["exterior_camp"]==b["exterior_camp"]=="great_plains_frontier" and old["pos"]==new["pos"]==[3,8.5],
      "horn_clue":"PASS read actual horns clue without grant" in text,
      "horn_reversal":"PASS horn presses reversible; gate still closed" in text and lines.count("PASS durable horn 1")==2,
      "horn_checkpoint":"PASS actual partial horn reload no duplicate" in text,
      "horn_solution":report.get("stages",[])[:5]==["horn:1","horn:1","horn:0","horn:2","horn:4"] and "PASS all five horns sounding; rescue still owed" in text,
      "scout_intro":"PASS scene no early grant scout_ask 0" in text and "PASS durable spot scout_ask 0" in text,
      "trail_negative":"PASS out-of-order trail inaccessible" in text,
      "trail":all(f"PASS scene no early grant scout_signs {i}" in text and f"PASS durable spot scout_signs {i}" in text for i in range(4)),
      "whistle_clue":"PASS read actual scout_whistle clue without grant" in text,
      "whistle_reset":"PASS wrong second whistle resets only whistle keys" in text and "PASS actual whistle reset reload" in text,
      "whistle_solution":report.get("stages",[])[10:15]==["scout_whistle:2","scout_whistle:2","scout_whistle:0","scout_whistle:3","scout_whistle:1"],
      "three_fights":wave_valid and all(f"PASS genuine field wave {i}" in text and f"PASS actual wave defeated {i}" in text and f"PASS scout hold not awarded before conclusion {i}" in text for i in range(1,4)),
      "rescue":"PASS earned and durable scout hold" in text and "PASS scene no early grant scout_found 0" in text and "PASS durable spot scout_found 0" in text,
      "watch_book":all(f"PASS scene no early grant scout_book {i}" in text and f"PASS durable spot scout_book {i}" in text for i in range(2)) and "PASS both watch book viewpoints heard" in text and ("PASS durable watch book choice "+("whole" if choice=="preserve" else "brief")) in text,
      "fire":"PASS scene no early grant scout_fire 0" in text and "PASS durable spot scout_fire 0" in text,
      "exact_chests":b["chests"]==a["chests"]+expected_keys(choice),
      "next_objective":report.get("current")=="scout_lamp" and report.get("complete") is False and "plains_bridge_held" not in b["chests"] and "plains_scout_lamp" not in b["chests"] and "PASS Burdock safely returned; borrowed lamp next; finale remains open" in text,
      "exact_watch":watch_valid and b["plains_watch"]==expected_watch and all(any(id in ln for ln in text.splitlines() if ln.startswith("WATCH DEFEATED ")) for id in ids),
      "exact_xp":old["level"]==37 and old["xp"]==976 and new["level"]==report.get("level")==level and new["xp"]==report.get("xp")==xp,
      "exact_coins":a["coins"]==10073 and b["coins"]==report.get("coins")==a["coins"]+coins+watch_coins,
      "exact_mastery":b["mastery"]==dict(a["mastery"],bow=a["mastery"]["bow"]+earned),
      "exact_creatures":b["renaissance"]["creatures"]==dict(expected_creatures),
      "exact_loot":loot_delta.get("shard")==7 and loot_delta.get("thistle_fleece",0)==len(ids) and set(gear)<=GEAR and all(isinstance(v,(int,float)) and int(v)==v and v>0 for v in gear.values()) and sum(gear.values())<=7 and set(b["gear_seen"])==expected_seen,
      "same_identity":old["class"]==new["class"]=="bow" and old["builds"]==new["builds"] and a["gear"]==b["gear"] and a["companion"]==b["companion"]=="drizzlet",
      "same_archive":a["underroot_unaa"]==b["underroot_unaa"] and a["underroot_expedition"]==b["underroot_expedition"] and a["testimonies"]==b["testimonies"] and a["quests"]==b["quests"],
      "durable_reload":typed_ok and "PASS actual Outer Watch checkpoint reload retains both choice and next borrowed lamp" in text and "PASS exact earned save reload; no duplicate rewards" in text,
      "exact_scope":flags==({"chests","coins","mastery","renaissance","bag"}|watch_scope|({"gear_seen"} if gear else set())) and old.keys()==new.keys() and top<={"_checksum","saved_at","flags","level","xp"},
    }
    return {"status":"PASS" if all(criteria.values()) else "FAIL","exit":code,"criteria":criteria,"report":report,"input_sha256":digest(source),"output_sha256":digest(output),"changed_save_fields":sorted(top),"changed_flag_fields":sorted(flags)}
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
        log=scratch/"run.log";fixture=scratch/"earned_watch_scout_route.gd";shutil.copyfile(pathlib.Path(__file__).with_name(fixture.name),fixture)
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
        same=[x for x in preserve["flags"]["chests"] if x!="plains_scout_book_whole"]==[x for x in share["flags"]["chests"] if x!="plains_scout_book_brief"] and all(preserve["flags"].get(k)==share["flags"].get(k) for k in ("underroot_plains","underroot_windgrass","underroot_unaa","underroot_expedition","gear","companion","exterior_camp")) and preserve["flags"]["underroot_act"]["choice"]=="preserve" and share["flags"]["underroot_act"]["choice"]=="share"
    pair={"status":"PASS" if all(r["status"]=="PASS" for r in results.values()) and (same or len(results)==1) else "FAIL","equivalent_except_choice":same,"branches":results}
    (args.evidence/"receipt.json").write_text(json.dumps(pair,indent=2),encoding="utf8")
    return 0 if pair["status"]=="PASS" else 1
if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    for k in ("exe","pack","preserve","share","evidence"):p.add_argument("--"+k,type=pathlib.Path,required=True)
    p.add_argument("--choices",nargs="+",choices=["preserve","share"],default=["preserve","share"])
    p.add_argument("--timeout",type=int,default=1900)
    raise SystemExit(run(p.parse_args()))
