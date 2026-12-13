import unittest
from pathlib import Path
from release_identity import release_identity, stamp_release_html, TOKENS

PROJECT = Path(__file__).resolve().parents[1]

class ReleaseIdentityTests(unittest.TestCase):
    def test_builds(self):
        sha = "a" * 40
        actual = release_identity(PROJECT, sha, True)
        self.assertEqual(actual["build_label"], "Build aaaaaaaa")
        self.assertEqual(actual["commit"], sha)
        self.assertEqual(release_identity(PROJECT, sha)["build_label"], "Local build aaaaaaaa")
        self.assertEqual(release_identity(PROJECT, "<bad>", True)["commit"], "unknown")
        self.assertEqual(release_identity(PROJECT, "<bad>", True)["build_label"], "Local build")
    def test_templates(self):
        identity = release_identity(PROJECT, "b" * 40, True)
        for file, copies in [("playtest.html", 2), ("release-notes.html", 1)]:
            source = (PROJECT / "web" / file).read_text(encoding="utf-8")
            result = stamp_release_html(source, identity, copies)
            for token in TOKENS:
                self.assertNotIn(token, result)
            self.assertEqual(result.count(identity["version"]), copies)
            self.assertEqual(result.count(identity["build_label"]), copies)
        self.assertIn('href="/release-notes.html"', (PROJECT/"web/playtest.html").read_text(encoding="utf-8"))
    def test_invalid_template_and_escaping(self):
        identity = release_identity(PROJECT, "a" * 40)
        with self.assertRaises(ValueError):
            stamp_release_html("", identity, 1)
        identity["title"] = "<unsafe>"
        result = stamp_release_html(" ".join(TOKENS), identity, 1)
        self.assertIn("&lt;unsafe&gt;", result)
        self.assertNotIn("<unsafe>", result)

if __name__ == "__main__":
    unittest.main()
