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

if __name__=="__main__":unittest.main()
