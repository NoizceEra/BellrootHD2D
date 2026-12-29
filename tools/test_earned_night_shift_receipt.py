"""Negative controls against copied earned receipts (never source saves)."""
import argparse, copy, json, pathlib, tempfile
from run_earned_night_shift_route import classify, MARKER

def main():
    p=argparse.ArgumentParser()
    for k in ("source","output","log"):p.add_argument("--"+k,required=True,type=pathlib.Path)
    a=p.parse_args()
    text=a.log.read_text(encoding="utf8")
    original=json.loads(a.output.read_bytes())
    checks={"actual_receipt":classify(a.source,a.output,text,0)["status"]=="PASS"}
    with tempfile.TemporaryDirectory(prefix="bellroot-night-verifier-") as d:
        target=pathlib.Path(d)/"copy.json"
        def test(name,mutator,criterion):
            new=copy.deepcopy(original);mutator(new)
            target.write_text(json.dumps(new),encoding="utf8")
            result=classify(a.source,target,text,0)
            checks[name]=result["status"]=="FAIL" and result["criteria"][criterion] is False
        test("extra_story_flag",lambda s:s["flags"]["chests"].append("fake"),"exact_night_keys")
        test("missing_draught",lambda s:s["flags"]["chests"].remove("underroot_night_draught"),"exact_night_keys")
        test("wrong_night_choice",lambda s:s["flags"]["chests"].__setitem__(s["flags"]["chests"].index("underroot_night_watch_chair"),"underroot_night_watch_far"),"exact_night_keys")
        test("inflated_xp",lambda s:s.__setitem__("xp",s["xp"]+1),"earned_xp")
        test("inflated_chimes",lambda s:s["flags"].__setitem__("coins",s["flags"]["coins"]+1),"earned_chimes")
        test("inflated_mastery",lambda s:s["flags"]["mastery"].__setitem__("bow",s["flags"]["mastery"]["bow"]+1),"earned_mastery")
        test("duplicate_creature",lambda s:s["flags"]["renaissance"]["creatures"].__setitem__("snarl",s["flags"]["renaissance"]["creatures"]["snarl"]+1),"five_defeats")
        test("unearned_loot",lambda s:s["flags"]["bag"].__setitem__("shard",s["flags"]["bag"]["shard"]+1),"earned_loot")
        test("unauthorized_gear",lambda s:s["flags"]["bag"].__setitem__("w_bow4",99),"earned_loot")
        test("altered_equipment",lambda s:s["flags"]["gear"].clear(),"earned_identity")
        test("changed_charter",lambda s:s["flags"]["underroot_charter"].__setitem__("accepted",False),"charter")
        test("extra_ledger",lambda s:s["flags"]["underroot_expedition"]["events"].append(["defeat","vault_relay"]),"prior_ledger")
        test("missing_archive",lambda s:s["flags"]["underroot_unaa"]["records"].pop(),"prior_archive")
        test("premature_relay",lambda s:s["flags"].__setitem__("underroot_act",{"schema":1,"stage":2,"choice":""}),"stage_once")
        test("unsafe_checkpoint",lambda s:s.__setitem__("pos",[855,308]),"safe_checkpoint")
    checks["nonzero_exit"]=classify(a.source,a.output,text,1)["criteria"]["exit"] is False
    checks["diagnostic"]=classify(a.source,a.output,text+"\nERROR: negative control\n",0)["criteria"]["clean_log"] is False
    row=next(l for l in text.splitlines() if l.startswith(MARKER))
    def log_test(name,mutator,criterion):
        altered=json.loads(row[len(MARKER):]);mutator(altered)
        checks[name]=classify(a.source,a.output,text.replace(row,MARKER+json.dumps(altered)),0)["criteria"][criterion] is False
    log_test("wrong_order",lambda r:r["stages"].reverse(),"ordered_spots")
    log_test("no_cast",lambda r:r["battle"][0].__setitem__("casts",0),"actual_combat")
    log_test("wrong_next",lambda r:r.__setitem__("next","relay"),"next_gate")
    checks["missing_reload"]=classify(a.source,a.output,text.replace("PASS reload durable Night Shift and stage one","not recorded"),0)["criteria"]["reload"] is False
    checks["missing_choice"]=classify(a.source,a.output,text.replace("PASS actual night watch choice chair","not recorded"),0)["criteria"]["actual_choices"] is False
    print(json.dumps({"passed":all(checks.values()),"checks":checks},indent=2))
    return 0 if all(checks.values()) else 1

if __name__=="__main__":raise SystemExit(main())
