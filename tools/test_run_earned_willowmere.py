import json
from pathlib import Path
import tempfile
import unittest
from run_earned_willowmere import KEYS,STEPS,MARKER,classify,inspect_input
from run_earned_chorus import BELLS,FINALE


class WillowmereReceiptTests(unittest.TestCase):
    def setUp(self):
        self.directory=tempfile.TemporaryDirectory();self.save=Path(self.directory.name)/"continued.json"
        self.gear={"weapon":"w_bow0","armour":"a_medium0"}
        self.record=dict(calling="bow",passed=True,alive=True,checks=108,failures=0,input_sha256="b"*64,
                         steps=STEPS,ferry=True,letter_counts=[2,4,6,7],signals=["lily","shell","reed"],owed="choir",
                         objective="II - The Turtles' Road",gear=self.gear,companion="drizzlet",level=25,xp=603,visited=48)
        self.data={"class":"bow","level":25,"xp":603,"pos":[-8,2.3],"flags":{"gear":self.gear,"companion":"drizzlet","bells_restored":BELLS,"chorus":True,"chests":list(KEYS),"discovered_regions":["Chimecross","Willowmere"],"quests":{q:{"done":True} for q in FINALE}}}
        self.write()
    def tearDown(self):self.directory.cleanup()
    def write(self):self.save.write_text(json.dumps(self.data),encoding="utf8")
    def case(self,patch=None,code=0,suffix=""):
        return classify(MARKER+json.dumps(dict(self.record,**(patch or {})))+"\n"+suffix,code,"bow","b"*64,self.save)["status"]
    def test_exact_success(self):self.assertEqual(self.case(),"PASS")
    def test_wrong_or_missing_receipt(self):
        for patch in ({"steps":STEPS[:-1]},{"letter_counts":[2,4,7,7]},{"signals":["reed","shell","lily"]},{"ferry":False},{"owed":"waits"},{"objective":"II - The Owls' Post"},{"input_sha256":"wrong"},{"companion":"mossbell"},{"checks":4},{"gear":{"weapon":"w_bow1","armour":"a_medium0"}}):self.assertEqual(self.case(patch),"FAIL",patch)
    def test_disk_save_fails_missing_or_duplicate_progress(self):
        flags=self.data["flags"];flags["chests"].append(KEYS[0]);self.write();self.assertEqual(self.case(),"FAIL")
        flags["chests"].pop();flags["chests"].remove(KEYS[-1]);self.write();self.assertEqual(self.case(),"FAIL")
        flags["chests"].append(KEYS[-1]);flags["discovered_regions"].append("Willowmere");self.write();self.assertEqual(self.case(),"FAIL")
        flags["discovered_regions"].pop();self.data["pos"]=[-100,-60];self.write();self.assertEqual(self.case(),"FAIL")
        self.data["pos"]=[-8,2.3];flags["chests"].append("willowmere_quiet_chorus");self.write();self.assertEqual(self.case(),"FAIL")
    def test_bad_process_and_duplicate_marker(self):
        self.assertEqual(self.case(code=1),"FAIL");self.assertEqual(self.case(code=None),"FAIL");self.assertEqual(self.case(suffix="SCRIPT ERROR: bad call"),"FAIL");self.assertEqual(self.case(suffix="FAIL bow narrative"),"FAIL");self.assertEqual(self.case(suffix=MARKER+json.dumps(self.record)),"FAIL")
    def test_input_hash_does_not_accept_forgery(self):
        log=Path(self.directory.name)/"run.log";log.write_text("fake",encoding="utf8")
        entry=dict(log="run.log",save="continued.json",log_sha256="0"*64,save_sha256="0"*64)
        with self.assertRaises(ValueError):inspect_input(entry,Path(self.directory.name),"bow")

if __name__=="__main__":unittest.main()