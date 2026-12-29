import json
from pathlib import Path
import tempfile
import unittest
from run_earned_city_rook import MARKER, STEPS, expected_added, classify, unchanged_lineage, inspect_input

class RookReceiptTests(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory();self.original=Path(self.temp.name)/"original.json";self.save=Path(self.temp.name)/"continued.json"
        self.data={"class":"bow","level":31,"xp":1491,"pos":[3,8.5],"build":{"str":4},"flags":{"chests":["prior"],"coins":7116,"gear":{"weapon":"w_bow0","armour":"a_medium0"},"sky":"free","sky_rep":586,"companion":"drizzlet","testimonies":["a","b","c"],"quests":{"x":{"done":True}}}}
        self.original.write_text(json.dumps(self.data),encoding="utf8")
        self.data["flags"]["chests"]+=expected_added("bow")
        self.record=dict(calling="bow",passed=True,alive=True,checks=90,failures=0,input_sha256="e"*64,steps=STEPS,rounds_order=[1,2,0],marks_order=[0,1,2,3,4],denied_rook=True,denied_mark=True,record_side="blank",council="many",city_owed="survey",objective="III - The Charter of Open Roads",gear=self.data["flags"]["gear"],companion="drizzlet",level=31,xp=1491,coins=7116,rep=586,choice="free",visited=20)
        self.write()
    def tearDown(self):self.temp.cleanup()
    def write(self):self.save.write_text(json.dumps(self.data),encoding="utf8")
    def case(self,patch=None,code=0,suffix=""):
        return classify(MARKER+json.dumps(dict(self.record,**(patch or {})))+"\n"+suffix,code,"bow","e"*64,self.original,self.save)["status"]
    def test_exact_receipt(self):self.assertEqual(self.case(),"PASS")
    def test_reject_bad_receipt(self):
        for patch in ({"steps":STEPS[:-1]},{"rounds_order":[1,1,0]},{"marks_order":[0,2,4]},{"denied_rook":False},{"denied_mark":False},{"record_side":"both"},{"council":"one"},{"city_owed":"rounds"},{"companion":"mossbell"},{"checks":4}):
            self.assertEqual(self.case(patch),"FAIL",patch)
    def test_exact_delta(self):
        self.data["flags"]["chests"].append("lebellia_rook_met");self.write();self.assertFalse(unchanged_lineage(self.original,self.save,"bow"))
        self.data["flags"]["chests"].pop();self.data["flags"]["coins"]+=1;self.write();self.assertEqual(self.case(),"FAIL")
    def test_wrong_gates(self):
        self.data["flags"]["coins"]=7116
        self.data["flags"]["chests"].remove("lebellia_chalk_marks");self.write();self.assertEqual(self.case(),"FAIL")
    def test_bad_logs(self):
        self.assertEqual(self.case(code=1),"FAIL");self.assertEqual(self.case(code=None),"FAIL")
        for suffix in ("SCRIPT ERROR: bad call","FAIL bow action",MARKER+json.dumps(self.record)):self.assertEqual(self.case(suffix=suffix),"FAIL")
    def test_prior_forgery(self):
        log=Path(self.temp.name)/"run.log";log.write_text("fake",encoding="utf8")
        entry=dict(log="run.log",save="continued.json",log_sha256="0"*64,save_sha256="0"*64,input_save="original.json",input_save_sha256="0"*64)
        with self.assertRaises(ValueError):inspect_input(entry,Path(self.temp.name),Path(self.temp.name),"bow")
if __name__=="__main__":unittest.main()
