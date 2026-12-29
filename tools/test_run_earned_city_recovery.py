import copy
import json
import pathlib
import tempfile
import unittest
import run_earned_city_recovery as recovery

class RecoveryTests(unittest.TestCase):
    def test_missing_source_fails_closed(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaises(FileNotFoundError):
                recovery.initial(pathlib.Path(tmp))

    def test_untrusted_source_save_and_log_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=pathlib.Path(tmp)
            folder=root/"bow"/"save";folder.mkdir(parents=True)
            (folder/"continued.json").write_text("{}",encoding="utf8")
            (root/"bow"/"run.log").write_text("CITY_ENTRY_QA_RESULT {}",encoding="utf8")
            (root/"summary.json").write_text('{"cases":[]}',encoding="utf8")
            with self.assertRaisesRegex(ValueError,"identity mismatch"):
                recovery.initial(root)

    def test_no_marker_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=pathlib.Path(tmp)/"save.json";p.write_text("{}",encoding="utf8")
            self.assertEqual(recovery.classify_survey("PASS",0,"none",p,p)["status"],"FAIL")

    def test_duplicate_marker_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=pathlib.Path(tmp)/"save.json";p.write_text("{}",encoding="utf8")
            text=(recovery.MARKER+"{}\n")*2
            self.assertEqual(recovery.classify_survey(text,0,"none",p,p)["status"],"FAIL")

    def test_fake_marker_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=pathlib.Path(tmp)/"save.json";p.write_text("{}",encoding="utf8")
            self.assertEqual(recovery.classify_survey(recovery.MARKER+'{"passed":true,"checks":10000}',0,"none",p,p)["status"],"FAIL")


class SurveyLootTests(unittest.TestCase):
    # Synthetic classifier-only negative cases; never written into a game save.
    def fixture(self):
        old={"class":"bow","level":32,"xp":303,"pos":[3,8.5],"flags":{
            "bag":{"shard":57,"potion_red":2},"gear":{"weapon":"w_bow0","armour":"a_medium0"},
            "gear_seen":["a_medium0","w_bow0"],"bank":{},"companion":"drizzlet","sky":"free",
            "testimonies":[],"quests":{},"coins":7290,"mastery":{"bow":27218},
            "renaissance":{"creatures":{}},"chests":["earlier"],"untouched":1}}
        new=copy.deepcopy(old);new.update(level=33,xp=690)
        new["flags"].update(bag={"shard":63,"potion_red":2},coins=7880,mastery={"bow":29585},
                           renaissance={"creatures":{"shrill":3,"snarl":2,"knell":1}},
                           chests=["earlier",*[f"lebellia_survey_walked_{i}" for i in range(1,4)],"lebellia_survey_walked",
                                   *[f"lebellia_street_bells_{i}" for i in range(1,5)],"lebellia_street_bells","lebellia_night_yard_1","lebellia_night_yard"])
        return old,new

    def classified(self, old,new):
        with tempfile.TemporaryDirectory() as tmp:
            a,b=pathlib.Path(tmp)/"old.json",pathlib.Path(tmp)/"new.json"
            a.write_text(json.dumps(old),encoding="utf8");b.write_text(json.dumps(new),encoding="utf8")
            sha=recovery.digest(a)
            report=dict(passed=True,failures=0,alive=True,checks=114,steps=["reentry","survey","bells","gatehold"],
                denied_survey=True,survey_order=[0,1,2],bell_counts=[0,1,2,3,4],waves=[2,2,2],spawned=6,defeated=6,hold_casts=1,
                city_owed="northwatch",objective="III - The Charter of Open Roads",input_sha256=sha,calling="bow",
                gear=new["flags"]["gear"],companion="drizzlet",choice="free",level=new["level"],xp=new["xp"],coins=new["flags"]["coins"])
            return recovery.classify_survey(recovery.MARKER+json.dumps(report),0,sha,a,b)["status"]

    def grant(self,new,ids,count=1):
        for item in ids:new["flags"]["bag"][item]=count
        new["flags"]["gear_seen"]=sorted(set(new["flags"]["gear_seen"]) | set(ids))

    def test_no_gear_and_valid_rare_gear(self):
        a,b=self.fixture();self.assertEqual(self.classified(a,b),"PASS")
        self.grant(b,["gloves_3"]);self.assertEqual(self.classified(a,b),"PASS")

    def test_ineligible_item(self):
        for item in ("w_hammer3","a_heavy3","gloves_4","unknown"):
            with self.subTest(item=item):
                a,b=self.fixture();self.grant(b,[item]);self.assertEqual(self.classified(a,b),"FAIL")

    def test_duplicate_increment_excess_and_false_units(self):
        for count in (2,0,-1,True,1.5):
            with self.subTest(count=count):
                a,b=self.fixture();self.grant(b,["gloves_3"],count);self.assertEqual(self.classified(a,b),"FAIL")
        a,b=self.fixture();self.grant(b,recovery.SURVEY_GEAR);self.assertEqual(self.classified(a,b),"FAIL")

    def test_previously_owned_gear(self):
        a,b=self.fixture();self.grant(a,["gloves_3"]);self.grant(b,["gloves_3"],2)
        self.assertEqual(self.classified(a,b),"FAIL")

    def test_album_missing_duplicate_or_unrelated(self):
        for mutations in (["a_medium0","w_bow0"],["a_medium0","gloves_3","gloves_3","w_bow0"],["a_medium0","gloves_3","head_4","w_bow0"]):
            with self.subTest(album=mutations):
                a,b=self.fixture();self.grant(b,["gloves_3"]);b["flags"]["gear_seen"]=mutations
                self.assertEqual(self.classified(a,b),"FAIL")

    def test_altered_gear_coins_or_flags(self):
        for key,value in (("gear",{"weapon":"w_bow3","armour":"a_medium0"}),("coins",7881),("chests",[]),("untouched",2),("bank",{"gloves_3":1})):
            with self.subTest(key=key):
                a,b=self.fixture();self.grant(b,["gloves_3"]);b["flags"][key]=value
                self.assertEqual(self.classified(a,b),"FAIL")
        a,b=self.fixture();self.grant(b,["gloves_3"]);b["flags"]["bag"]["potion_red"]=3
        self.assertEqual(self.classified(a,b),"FAIL")
        a,b=self.fixture();b["xp"]=691;self.assertEqual(self.classified(a,b),"FAIL")

if __name__=="__main__":unittest.main()
