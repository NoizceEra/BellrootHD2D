"""Run independent genuine Windgrass continuations from immutable branch saves."""
import argparse, hashlib, json, os, pathlib, shutil, subprocess
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE
ROOT=pathlib.Path(__file__).resolve().parents[1]
INPUT={"preserve":"ade03d419f104b32d600f58728f250411fedc219edb45a368b96e30a45a8db53","share":"44ff17c51bbe2b86d534bb6a998f26cddea856e8b2ecec51698fa97c1817be2c"}
MARKER="EARNED_WINDGRASS "
ORDER=["fox_scout","owl_liaison","automaton_watch","fox_keeper","courier","owl_watch"]
PREFIXES=[("plains_posts_compared",3),("plains_watch_relay",3),("plains_tracks_followed",5)]
ADDED=[f"{prefix}_{i+1}" for prefix,n in PREFIXES for i in range(n)]+["plains_posts_compared_reply"]+[prefix for prefix,_ in PREFIXES]
def digest(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def classify(source,output,text,code,choice):
    rows=[x[len(MARKER):] for x in text.splitlines() if x.startswith(MARKER)]
    report=json.loads(rows[0]) if len(rows)==1 else {}
    old,new=(json.loads(p.read_bytes()) for p in (source,output))
    a,b=old["flags"],new["flags"]
    top={k for k in old.keys()|new.keys() if old.get(k)!=new.get(k)}
    flags={k for k in a.keys()|b.keys() if a.get(k)!=b.get(k)}
    # Derive expected reward deltas from independently authored profiles rather
    # than accepting a larger XP/coin tally or arbitrary new bag items.
    catalog={"rushclaw_grazer":(180,45,"rushbarb")}
    # The exact observed route only quiets a single optional Rushclaw. Verify
    # unchanged rewards when none was encountered and reject any other event
    # until independently inspected.
    events=report.get("watch_events",[])
    ids=[e.get("id") for e in events]
    reward_valid=all(e.get("rewarded") is True and e.get("ledger") is True and e.get("hp",1)<=0 for e in events) and ids in ([],["rushclaw_grazer"])
    expected_bag=dict(a["bag"])
    xp=old["xp"];coins=a["coins"];level=old["level"]
    for id in ids:
        if id not in catalog: continue
        dx,dc,item=catalog[id];xp+=dx;coins+=dc;expected_bag[item]=expected_bag.get(item,0)+1
    expected_watch={"schema":1,"cleared":ids} if ids else None
    reward_scope={"plains_watch","bag","coins"} if ids else set()
    expected_top={"_checksum","saved_at","flags"}|({"xp"} if ids else set())
    criteria={
        "exit":code==0,
        "immutable_input":digest(source)==INPUT[choice]==report.get("input_sha256"),
        "actual_standalone":report.get("standalone") is True,
        "actual_marker":len(rows)==1 and report.get("passed") is True and report.get("failures")==0 and report.get("alive") is True and report.get("checks",0)>=50,
        "clean_log":not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text) and not any(l.startswith(("ERROR:","WARNING:","SCRIPT ERROR:")) for l in text.splitlines()),
        "exact_choice":a.get("underroot_act")==b.get("underroot_act")=={"schema":1,"stage":4,"choice":choice} and report.get("choice")==report.get("requested")==choice and report.get("vault_stage")==4,
        "actual_windgrass":"PASS actual Outer Watch camp reload" in text and "PASS ordinary walk to Windgrass gate" in text and "PASS actual Windgrass Reach stream" in text and report.get("visited",0)>=12,
        "records":a.get("underroot_plains")==b.get("underroot_plains")=={"schema":1,"records":ORDER[:4]} and "underroot_windgrass" not in a and b.get("underroot_windgrass")=={"schema":1,"records":ORDER[4:]} and report.get("records")==ORDER,
        "two_interactions":all("PASS ordinary walk "+id in text and "PASS actual dialogue and earned record "+id in text and "PASS durable record "+id in text for id in ORDER[4:]),
        "finale_blocked":"PASS actual waystation explicitly refuses early conclusion" in text and report.get("complete") is False and "plains_bridge_held" not in b["chests"],
        "three_witnesses":all(f"PASS durable plains_posts_compared_{i+1}" in text for i in range(3)) and "PASS all three conflicting watch accounts earned" in text,
        "actual_reply":"PASS durable plains_posts_compared_reply" in text and "PASS actual reply choice is durable and opens relay" in text,
        "three_lamps":all(f"PASS durable plains_watch_relay_{i+1}" in text for i in range(3)) and "PASS three relay lamps earned; tracks owed before bridge" in text,
        "five_tracks":all(f"PASS durable plains_tracks_followed_{i+1}" in text for i in range(5)) and "PASS small wheel tracks earned; field lamps next; no conclusion" in text,
        "exact_chests":len(b["chests"])==len(a["chests"])+len(ADDED) and b["chests"][:len(a["chests"])]==a["chests"] and set(b["chests"][len(a["chests"]):])==set(ADDED),
        "next_objective":report.get("current")=="beacons" and "plains_field_lamps" not in b["chests"],
        "safe_checkpoint":old["pos"]==new["pos"]==[3,8.5] and a["exterior_camp"]==b["exterior_camp"]=="great_plains_frontier" and "PASS normal saved Windgrass camp and mainland safe fallback" in text,
        "reload_and_return":"PASS actual Windgrass load resumes fixed camp with earned records" in text and "PASS actual gate returns to Outer Watch" in text and "PASS actual Outer Watch checkpoint reload retains both choice and legwork" in text,
        "exact_earned_economy":reward_valid and a.get("plains_watch") is None and b.get("plains_watch")==expected_watch and b["bag"]==expected_bag and old["level"]==new["level"]==report.get("level")==35 and new["xp"]==report.get("xp")==xp and b["coins"]==report.get("coins")==coins and "PASS exact witnessed regional watch rewards only" in text and all(("WATCH DEFEATED " in l and id in l) for id in ids for l in [next((x for x in text.splitlines() if x.startswith("WATCH DEFEATED ") and id in x),"")]),
        "same_identity":old["class"]==new["class"]=="bow" and old["builds"]==new["builds"] and a["gear"]==b["gear"] and a["companion"]==b["companion"]=="drizzlet",
        "unchanged_archive":a["underroot_unaa"]==b["underroot_unaa"] and a["underroot_expedition"]==b["underroot_expedition"],
        "testimonies":b["testimonies"]==a["testimonies"]+["windgrass-courier","windgrass-owl-watch"],
        "exact_flag_scope":flags==({"underroot_windgrass","chests","testimonies"}|reward_scope),
        "exact_top_scope":old.keys()==new.keys() and top<=expected_top,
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
        log=scratch/"run.log";fixture=scratch/"earned_windgrass_route.gd";shutil.copyfile(ROOT/"tools"/fixture.name,fixture)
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
        same=all(preserve[k]==share[k] for k in preserve if k not in ("_checksum","saved_at","flags")) and all(preserve["flags"].get(k)==share["flags"].get(k) for k in preserve["flags"].keys()|share["flags"].keys() if k!="underroot_act")
    pair={"status":"PASS" if all(r["status"]=="PASS" for r in results.values()) and (same or len(results)==1) else "FAIL","equivalent_except_choice":same,"branches":results}
    (args.evidence/"receipt.json").write_text(json.dumps(pair,indent=2),encoding="utf8")
    return 0 if pair["status"]=="PASS" else 1
if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    for k in ("exe","pack","preserve","share","evidence"):p.add_argument("--"+k,type=pathlib.Path,required=True)
    p.add_argument("--choices",nargs="+",choices=["preserve","share"],default=["preserve","share"])
    p.add_argument("--timeout",type=int,default=1900)
    raise SystemExit(run(p.parse_args()))
