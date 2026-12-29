"""Negative controls against genuine earned receipt copies, never game saves."""
import argparse, copy, json, pathlib, tempfile
from run_earned_survey_route import classify, MARKER
def main():
    p=argparse.ArgumentParser()
    for k in ("source","output","log"):p.add_argument("--"+k,required=True,type=pathlib.Path)
    a=p.parse_args()
    text=a.log.read_text(encoding="utf8")
    old=json.loads(a.output.read_bytes())
    checks={}
    checks["actual_receipt_pass"]=classify(a.source,a.output,text,0)["status"]=="PASS"
    with tempfile.TemporaryDirectory(prefix="bellroot-survey-verifier-") as t:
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
        test("expedition_mutation",lambda x:x["flags"]["underroot_expedition"]["events"].append("not_earned"),"pristine_expedition")
        test("unsafe_checkpoint",lambda x:x.__setitem__("pos",[846,302]),"safe_checkpoint")
    checks["nonzero_exit"]=classify(a.source,a.output,text,1)["criteria"]["exit"] is False
    checks["diagnostic"]=classify(a.source,a.output,text+"\nERROR: test negative control\n",0)["criteria"]["clean_log"] is False
    row=next(l for l in text.splitlines() if l.startswith(MARKER))
    wrong=json.loads(row[len(MARKER):]);wrong["stages"].reverse()
    checks["wrong_route"]=classify(a.source,a.output,text.replace(row,MARKER+json.dumps(wrong)),0)["criteria"]["ordered_steps"] is False
    forged=json.loads(row[len(MARKER):]);forged["actual_unaa_awake"]=True
    checks["narrative_does_not_grant_awake"]=classify(a.source,a.output,text.replace(row,MARKER+json.dumps(forged)),0)["criteria"]["no_unauthorized_awaken"] is False
    print(json.dumps({"passed":all(checks.values()),"checks":checks},indent=2))
    return 0 if all(checks.values()) else 1
if __name__=="__main__":raise SystemExit(main())
