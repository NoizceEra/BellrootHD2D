"""Copy-only adversarial controls for genuine Preserve and Share receipts."""
import argparse,copy,json,pathlib,tempfile
from run_earned_vault_choice_route import classify,MARKER

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--evidence",type=pathlib.Path,required=True)
    a=p.parse_args();source=a.evidence/"input.json";checks={}
    for choice in ("preserve","share"):
        output=a.evidence/choice/"save"/"continued.json";text=(a.evidence/choice/"run.log").read_text(encoding="utf8")
        original=json.loads(output.read_bytes());prefix=choice+":"
        checks[prefix+"actual"]=classify(source,output,text,0,choice)["status"]=="PASS"
        with tempfile.TemporaryDirectory(prefix="bellroot-choice-verifier-") as d:
            target=pathlib.Path(d)/"copy.json"
            def test(name,mutator,criterion):
                new=copy.deepcopy(original);mutator(new);target.write_text(json.dumps(new),encoding="utf8")
                r=classify(source,target,text,0,choice)
                checks[prefix+name]=r["status"]=="FAIL" and r["criteria"][criterion] is False
            test("opposite_choice",lambda s:s["flags"]["underroot_act"].__setitem__("choice","share" if choice=="preserve" else "preserve"),"exact_choice")
            test("premature_stage",lambda s:s["flags"]["underroot_act"].__setitem__("stage",3),"exact_choice")
            test("missing_fox",lambda s:s["flags"]["underroot_plains"]["records"].pop(),"ordered_records")
            test("reorder",lambda s:s["flags"]["underroot_plains"]["records"].reverse(),"ordered_records")
            test("unearned_windgrass",lambda s:s["flags"].__setitem__("underroot_windgrass",{"schema":1,"records":["waystation"]}),"next_route")
            test("inflated_xp",lambda s:s.__setitem__("xp",s["xp"]+1),"unchanged_economy")
            test("inflated_coin",lambda s:s["flags"].__setitem__("coins",s["flags"]["coins"]+1),"unchanged_economy")
            test("extra_chest",lambda s:s["flags"]["chests"].append("fake"),"exact_flag_scope")
            test("missing_testimony",lambda s:s["flags"]["testimonies"].pop(),"earned_testimonies")
            test("missing_expedition",lambda s:s["flags"]["underroot_expedition"]["events"].pop(),"unchanged_archive")
            test("changed_gear",lambda s:s["flags"]["gear"].clear(),"same_identity")
            test("unsafe_spawn",lambda s:s.__setitem__("pos",[1300,400]),"safe_checkpoint")
        checks[prefix+"exit"]=not classify(source,output,text,1,choice)["criteria"]["exit"]
        checks[prefix+"diagnostic"]=not classify(source,output,text+"\nERROR: copy-only negative control\n",0,choice)["criteria"]["clean_log"]
        checks[prefix+"missing_choice_log"]=not classify(source,output,text.replace("PASS actual choice button:","not recorded"),0,choice)["criteria"]["actual_button"]
        checks[prefix+"missing_dialogue"]=not classify(source,output,text.replace("CHOICE RESPONSE ","not recorded "),0,choice)["criteria"]["different_dialogue"]
        checks[prefix+"missing_reload"]=not classify(source,output,text.replace("PASS safe checkpoint reload preserves choice and entire Outer Watch record","not recorded"),0,choice)["criteria"]["reload"]
    print(json.dumps({"passed":all(checks.values()),"checks":checks},indent=2))
    return 0 if all(checks.values()) else 1
if __name__=="__main__":raise SystemExit(main())
