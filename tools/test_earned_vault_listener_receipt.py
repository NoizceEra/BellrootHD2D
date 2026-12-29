"""Negative controls against genuine earned receipt copies, never game saves."""
import argparse, copy, json, pathlib, tempfile
from run_earned_vault_listener_route import classify, MARKER

def main():
    p=argparse.ArgumentParser()
    for k in ("source","output","log"):p.add_argument("--"+k,required=True,type=pathlib.Path)
    a=p.parse_args()
    text=a.log.read_text(encoding="utf8")
    old=json.loads(a.output.read_bytes())
    checks={"actual_receipt_pass":classify(a.source,a.output,text,0)["status"]=="PASS"}
    with tempfile.TemporaryDirectory(prefix="bellroot-listener-verifier-") as t:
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
        test("duplicate_gather",lambda x:x["flags"]["underroot_expedition"]["events"].insert(4,["visit","underroot_lumenwater","spring"]),"expedition_prefix")
        test("unearned_stage",lambda x:x["flags"].__setitem__("underroot_act",{"schema":1,"stage":2,"choice":""}),"stage_once")
        test("premature_choice",lambda x:x["flags"].__setitem__("underroot_act",{"schema":1,"stage":4,"choice":"share"}),"stage_once")
        test("missing_listener",lambda x:x["flags"]["underroot_expedition"]["events"].remove(["defeat","vault_listener"]),"actual_defeats")
        test("duplicated_listener",lambda x:x["flags"]["underroot_expedition"]["events"].append(["defeat","vault_listener"]),"actual_defeats")
        test("duplicated_annex_record",lambda x:x["flags"]["underroot_unaa"]["records"].append("annex_index"),"actual_records")
        test("unsafe_checkpoint",lambda x:x.__setitem__("pos",[846,302]),"safe_checkpoint")
    checks["nonzero_exit"]=classify(a.source,a.output,text,1)["criteria"]["exit"] is False
    checks["diagnostic"]=classify(a.source,a.output,text+"\nERROR: test negative control\n",0)["criteria"]["clean_log"] is False
    row=next(l for l in text.splitlines() if l.startswith(MARKER))
    wrong=json.loads(row[len(MARKER):]);wrong["stages"].reverse()
    checks["wrong_route"]=classify(a.source,a.output,text.replace(row,MARKER+json.dumps(wrong)),0)["criteria"]["ordered_steps"] is False
    badbag=json.loads(row[len(MARKER):]);badbag["bag"]["reed_fibre"]+=1
    checks["inflated_satchel"]=classify(a.source,a.output,text.replace(row,MARKER+json.dumps(badbag)),0)["criteria"]["exact_satchel"] is False
    nocast=json.loads(row[len(MARKER):]);nocast["battle"][0]["casts"]=0
    checks["no_player_cast"]=classify(a.source,a.output,text.replace(row,MARKER+json.dumps(nocast)),0)["criteria"]["normal_casts"] is False
    checks["missing_checkpoint"]=classify(a.source,a.output,text.replace("PASS durable lamp Water lamp","not recorded"),0)["criteria"]["actual_lamps"] is False
    checks["missing_night_route"]=classify(a.source,a.output,text.replace("PASS actual stage-one waypoint guides player to Night Shift","not recorded"),0)["criteria"]["night_navigation"] is False
    checks["missing_reload"]=classify(a.source,a.output,text.replace("PASS reload durable lamps, Listener and stage one","not recorded"),0)["criteria"]["durable_reload"] is False
    print(json.dumps({"passed":all(checks.values()),"checks":checks},indent=2))
    return 0 if all(checks.values()) else 1

if __name__=="__main__":raise SystemExit(main())
