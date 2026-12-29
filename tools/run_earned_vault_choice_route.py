"""Validate both actual tagged Vault-choice continuations without changing their earned input."""
import argparse, hashlib, json, os, pathlib, shutil, subprocess
from run_smokes import FAIL_RE, STRICT_SCRIPT_ERROR_RE

ROOT=pathlib.Path(__file__).resolve().parents[1]
INPUT="e8aed91c7c18a4bd726644bd89f5d6d8dcfe9c2353378c46a2a0b24539da332d"
ORDER=["fox_scout","owl_liaison","automaton_watch","fox_keeper"]
MARKER="EARNED_CHOICE "
def digest(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def classify(source,output,text,code,choice):
    rows=[x[len(MARKER):] for x in text.splitlines() if x.startswith(MARKER)]
    report=json.loads(rows[0]) if len(rows)==1 else {}
    old,new=(json.loads(p.read_bytes()) for p in [source,output])
    a,b=old["flags"],new["flags"]
    top={k for k in old.keys()|new.keys() if old.get(k)!=new.get(k)}
    flags={k for k in a.keys()|b.keys() if a.get(k)!=b.get(k)}
    expected={"underroot_act","underroot_plains","exterior_camp","testimonies"}
    phrase="The witness copy you prepared" if choice=="share" else "The record you preserved with UNAA-XII"
    criteria={
        "exit":code==0,
        "immutable_input":digest(source)==INPUT==report.get("input_sha256"),
        "actual_standalone":report.get("standalone") is True,
        "actual_marker":len(rows)==1 and report.get("passed") is True and report.get("failures")==0 and report.get("alive") is True and report.get("checks",0)>=40,
        "clean_log":not FAIL_RE.search(text) and not STRICT_SCRIPT_ERROR_RE.search(text) and not any(l.startswith(("ERROR:","WARNING:","SCRIPT ERROR:")) for l in text.splitlines()),
        "choice_open_input":a.get("underroot_act")=={"schema":1,"stage":3,"choice":""} and "underroot_plains" not in a,
        "actual_decide_later":"PASS actual balanced choice panel" in text and "PASS decide later does not grant progress" in text and "PASS ordinary interaction reopens choice" in text,
        "actual_button":("PASS actual choice button: "+("Preserve with UNAA-XII" if choice=="preserve" else "Share a second copy")) in text and "PASS actual UNAA response" in text,
        "exact_choice":b.get("underroot_act")=={"schema":1,"stage":4,"choice":choice} and report.get("choice")==report.get("requested")==choice and report.get("vault_stage")==4,
        "unchangeable_choice":"PASS choice cannot be selected twice by normal interaction" in text,
        "actual_outer_watch":"PASS visible earned Plains gate" in text and "PASS actual gate streams Outer Watch" in text and report.get("visited",0)>=15,
        "ordered_records":b.get("underroot_plains")=={"schema":1,"records":ORDER} and report.get("records")==ORDER and report.get("stages",[])[-4:]==ORDER,
        "all_real_interactions":all("PASS ordinary walk "+id in text and "PASS actual dialogue and earned record "+id in text and "PASS durable record "+id in text for id in ORDER),
        "different_dialogue":any(l.startswith("CHOICE RESPONSE ") and phrase in l for l in text.splitlines()) and "PASS actual consequence-specific witness dialogue" in text,
        "next_route":report.get("windgrass") is True and "PASS four actual Outer Watch records; Windgrass route unlocked" in text and "underroot_windgrass" not in b,
        "safe_checkpoint":old["pos"]==new["pos"]==[3,8.5] and b.get("exterior_camp")=="great_plains_frontier",
        "reload":"PASS safe checkpoint reload preserves choice and entire Outer Watch record" in text,
        "unchanged_economy":old["level"]==new["level"]==report.get("level")==35 and old["xp"]==new["xp"]==report.get("xp")==1606 and a["coins"]==b["coins"]==report.get("coins")==9138,
        "same_identity":old["class"]==new["class"]=="bow" and old["builds"]==new["builds"] and a["gear"]==b["gear"] and a["companion"]==b["companion"]=="drizzlet",
        "unchanged_archive":a["underroot_unaa"]==b["underroot_unaa"] and a["underroot_expedition"]==b["underroot_expedition"],
        "earned_testimonies":b["testimonies"]==a["testimonies"]+["plains-rowan","plains-owl-liaison","plains-automaton-watch","plains-sable"],
        "exact_flag_scope":flags==expected,
        "exact_top_scope":old.keys()==new.keys() and top<={"_checksum","saved_at","flags"},
    }
    return {"status":"PASS" if all(criteria.values()) else "FAIL","exit":code,"criteria":criteria,"report":report,"input_sha256":digest(source),"output_sha256":digest(output),"changed_save_fields":sorted(top),"changed_flag_fields":sorted(flags)}
def run(args):
    args.evidence.mkdir(parents=True,exist_ok=False)
    src=args.evidence/"input.json";shutil.copyfile(args.save,src)
    if digest(src)!=INPUT:raise ValueError("not the exact earned stage-three checkpoint")
    results={}
    for choice in ["preserve","share"]:
        scratch=args.evidence/choice
        for d in ("home","appdata","localappdata","cache","config","data","save"):(scratch/d).mkdir(parents=True)
        output=scratch/"save"/"continued.json";shutil.copyfile(src,output)
        env=dict(os.environ,BELLROOT_QA_SAVE_ROOT=str(scratch/"save"),BELLROOT_QA_CHOICE=choice,BELLROOT_WORLD_URL="off",HOME=str(scratch/"home"),USERPROFILE=str(scratch/"home"),APPDATA=str(scratch/"appdata"),LOCALAPPDATA=str(scratch/"localappdata"),XDG_CACHE_HOME=str(scratch/"cache"),XDG_CONFIG_HOME=str(scratch/"config"),XDG_DATA_HOME=str(scratch/"data"))
        log=scratch/"run.log";fixture=scratch/"earned_vault_choice_route.gd";shutil.copyfile(ROOT/"tools"/fixture.name,fixture)
        with log.open("wb") as f:
            try:code=subprocess.run([str(args.exe),"--headless","--main-pack",str(args.pack),"--script",str(fixture),"--","--lite","--world-url=off"],cwd=scratch,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=args.timeout).returncode
            except subprocess.TimeoutExpired:code=None
        rec=classify(src,output,log.read_text(encoding="utf8",errors="replace"),code,choice)
        rec.update(log_sha256=digest(log),pack_sha256=digest(args.pack),exe_sha256=digest(args.exe),fixture_sha256=digest(fixture))
        (scratch/"receipt.json").write_text(json.dumps(rec,indent=2),encoding="utf8")
        print(json.dumps(rec),flush=True);results[choice]=rec
    preserve,share=(json.loads((args.evidence/c/"save/continued.json").read_bytes()) for c in ["preserve","share"])
    same=all(preserve[k]==share[k] for k in preserve if k not in ("_checksum","saved_at","flags")) and all(preserve["flags"].get(k)==share["flags"].get(k) for k in preserve["flags"].keys()|share["flags"].keys() if k!="underroot_act")
    pair={"status":"PASS" if all(r["status"]=="PASS" for r in results.values()) and same else "FAIL","equivalent_except_choice":same,"branches":results}
    (args.evidence/"receipt.json").write_text(json.dumps(pair,indent=2),encoding="utf8")
    return 0 if pair["status"]=="PASS" else 1
if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    for k in ("exe","pack","save","evidence"):p.add_argument("--"+k,type=pathlib.Path,required=True)
    p.add_argument("--timeout",type=int,default=1900)
    raise SystemExit(run(p.parse_args()))
