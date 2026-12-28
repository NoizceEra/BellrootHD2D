import json
from pathlib import Path
import tempfile
import unittest
from run_earned_regent import STEPS,QUEST_REWARDS,EARLY_KEYS,TURTLE_KEYS,POST_KEYS,MARKER,classify,inspect_input
from run_earned_chorus import BELLS,FINALE

class RegentReceiptTests(unittest.TestCase):
    def setUp(self):
        self.directory=tempfile.TemporaryDirectory();self.save=Path(self.directory.name)/"continued.json"
        self.gear={"weapon":"w_bow0","armour":"a_medium0"}
        self.tracked={q:n for q,n,*_ in QUEST_REWARDS}
        self.build=dict(attrs_spent=48,skills_spent=13,attrs={"agility":34,"vigor":16},talents={"vigor":3,"ward":3,"second_wind":1,"power":3,"focus":3},level=25)
        self.rewards=[dict(q=q,kills=n,xp=xp,coins=coins,rep=rep,items=items) for q,n,xp,coins,rep,items in QUEST_REWARDS]
        self.record=dict(calling="bow",passed=True,alive=True,checks=95,failures=0,input_sha256="c"*64,steps=STEPS,
                         build=self.build,supplies=[dict(item=i,qty=5,cost=125) for i in ["potion_red"]*3+["potion_blue"]*2],rewards=self.rewards,
                         floors=[dict(floor=i,foes=n,coins=100*i) for i,n in enumerate((4,5,6,1),1)],tracked=self.tracked,
                         choice="free",owed="perches",objective="II - The Owls' Post",gear=self.gear,companion="drizzlet",level=30,xp=857,coins=7000,rep=540,visited=85,casts=[130,14,20,0])
        self.data={"builds":{"bow":{"attrs":self.build["attrs"],"talents":self.build["talents"]}},"class":"bow","level":30,"xp":857,"pos":[30,-197.9],"flags":{"coins":7000,"sky_rep":540,"sky":"free","dungeons":{"undercroft":1},"gear":self.gear,"companion":"drizzlet","bells_restored":BELLS,"chorus":True,"chests":[*EARLY_KEYS,*TURTLE_KEYS,*POST_KEYS,"willowmere_count_first_2"],"discovered_regions":["Chimecross","Willowmere","Cloudgrove"],"cloudgrove_intro_seen":True,"quests":{**{q:{"done":True} for q in FINALE},**{q:{"done":True,"n":n} for q,n,*_ in QUEST_REWARDS}}}}
        self.write()
    def tearDown(self): self.directory.cleanup()
    def write(self):self.save.write_text(json.dumps(self.data),encoding="utf8")
    def case(self,patch=None,code=0,suffix=""):
        return classify(MARKER+json.dumps(dict(self.record,**(patch or {})))+"\n"+suffix,code,"bow","c"*64,self.save)["status"]
    def test_exact_pass(self):self.assertEqual(self.case(),"PASS")
    def test_bad_receipt(self):
        for patch in ({"steps":STEPS[:-1]},{"supplies":[]},{"floors":[]},{"rewards":[]},{"tracked":{"cg_anchor":2}},{"choice":"tie"},{"owed":"seal"},{"companion":"mossbell"},{"casts":[0,0,0,0]},{"checks":4}):self.assertEqual(self.case(patch),"FAIL",patch)
    def test_disk_state(self):
        flags=self.data["flags"];flags["quests"]["cg_watch"]["n"]=4;self.write();self.assertEqual(self.case(),"FAIL")
        flags["quests"]["cg_watch"]["n"]=5;flags["quests"]["cg_anchor"]["done"]=False;self.write();self.assertEqual(self.case(),"FAIL")
        flags["quests"]["cg_anchor"]["done"]=True;flags["sky"]="tie";self.write();self.assertEqual(self.case(),"FAIL")
        flags["sky"]="free";flags["dungeons"]["undercroft"]=2;self.write();self.assertEqual(self.case(),"FAIL")
        flags["dungeons"]["undercroft"]=1;flags["chests"].remove(POST_KEYS[0]);self.write();self.assertEqual(self.case(),"FAIL")
    def test_failures(self):
        self.assertEqual(self.case(code=1),"FAIL");self.assertEqual(self.case(code=None),"FAIL");self.assertEqual(self.case(suffix="SCRIPT ERROR: bad call"),"FAIL");self.assertEqual(self.case(suffix="FAIL bow action"),"FAIL");self.assertEqual(self.case(suffix=MARKER+json.dumps(self.record)),"FAIL")
    def test_prior_hash_forgery(self):
        log=Path(self.directory.name)/"run.log";log.write_text("fake",encoding="utf8")
        entry=dict(log="run.log",save="continued.json",log_sha256="0"*64,save_sha256="0"*64)
        with self.assertRaises(ValueError):inspect_input(entry,Path(self.directory.name),"bow")
if __name__=="__main__":unittest.main()
