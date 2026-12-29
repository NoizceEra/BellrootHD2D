"""Negative controls against copies of an actual earned Custodian receipt."""
import argparse, copy, json, pathlib, tempfile
from run_earned_custodian_route import classify, MARKER

def main():
    p=argparse.ArgumentParser()
    for key in ("source","output","log"):
        p.add_argument("--"+key,type=pathlib.Path,required=True)
    a=p.parse_args()
    text=a.log.read_text(encoding="utf8")
    original=json.loads(a.output.read_bytes())
    checks={"actual_receipt":classify(a.source,a.output,text,0)["status"]=="PASS"}
    with tempfile.TemporaryDirectory(prefix="bellroot-custodian-verifier-") as d:
        target=pathlib.Path(d)/"copy.json"
        def test(name,mutator,criterion):
            new=copy.deepcopy(original);mutator(new)
            target.write_text(json.dumps(new),encoding="utf8")
            result=classify(a.source,target,text,0)
            checks[name]=result["status"]=="FAIL" and result["criteria"][criterion] is False
        test("extra_flag",lambda s:s["flags"]["chests"].append("fake"),"exact_legwork_keys")
        test("missing_hushers",lambda s:s["flags"]["chests"].remove("underroot_hush_quieted"),"exact_legwork_keys")
        test("missing_grate",lambda s:s["flags"]["chests"].remove("underroot_air_grates_5"),"exact_legwork_keys")
        test("missing_voice",lambda s:s["flags"]["chests"].remove("underroot_two_voices_2"),"exact_legwork_keys")
        test("inflated_xp",lambda s:s.__setitem__("xp",s["xp"]+1),"earned_xp")
        test("inflated_chimes",lambda s:s["flags"].__setitem__("coins",s["flags"]["coins"]+1),"earned_chimes")
        test("inflated_mastery",lambda s:s["flags"]["mastery"].__setitem__("bow",s["flags"]["mastery"]["bow"]+1),"earned_mastery")
        test("unearned_loot",lambda s:s["flags"]["bag"].__setitem__("shard",s["flags"]["bag"]["shard"]+1),"earned_loot")
        test("duplicate_defeat",lambda s:s["flags"]["underroot_expedition"]["events"].append(["defeat","vault_custodian"]),"exact_custodian_defeat")
        test("missing_defeat",lambda s:s["flags"]["underroot_expedition"]["events"].pop(),"exact_custodian_defeat")
        test("altered_equipment",lambda s:s["flags"]["gear"].clear(),"earned_identity")
        test("missing_archive",lambda s:s["flags"]["underroot_unaa"]["records"].pop(),"prior_archive")
        test("premature_choice",lambda s:s["flags"].__setitem__("underroot_act",{"schema":1,"stage":4,"choice":"share"}),"stage_once")
        test("unsafe_checkpoint",lambda s:s.__setitem__("pos",[855,308]),"safe_checkpoint")
    checks["nonzero_exit"]=classify(a.source,a.output,text,1)["criteria"]["exit"] is False
    checks["diagnostic"]=classify(a.source,a.output,text+"\nERROR: negative control\n",0)["criteria"]["clean_log"] is False
    row=next(l for l in text.splitlines() if l.startswith(MARKER))
    def log_test(name,mutator,criterion):
        altered=json.loads(row[len(MARKER):]);mutator(altered)
        checks[name]=classify(a.source,a.output,text.replace(row,MARKER+json.dumps(altered)),0)["criteria"][criterion] is False
    log_test("wrong_order",lambda r:r["stages"].reverse(),"ordered_spots")
    log_test("no_custodian_cast",lambda r:r["battle"][-1].__setitem__("casts",0),"actual_combat")
    log_test("no_husher_cast",lambda r:r["battle"][0].__setitem__("casts",0),"actual_combat")
    log_test("wrong_next",lambda r:r.__setitem__("next","relay"),"next_gate")
    checks["missing_reload"]=classify(a.source,a.output,text.replace("PASS reload durable Custodian and stage three","not recorded"),0)["criteria"]["reload"] is False
    checks["missing_choice_gate"]=classify(a.source,a.output,text.replace("PASS actual Custodian opens preserve/share choice","not recorded"),0)["criteria"]["actual_choice_gate"] is False
    print(json.dumps({"passed":all(checks.values()),"checks":checks},indent=2))
    return 0 if all(checks.values()) else 1
if __name__=="__main__":
    raise SystemExit(main())
