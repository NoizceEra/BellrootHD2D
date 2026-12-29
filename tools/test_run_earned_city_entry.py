import json
from pathlib import Path
import tempfile
import unittest
from run_earned_city_entry import KEYS,STEPS,PETITION,CLOUD_KEYS,QUEST_REWARDS,EARLY_KEYS,TURTLE_KEYS,POST_KEYS,MARKER,classify,inspect_input
from run_earned_chorus import BELLS,FINALE

class CityReceiptTests(unittest.TestCase):
    def setUp(self):
        self.directory=tempfile.TemporaryDirectory();self.save=Path(self.directory.name)/"continued.json"
        self.gear={"weapon":"w_bow0","armour":"a_medium0"}
        self.record=dict(calling="bow",passed=True,alive=True,checks=45,failures=0,input_sha256="c"*64,steps=STEPS,voice_counts=[1,2,3],arrival=True,choice="free",city_owed="counts",objective="III - The Charter of Open Roads",gear=self.gear,companion="drizzlet",level=31,xp=1491,coins=7116,rep=586,visited=12)
        self.data={"class":"bow","level":31,"xp":1491,"pos":[3,8.5],"flags":{"coins":7116,"sky_rep":586,"sky":"free","dungeons":{"undercroft":1},"gear":self.gear,"companion":"drizzlet","bells_restored":BELLS,"chorus":True,"chests":[*EARLY_KEYS,*TURTLE_KEYS,*POST_KEYS,*CLOUD_KEYS,PETITION,"willowmere_count_first_2"],"testimonies":KEYS.copy(),"discovered_regions":["Chimecross","Willowmere","Cloudgrove","Lebellia"],"cloudgrove_intro_seen":True,"lebellia_intro_seen":True,"quests":{**{q:{"done":True} for q in FINALE},**{q:{"done":True,"n":n} for q,n,*_ in QUEST_REWARDS}}}}
        self.write()
    def tearDown(self):self.directory.cleanup()
    def write(self):self.save.write_text(json.dumps(self.data),encoding="utf8")
    def case(self,patch=None,code=0,suffix=""):
        return classify(MARKER+json.dumps(dict(self.record,**(patch or {})))+"\n"+suffix,code,"bow","c"*64,self.save)["status"]
    def test_exact_pass(self):self.assertEqual(self.case(),"PASS")
    def test_bad_receipt(self):
        for patch in ({"steps":STEPS[:-1]},{"voice_counts":[1,3,3]},{"arrival":False},{"choice":"tie"},{"city_owed":"hearing"},{"companion":"mossbell"},{"checks":4}):self.assertEqual(self.case(patch),"FAIL",patch)
    def test_disk_state(self):
        flags=self.data["flags"];flags["chests"].remove(PETITION);self.write();self.assertEqual(self.case(),"FAIL")
        flags["chests"]+=[PETITION,PETITION];self.write();self.assertEqual(self.case(),"FAIL")
        flags["chests"].pop();flags["testimonies"].append(KEYS[0]);self.write();self.assertEqual(self.case(),"FAIL")
        flags["testimonies"].pop();flags["lebellia_intro_seen"]=False;self.write();self.assertEqual(self.case(),"FAIL")
        flags["lebellia_intro_seen"]=True;self.data["pos"]=[420,45];self.write();self.assertEqual(self.case(),"FAIL")
    def test_failures(self):
        self.assertEqual(self.case(code=1),"FAIL");self.assertEqual(self.case(code=None),"FAIL");self.assertEqual(self.case(suffix="SCRIPT ERROR: bad call"),"FAIL");self.assertEqual(self.case(suffix="FAIL bow action"),"FAIL");self.assertEqual(self.case(suffix=MARKER+json.dumps(self.record)),"FAIL")
    def test_prior_hash_forgery(self):
        log=Path(self.directory.name)/"run.log";log.write_text("fake",encoding="utf8")
        entry=dict(log="run.log",save="continued.json",log_sha256="0"*64,save_sha256="0"*64)
        with self.assertRaises(ValueError):inspect_input(entry,Path(self.directory.name),"bow")
if __name__=="__main__":unittest.main()
