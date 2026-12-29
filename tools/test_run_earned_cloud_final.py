import json
from pathlib import Path
import tempfile
import unittest
from run_earned_cloud_final import KEYS,STEPS,QUEST_REWARDS,EARLY_KEYS,TURTLE_KEYS,POST_KEYS,MARKER,classify,inspect_input
from run_earned_chorus import BELLS,FINALE

class CloudFinalReceiptTests(unittest.TestCase):
    def setUp(self):
        self.directory=tempfile.TemporaryDirectory();self.save=Path(self.directory.name)/"continued.json"
        self.gear={"weapon":"w_bow0","armour":"a_medium0"}
        self.record=dict(calling="bow",passed=True,alive=True,checks=175,failures=0,input_sha256="c"*64,steps=STEPS,perch_counts=[0,1,2,3,4],lit_counts=[2,2,5],waves=[2,3],spawned=5,defeated=5,roost_casts=20,
                         choice="free",owed="",city_owed="testimonies",objective="III - The Charter of Open Roads",gear=self.gear,companion="drizzlet",level=31,xp=1585,coins=7000,rep=580,visited=95)
        self.data={"class":"bow","level":31,"xp":1585,"pos":[8,-179.4],"flags":{"coins":7000,"sky_rep":580,"sky":"free","dungeons":{"undercroft":1},"gear":self.gear,"companion":"drizzlet","bells_restored":BELLS,"chorus":True,"chests":[*EARLY_KEYS,*TURTLE_KEYS,*POST_KEYS,*KEYS,"willowmere_count_first_2"],"discovered_regions":["Chimecross","Willowmere","Cloudgrove"],"cloudgrove_intro_seen":True,"quests":{**{q:{"done":True} for q in FINALE},**{q:{"done":True,"n":n} for q,n,*_ in QUEST_REWARDS}}}}
        self.write()
    def tearDown(self):self.directory.cleanup()
    def write(self):self.save.write_text(json.dumps(self.data),encoding="utf8")
    def case(self,patch=None,code=0,suffix=""):
        return classify(MARKER+json.dumps(dict(self.record,**(patch or {})))+"\n"+suffix,code,"bow","c"*64,self.save)["status"]
    def test_exact_pass(self):self.assertEqual(self.case(),"PASS")
    def test_bad_receipt(self):
        for patch in ({"steps":STEPS[:-1]},{"perch_counts":[1,2,3,4]},{"lit_counts":[2,5]},{"waves":[2,4]},{"spawned":4},{"defeated":4},{"roost_casts":0},{"choice":"tie"},{"owed":"wayfinder"},{"city_owed":"petition"},{"companion":"mossbell"},{"checks":4}):self.assertEqual(self.case(patch),"FAIL",patch)
    def test_disk_state(self):
        flags=self.data["flags"];flags["chests"].remove(KEYS[-1]);self.write();self.assertEqual(self.case(),"FAIL")
        flags["chests"].append(KEYS[-1]);flags["chests"].append(KEYS[-1]);self.write();self.assertEqual(self.case(),"FAIL")
        flags["chests"].pop();flags["sky"]="tie";self.write();self.assertEqual(self.case(),"FAIL")
        flags["sky"]="free";flags["quests"]["cg_anchor"]["done"]=False;self.write();self.assertEqual(self.case(),"FAIL")
        flags["quests"]["cg_anchor"]["done"]=True;flags["discovered_regions"].append("Lebellia");self.write();self.assertEqual(self.case(),"FAIL")
        flags["discovered_regions"].pop();self.data["pos"]=[30,-198];self.write();self.assertEqual(self.case(),"FAIL")
    def test_failures(self):
        self.assertEqual(self.case(code=1),"FAIL");self.assertEqual(self.case(code=None),"FAIL");self.assertEqual(self.case(suffix="SCRIPT ERROR: bad call"),"FAIL");self.assertEqual(self.case(suffix="FAIL bow action"),"FAIL");self.assertEqual(self.case(suffix=MARKER+json.dumps(self.record)),"FAIL")
    def test_prior_hash_forgery(self):
        log=Path(self.directory.name)/"run.log";log.write_text("fake",encoding="utf8")
        entry=dict(log="run.log",save="continued.json",log_sha256="0"*64,save_sha256="0"*64)
        with self.assertRaises(ValueError):inspect_input(entry,Path(self.directory.name),"bow")
if __name__=="__main__":unittest.main()
