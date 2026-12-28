import json
from pathlib import Path
import tempfile
import unittest
from run_earned_cloud_post import KEYS,STEPS,EARLY_KEYS,TURTLE_KEYS,MARKER,classify,inspect_input
from run_earned_chorus import BELLS,FINALE

class CloudPostReceiptTests(unittest.TestCase):
    def setUp(self):
        self.directory=tempfile.TemporaryDirectory(); self.save=Path(self.directory.name)/"continued.json"
        self.gear={"weapon":"w_bow0","armour":"a_medium0"}
        self.record=dict(calling="bow",passed=True,alive=True,checks=55,failures=0,input_sha256="c"*64,
                         steps=STEPS,fare=40,before_coins=4519,coins=4479,listener="Drizzlet licks a drop off the cable",owed="choice",objective="II - The Owls' Post",gear=self.gear,companion="drizzlet",level=25,xp=603,visited=24)
        self.data={"class":"bow","level":25,"xp":603,"pos":[85,-176.4],"flags":{"coins":4479,"gear":self.gear,"companion":"drizzlet","bells_restored":BELLS,"chorus":True,"chests":[*EARLY_KEYS,*TURTLE_KEYS,*KEYS,"willowmere_count_first_2"],"discovered_regions":["Chimecross","Willowmere","Cloudgrove"],"cloudgrove_intro_seen":True,"quests":{q:{"done":True} for q in FINALE}}}
        self.write()
    def tearDown(self): self.directory.cleanup()
    def write(self): self.save.write_text(json.dumps(self.data),encoding="utf8")
    def case(self,patch=None,code=0,suffix=""):
        return classify(MARKER+json.dumps(dict(self.record,**(patch or {})))+"\n"+suffix,code,"bow","c"*64,self.save)["status"]
    def test_exact_pass(self): self.assertEqual(self.case(),"PASS")
    def test_bad_receipt(self):
        for patch in ({"steps":STEPS[:-1]},{"fare":0},{"coins":4499},{"listener":"Puffernote"},{"owed":"seal"},{"objective":"The Stuck Skyway"},{"input_sha256":"bad"},{"companion":"mossbell"},{"checks":4}): self.assertEqual(self.case(patch),"FAIL",patch)
    def test_disk_state(self):
        flags=self.data["flags"]; flags["chests"].append(KEYS[-1]);self.write();self.assertEqual(self.case(),"FAIL")
        flags["chests"].pop();flags["chests"].remove(KEYS[0]);self.write();self.assertEqual(self.case(),"FAIL")
        flags["chests"].append(KEYS[0]);flags["cloudgrove_intro_seen"]=False;self.write();self.assertEqual(self.case(),"FAIL")
        flags["cloudgrove_intro_seen"]=True;flags["coins"]=4500;self.write();self.assertEqual(self.case(),"FAIL")
        flags["coins"]=4479;flags["quests"]["cg_watch"]={"done":True};self.write();self.assertEqual(self.case(),"FAIL")
        del flags["quests"]["cg_watch"];self.data["pos"]=[-8,2.3];self.write();self.assertEqual(self.case(),"FAIL")
    def test_failures(self):
        self.assertEqual(self.case(code=1),"FAIL");self.assertEqual(self.case(code=None),"FAIL");self.assertEqual(self.case(suffix="SCRIPT ERROR: bad call"),"FAIL");self.assertEqual(self.case(suffix="FAIL bow action"),"FAIL");self.assertEqual(self.case(suffix=MARKER+json.dumps(self.record)),"FAIL")
    def test_prior_hash_forgery(self):
        log=Path(self.directory.name)/"run.log";log.write_text("fake",encoding="utf8")
        entry=dict(log="run.log",save="continued.json",log_sha256="0"*64,save_sha256="0"*64)
        with self.assertRaises(ValueError):inspect_input(entry,Path(self.directory.name),"bow")
if __name__=="__main__":unittest.main()
