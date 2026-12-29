"""Negative controls against genuine earned receipt copies, never game saves."""
import argparse, copy, json, pathlib, tempfile
from run_earned_unaa_archive_route import classify, MARKER

def main():
    p=argparse.ArgumentParser()
    for k in ("source","output","log"):p.add_argument("--"+k,required=True,type=pathlib.Path)
    a=p.parse_args()
    text=a.log.read_text(encoding="utf8")
    old=json.loads(a.output.read_bytes())
    checks={"actual_receipt_pass":classify(a.source,a.output,text,0)["status"]=="PASS"}
    with tempfile.TemporaryDirectory(prefix="bellroot-unaa-verifier-") as t:
        target=pathlib.Path(t)/"mutant.json"
        def test(name,mutator,criterion):
            new=copy.deepcopy(old);mutator(new)
            target.write_text(json.dumps(new),encoding="utf8")
            result=classify(a.source,target,text,0)
            checks[name]=result["status"]=="FAIL" and result["criteria"][criterion] is False
        test("extra_story_flag",lambda x:x["flags"]["chests"].append("not_earned"),"exact_story_flags")
        test("lost_story_flag",lambda x:x["flags"]["chests"].pop(),"exact_story_flags")
        test("extra_coins",lambda x:x["flags"].__setitem__("coins",7881),"progress_value")
        test("altered_equipment",lambda x:x["flags"]["gear"].clear(),"earned_identity")
        test("duplicate_gather",lambda x:x["flags"]["underroot_expedition"]["events"].insert(4,["visit","underroot_lumenwater","spring"]),"exact_expedition")
        test("unconsumed_key",lambda x:x["flags"]["underroot_expedition"]["events"].pop(),"exact_expedition")
        test("duplicated_annex_record",lambda x:x["flags"]["underroot_unaa"]["records"].append("annex_index"),"actual_records")
        test("missing_memorial_record",lambda x:x["flags"]["underroot_unaa"]["records"].remove("memorial_register"),"actual_records")
        test("unearned_vault_stage",lambda x:x["flags"].__setitem__("underroot_act",{"schema":1,"stage":1,"choice":""}),"no_combat_or_choice_grant")
        test("unsafe_checkpoint",lambda x:x.__setitem__("pos",[846,302]),"safe_checkpoint")
    checks["nonzero_exit"]=classify(a.source,a.output,text,1)["criteria"]["exit"] is False
    checks["diagnostic"]=classify(a.source,a.output,text+"\nERROR: test negative control\n",0)["criteria"]["clean_log"] is False
    row=next(l for l in text.splitlines() if l.startswith(MARKER))
    wrong=json.loads(row[len(MARKER):]);wrong["stages"].reverse()
    checks["wrong_route"]=classify(a.source,a.output,text.replace(row,MARKER+json.dumps(wrong)),0)["criteria"]["ordered_steps"] is False
    forged=json.loads(row[len(MARKER):]);forged["vault_ready"]=False
    checks["missing_vault_readiness"]=classify(a.source,a.output,text.replace(row,MARKER+json.dumps(forged)),0)["criteria"]["no_combat_or_choice_grant"] is False
    badbag=json.loads(row[len(MARKER):]);badbag["bag"]["reed_fibre"]+=1
    checks["inflated_satchel"]=classify(a.source,a.output,text.replace(row,MARKER+json.dumps(badbag)),0)["criteria"]["exact_satchel"] is False
    checks["absent_checkpoint"]=classify(a.source,a.output,text.replace("PASS durable memory annex_index","not recorded"),0)["criteria"]["checkpoint_and_repeat"] is False
    checks["missing_prompt"]=classify(a.source,a.output,text.replace("PASS matching Vault rest prompt","not recorded"),0)["criteria"]["vault_prompts"] is False
    checks["missing_memory_ui"]=classify(a.source,a.output,text.replace("PASS four actual records visible with uncertainty","not recorded"),0)["criteria"]["actual_archive_ui"] is False
    checks["missing_prerequisite_dialog"]=classify(a.source,a.output,text.replace("PASS real chamber interaction explains the actual three-lamp prerequisite","not recorded"),0)["criteria"]["prerequisite_dialog"] is False
    print(json.dumps({"passed":all(checks.values()),"checks":checks},indent=2))
    return 0 if all(checks.values()) else 1

if __name__=="__main__":raise SystemExit(main())
