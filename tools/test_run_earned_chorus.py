import json
from pathlib import Path
import tempfile
import unittest
from run_earned_chorus import BELLS,DONE_KEYS,FINALE,MARKER,STEPS,classify,confined


class ChorusReceiptTests(unittest.TestCase):
    def setUp(self):
        self.directory=tempfile.TemporaryDirectory()
        self.save=Path(self.directory.name)/"continued.json"
        self.gear={"weapon":"w_bow0","armour":"a_medium0"}
        self.record=dict(calling="bow",stage="crossing",exit=0,passed=True,alive=True,checks=145,failures=0,
                         input_sha256="a"*64,steps=list(STEPS),bells=BELLS,companion="drizzlet",gear=self.gear,
                         visited=141,level=25,xp=830,chorus=True,chorus_reward=True,orchard_casts=52,orchard_waves=[2,3,3],orchard_spawned=8,orchard_defeated=8,table_choice="open",
                         owed="",objective="A Light at the Garden Wall",crossing_rewards=FINALE,finale=True)
        self.data=dict(class_="bow",level=25,xp=830,flags=dict(gear=self.gear,bells_restored=BELLS,
                           companion="drizzlet",chests=[*DONE_KEYS,"chimecross_table_place_open"],chorus=True,
                           quests={"m24_watch":{"done":True,"n":4},"m24_lantern":{"done":True,"n":0}}))
        self.data["class"]=self.data.pop("class_")
        self.write()
    def tearDown(self):
        self.directory.cleanup()
    def write(self):
        self.save.write_text(json.dumps(self.data),encoding="utf8")
    def case(self, patch=None, code=0, suffix="",stage="crossing"):
        return classify(MARKER+json.dumps(dict(self.record,**(patch or {})))+"\n"+suffix,code,"bow",stage,"a"*64,self.save)["status"]
    def test_exact_success(self):
        self.assertEqual(self.case(),"PASS")
    def test_missing_wrong_or_duplicate_evidence(self):
        for patch in ({"steps":list(STEPS[:-1])},{"steps":[*STEPS[:-1],"table_seat"]},{"crossing_rewards":FINALE[:1]},
                      {"chorus_reward":False},{"orchard_casts":0},{"orchard_waves":[2,3]},{"orchard_defeated":9},{"table_choice":"road"},{"finale":False},{"input_sha256":"bad"},
                      {"calling":"blades"},{"visited":0},{"companion":"mossbell"},{"gear":{"weapon":"w_bow1","armour":"a_medium0"}}):
            self.assertEqual(self.case(patch),"FAIL",patch)
    def test_bad_disk_state_fails(self):
        self.data["flags"]["chests"].append(DONE_KEYS[0]); self.write(); self.assertEqual(self.case(),"FAIL")
        self.data["flags"]["chests"].pop(); self.data["flags"]["quests"]["m24_watch"]["n"]=2;self.write();self.assertEqual(self.case(),"FAIL")
        self.data["flags"]["quests"]["m24_watch"]["n"]=3;self.data["xp"]=831;self.write();self.assertEqual(self.case(),"FAIL")
    def test_failures_nonzero_and_duplicate_markers(self):
        self.assertEqual(self.case(code=1),"FAIL")
        self.assertEqual(self.case(code=None),"FAIL")
        self.assertEqual(self.case(suffix="SCRIPT ERROR: bad call"),"FAIL")
        self.assertEqual(self.case(suffix="FAIL bow quest reward"),"FAIL")
        self.assertEqual(self.case(suffix=MARKER+json.dumps(self.record)),"FAIL")
    def test_gauges_only_and_chorus_stage_are_distinct(self):
        flags=self.data["flags"];flags["chests"]=list(DONE_KEYS[:2]);flags["quests"]={};flags["chorus"]=False;self.write()
        patch=dict(stage="gauges_ropes",steps=list(STEPS[:2]),chorus=False,chorus_reward=False,orchard_casts=0,orchard_waves=[],orchard_spawned=0,orchard_defeated=0,table_choice="",owed="orchard",objective="The Chorus",crossing_rewards=[],finale=False)
        self.assertEqual(self.case(patch,stage="gauges_ropes"),"PASS")
        self.assertEqual(self.case(patch),"FAIL")
        flags["chests"]=[*DONE_KEYS,"chimecross_table_place_open"];flags["chorus"]=True;self.write()
        self.assertEqual(self.case(dict(stage="chorus",finale=False,objective="The Last Lantern Watch",crossing_rewards=[]),stage="chorus"),"PASS")
        self.assertEqual(self.case(dict(stage="chorus",finale=True),stage="chorus"),"FAIL")
    def test_path_confined(self):
        self.assertEqual(confined(Path(self.directory.name),"continued.json"),self.save.resolve())
        with self.assertRaises(ValueError):
            confined(Path(self.directory.name),str(Path(__file__).resolve()))


if __name__=="__main__":unittest.main()