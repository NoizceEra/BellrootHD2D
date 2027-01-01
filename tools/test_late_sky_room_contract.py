
"""Fail-closed source contract regressions; no repository file is edited."""
from pathlib import Path
from fnmatch import fnmatch
import re
from unittest import TestCase, main, mock
from split_web_pack import late_sky_room_glbs, late_sky_resident_atlases, LATE_SKY_RESIDENT_ATLAS, PROJECT


class LateSkyRoomContract(TestCase):
    def test_exact_membership(self):
        self.assertEqual(len(late_sky_room_glbs()), 48)

    def mutant(self, file, old, new, error, function=late_sky_room_glbs):
        original = Path.read_text
        hits = []

        def read(path, *args, **kwargs):
            body = original(path, *args, **kwargs)
            if path.name == file:
                self.assertIn(old, body)
                hits.append(path)
                return body.replace(old, new, 1)
            return body

        with mock.patch.object(Path, "read_text", read):
            with self.assertRaisesRegex(RuntimeError, error):
                function()
        self.assertEqual(len(hits), 1)

    def test_resident_not_excluded(self):
        self.assertEqual(late_sky_resident_atlases(), {LATE_SKY_RESIDENT_ATLAS})
        preset = (PROJECT / "export_presets.cfg").read_text(encoding="utf8")
        web_excludes = re.search(r'exclude_filter="([^"]+)"', preset)[1].split(",")
        self.assertFalse(any(fnmatch(LATE_SKY_RESIDENT_ATLAS, x.strip()) for x in web_excludes))

    def test_resident_reassigned_to_mainland(self):
        self.mutant("hinterland_residents.gd", '"nimbus_camp": {', '"inn": {',
                    "resident atlas owner changed", late_sky_resident_atlases)

    def test_resident_extra_consumer(self):
        self.mutant("scenery.gd", "extends RefCounted",
                    "extends RefCounted\n# owl_wayfinder_festival",
                    "resident atlas acquired a new consumer", late_sky_resident_atlases)

    def test_moved_door(self):
        self.mutant("interiors.gd", "Vector3(274,0,-131.8)", "Vector3(0,0,0)",
                    "room door changed")

    def test_changed_site_region(self):
        self.mutant("hinterland_sites.gd",
                    '"Aetherfern Windhouse","region":"cloudgrove"',
                    '"Aetherfern Windhouse","region":"mainland"', "site changed")

    def test_new_room_consumer(self):
        self.mutant("festival_skyroot_b27_interior_props.gd",
                    '"cloudgrove_wind_festival": [', '"inn": [',
                    "kit ownership changed")

    def test_eager_room_boot(self):
        self.mutant("interiors.gd",
                    'if "--qa-eager-rooms" in OS.get_cmdline_user_args():',
                    "if true:", "eager construction changed")

    def test_bark_hook_changed(self):
        self.mutant("interiors.gd",
                    'preload("res://scripts/crypt_orrery_b30_interior_props.gd").build(world,id,c)',
                    'load("res://scripts/crypt_orrery_b30_interior_props.gd").build(world,id,c)',
                    "kit ownership changed")

    def test_late_kit_leaked_into_mainland_scenery(self):
        self.mutant("scenery.gd", "extends RefCounted",
                    "extends RefCounted\n# art/models/festival_skyroot_interiors_b27",
                    "kit ownership changed")


if __name__ == "__main__":
    main()
