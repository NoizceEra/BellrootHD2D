"""Contract for tools/export_filter_audit.py on synthetic trees.

Run: python3 -m unittest discover -s tools -p test_export_filter_audit.py -v
"""
import subprocess
import tempfile
import unittest
from pathlib import Path

import export_filter_audit as audit_mod


def _write(root: Path, relative: str, data: bytes = b"x" * 64) -> None:
    path = root / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


class ExportFilterAudit(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        _write(self.root, "export_presets.cfg", (
            'include_filter="art/vfx/*.json"\n'
            'exclude_filter="art/vfx/fire/brazier/brazier.*, '
            'art/ambience/dead.ogg"\n').encode())
        _write(self.root, "scripts/combat.gd",
               b'const FX := ["fire/fireball"]\n')
        _write(self.root, "scripts/sfx.gd",
               b'const BEDS := {"village": "res://art/ambience/home.ogg"}\n')
        _write(self.root, "art/vfx/fire/fireball/fireball.png")
        _write(self.root, "art/vfx/fire/fireball/fireball.png.import",
               b"compress/mode=0\nmipmaps/generate=false\n")
        _write(self.root, "art/vfx/fire/brazier/brazier.png")
        _write(self.root, "art/ambience/home.ogg")
        _write(self.root, "art/ambience/home.ogg.import",
               b"loop=false\nloop_offset=0\n")
        _write(self.root, "art/ambience/dead.ogg")
        self._essential = audit_mod.ESSENTIAL_VFX
        audit_mod.ESSENTIAL_VFX = ("fire/fireball",)
        self._raw_allowlist = audit_mod.RAW_LOAD_ALLOWLIST
        audit_mod.RAW_LOAD_ALLOWLIST = {}
        self._raw_buffer_allowlist = audit_mod.RAW_BUFFER_ALLOWLIST
        audit_mod.RAW_BUFFER_ALLOWLIST = {}
        self._raw_buffer_guards = audit_mod.RAW_BUFFER_GUARDS
        audit_mod.RAW_BUFFER_GUARDS = {}
        self._dead_excluded = audit_mod.DEAD_EXCLUDED
        audit_mod.DEAD_EXCLUDED = ()
        self._required_includes = audit_mod.REQUIRED_INCLUDES
        audit_mod.REQUIRED_INCLUDES = ("art/vfx/*.json",)
        self._nonimportable = audit_mod.NONIMPORTABLE_ALLOWLIST
        audit_mod.NONIMPORTABLE_ALLOWLIST = {}
        _write(self.root, "art/vfx/fire/fireball/fireball.json")

    def tearDown(self):
        audit_mod.ESSENTIAL_VFX = self._essential
        audit_mod.RAW_LOAD_ALLOWLIST = self._raw_allowlist
        audit_mod.RAW_BUFFER_ALLOWLIST = self._raw_buffer_allowlist
        audit_mod.RAW_BUFFER_GUARDS = self._raw_buffer_guards
        audit_mod.DEAD_EXCLUDED = self._dead_excluded
        audit_mod.REQUIRED_INCLUDES = self._required_includes
        audit_mod.NONIMPORTABLE_ALLOWLIST = self._nonimportable
        self.tmp.cleanup()

    def test_classified_tree_passes(self):
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["vfx"]["unclassified"], [])
        self.assertEqual(result["ambience"]["dead_shipped"], [])

    def test_new_vfx_defaulting_in_fails(self):
        _write(self.root, "art/vfx/ice/newfx/newfx.png")
        result = audit_mod.audit(self.root)
        self.assertEqual(result["vfx"]["unclassified"],
                         ["art/vfx/ice/newfx/newfx.png"])
        self.assertTrue(result["problems"])

    def _side_tale_figures(self):
        _write(self.root, "scripts/side_tales.gd", (
            'const QUESTS := [{"figures": {"Pebble\'s aunt": "turtle_hesh_festival", '
            '"Lamplighter owl": "owl_wayfinder_rain", "Cook": "species:fox.courier.cap.none"}}]\n'
        ).encode())
        for name in ("turtle_hesh_festival", "owl_wayfinder_rain"):
            _write(self.root, f"art/heroes/{name}.png")
            _write(self.root, f"art/heroes/{name}.png.import",
                   b"compress/mode=0\nmipmaps/generate=false\n")

    def test_side_tale_live_figures_ship(self):
        self._side_tale_figures()
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["side_tale_figures"]["paths"], [
            "art/heroes/owl_wayfinder_rain.png",
            "art/heroes/turtle_hesh_festival.png"])

    def test_side_tale_excluded_live_figures_fail(self):
        self._side_tale_figures()
        cfg = self.root / "export_presets.cfg"
        cfg.write_text(cfg.read_text().replace(
            'art/ambience/dead.ogg"',
            'art/ambience/dead.ogg, art/heroes/owl_wayfinder_rain.png, '
            'art/heroes/turtle_hesh_festival.png"'))
        problems = audit_mod.audit(self.root)["problems"]
        for name in ("owl_wayfinder_rain", "turtle_hesh_festival"):
            self.assertTrue(any("SideTales live figure excluded" in p and name in p
                                for p in problems), problems)

    def test_side_tale_missing_authored_source_fails(self):
        self._side_tale_figures()
        (self.root / "art/heroes/owl_wayfinder_rain.png").unlink()
        problems = audit_mod.audit(self.root)["problems"]
        self.assertTrue(any("SideTales live figure source missing" in p
                            and "owl_wayfinder_rain" in p for p in problems), problems)

    def test_unreferenced_ambience_shipping_fails(self):
        _write(self.root, "art/ambience/orphan.ogg")
        result = audit_mod.audit(self.root)
        self.assertEqual(result["ambience"]["dead_shipped"],
                         ["art/ambience/orphan.ogg"])

    def test_stale_allowlist_entry_fails(self):
        audit_mod.ESSENTIAL_VFX = ("fire/fireball", "holy/gone")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("holy/gone" in p for p in result["problems"]))


    def _layer_tree(self, alias_bytes=b"same", exclude_alias=True):
        _write(self.root, "art/layers/cast_robe.png", b"same")
        _write(self.root, "art/layers/cast_robe.png.import",
               b"compress/mode=0\nmipmaps/generate=false\n")
        _write(self.root, "art/layers/cast_robe_d.png", alias_bytes)
        _write(self.root, "scripts/look.gd", (
            'const LAYER_ALIASES := {\n'
            '\t"cast_robe_d": "cast_robe",\n}\n').encode())
        cfg = (self.root / "export_presets.cfg").read_text()
        if exclude_alias:
            cfg = cfg.replace('art/ambience/dead.ogg"',
                              'art/ambience/dead.ogg, '
                              'art/layers/cast_robe_d.png"')
            (self.root / "export_presets.cfg").write_text(cfg)

    def test_layer_alias_passes_and_reports_saving(self):
        self._layer_tree()
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["layers"]["aliases"], 1)

    def test_diverged_layer_alias_fails(self):
        self._layer_tree(alias_bytes=b"different")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("diverged" in p for p in result["problems"]))

    def test_unexcluded_layer_alias_fails(self):
        self._layer_tree(exclude_alias=False)
        result = audit_mod.audit(self.root)
        self.assertTrue(any("still ships twice" in p
                            for p in result["problems"]))

    def test_unaliased_duplicate_layer_fails(self):
        _write(self.root, "art/layers/cast_a.png", b"twin")
        _write(self.root, "art/layers/cast_b.png", b"twin")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("byte-identical to shipped" in p
                            for p in result["problems"]))

    def _pinned_tree(self, sidecar=b"compress/mode=0\n"
                     b"mipmaps/generate=false\n"):
        _write(self.root, "art/capital_pixel/rat.png")
        if sidecar is not None:
            _write(self.root, "art/capital_pixel/rat.png.import", sidecar)

    def test_pinned_import_passes(self):
        self._pinned_tree()
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["pinned_imports"]["files"], 1)
        self.assertEqual(result["pinned_imports"]["missing"], 0)

    def test_pinned_import_missing_sidecar_fails(self):
        self._pinned_tree(sidecar=None)
        result = audit_mod.audit(self.root)
        self.assertEqual(result["pinned_imports"]["missing"], 1)
        self.assertTrue(any("no tracked .import" in p
                            for p in result["problems"]))

    def test_pinned_import_param_drift_fails(self):
        self._pinned_tree(sidecar=b"compress/mode=2\n"
                          b"mipmaps/generate=true\n")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("drifted from pinned" in p
                            for p in result["problems"]))

    def test_shipped_png_missing_sidecar_fails(self):
        _write(self.root, "art/storybook/page.png")
        result = audit_mod.audit(self.root)
        self.assertEqual(result["shipped_png_imports"]["missing"], 1)
        self.assertTrue(any("ships but has no tracked .import" in p
                            for p in result["problems"]))

    def test_shipped_png_mipmap_drift_fails(self):
        _write(self.root, "art/storybook/page.png")
        _write(self.root, "art/storybook/page.png.import",
               b"compress/mode=1\nmipmaps/generate=true\n")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("drifted from shipped-image" in p
                            for p in result["problems"]))

    def test_pinned_import_basis_passes(self):
        # Basis Universal (mode=4) is the pinned state for
        # capital_pixel citizens since the 2026-12-19 opt wave.
        self._pinned_tree(sidecar=b"compress/mode=4\n"
                          b"mipmaps/generate=false\n")
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])

    def test_shipped_jpg_missing_sidecar_fails(self):
        _write(self.root, "art/prologue/page_1.jpg")
        result = audit_mod.audit(self.root)
        self.assertEqual(result["shipped_png_imports"]["missing"], 1)
        self.assertTrue(any("page_1.jpg ships but has no tracked "
                            ".import" in p
                            for p in result["problems"]))

    def test_shipped_wav_missing_sidecar_fails(self):
        _write(self.root, "art/adventure_audio/hit.wav")
        result = audit_mod.audit(self.root)
        self.assertEqual(result["shipped_audio_imports"]["missing"], 1)
        self.assertTrue(any("hit.wav ships but has no tracked .import"
                            in p for p in result["problems"]))

    def test_shipped_ogg_loop_drift_fails(self):
        _write(self.root, "art/ambience/home.ogg.import",
               b"loop=true\nloop_offset=0\n")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("drifted from shipped-OGG" in p
                            for p in result["problems"]))

    def test_shipped_wav_param_drift_fails(self):
        _write(self.root, "art/ui_audio/click.wav")
        _write(self.root, "art/ui_audio/click.wav.import",
               b"compress/mode=0\nedit/loop_mode=1\n")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("drifted from shipped-WAV" in p
                            for p in result["problems"]))

    def test_excluded_audio_needs_no_sidecar(self):
        # dead.ogg is excluded in setUp and has no sidecar.
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["shipped_audio_imports"]["files"], 1)
        self.assertEqual(result["shipped_audio_imports"]["missing"], 0)

    def test_shipped_glb_missing_sidecar_fails(self):
        _write(self.root, "art/royal_interiors/throne.glb")
        result = audit_mod.audit(self.root)
        self.assertEqual(result["shipped_glb_imports"]["missing"], 1)
        self.assertTrue(any("throne.glb ships but has no tracked "
                            ".import" in p
                            for p in result["problems"]))

    def test_shipped_glb_param_drift_fails(self):
        _write(self.root, "art/royal_interiors/throne.glb")
        _write(self.root, "art/royal_interiors/throne.glb.import",
               b"meshes/generate_lods=false\n"
               b"meshes/create_shadow_meshes=true\n"
               b"animation/import=true\n")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("drifted from shipped-GLB" in p
                            for p in result["problems"]))

    def test_excluded_glb_needs_no_sidecar(self):
        _write(self.root, "art/capital_species_3d/rat.glb")
        cfg = (self.root / "export_presets.cfg").read_text()
        cfg = cfg.replace('art/ambience/dead.ogg"',
                          'art/ambience/dead.ogg, '
                          'art/capital_species_3d/*"')
        (self.root / "export_presets.cfg").write_text(cfg)
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["shipped_glb_imports"]["files"], 0)

    def test_untracked_sidecar_on_disk_fails_in_git_tree(self):
        # Regression 2026-12-21: 53 shipped GLBs had Godot-generated
        # .import sidecars sitting untracked in dev trees; the old
        # filesystem-exists check passed them while fresh clones
        # re-imported on exporter defaults. In a git tree the
        # sidecar must be in the index, not just on disk.
        _write(self.root, "art/royal_interiors/throne.glb")
        _write(self.root, "art/royal_interiors/throne.glb.import",
               b"meshes/generate_lods=true\n"
               b"meshes/create_shadow_meshes=true\n"
               b"animation/import=true\n")
        subprocess.run(["git", "init", "-q", str(self.root)],
                       check=True, capture_output=True)
        subprocess.run(
            ["git", "-C", str(self.root), "add", "-A", "--", ".",
             ":!art/royal_interiors/throne.glb.import"],
            check=True, capture_output=True)
        result = audit_mod.audit(self.root)
        self.assertEqual(result["shipped_glb_imports"]["missing"], 1)
        # Staging the sidecar pins it; the audit goes green.
        subprocess.run(
            ["git", "-C", str(self.root), "add",
             "art/royal_interiors/throne.glb.import"],
            check=True, capture_output=True)
        result = audit_mod.audit(self.root)
        self.assertEqual(result["shipped_glb_imports"]["missing"], 0)
        self.assertEqual(result["problems"], [])

    def test_shipped_font_missing_sidecar_fails(self):
        _write(self.root, "art/fonts/Display.ttf")
        result = audit_mod.audit(self.root)
        self.assertEqual(result["shipped_font_imports"]["missing"], 1)
        self.assertTrue(any("Display.ttf ships but has no tracked "
                            ".import" in p
                            for p in result["problems"]))

    def test_shipped_font_param_drift_fails(self):
        _write(self.root, "art/fonts/Display.ttf")
        _write(self.root, "art/fonts/Display.ttf.import",
               b"antialiasing=1\nhinting=1\n"
               b"subpixel_positioning=4\ncompress=true\n"
               b"multichannel_signed_distance_field=false\n")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("drifted from shipped-font" in p
                            for p in result["problems"]))

    def test_excluded_font_needs_no_sidecar(self):
        _write(self.root, "art/fonts/_base_bold.ttf")
        cfg = (self.root / "export_presets.cfg").read_text()
        cfg = cfg.replace('art/ambience/dead.ogg"',
                          'art/ambience/dead.ogg, '
                          'art/fonts/_base_bold.ttf"')
        (self.root / "export_presets.cfg").write_text(cfg)
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["shipped_font_imports"]["files"], 0)

    def test_raw_load_at_allowance_passes(self):
        audit_mod.RAW_LOAD_ALLOWLIST = {"scripts/enemy.gd": 2}
        _write(self.root, "scripts/enemy.gd", (
            'var a = Image.load_from_file(ProjectSettings'
            '.globalize_path("res://art/x.png"))\n'
            'var b = Image.load_from_file("res://art/y.png")\n'
        ).encode())
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["raw_loads"]["calls"], 2)
        self.assertEqual(result["raw_loads"]["allowance"], 2)

    def test_new_raw_load_fails(self):
        _write(self.root, "scripts/underroot/new.gd",
               b'var a = Image.load_from_file("res://art/x.png")\n')
        result = audit_mod.audit(self.root)
        self.assertTrue(any("scripts/underroot/new.gd has 1 raw"
                            in p for p in result["problems"]))

    def test_raw_load_over_allowance_fails(self):
        audit_mod.RAW_LOAD_ALLOWLIST = {"scripts/enemy.gd": 1}
        _write(self.root, "scripts/enemy.gd", (
            'var a = Image.load_from_file("res://art/x.png")\n'
            'var b = Image.load_from_file("res://art/y.png")\n'
        ).encode())
        result = audit_mod.audit(self.root)
        self.assertTrue(any("allowance 1" in p
                            for p in result["problems"]))

    def test_stale_raw_load_allowance_fails(self):
        audit_mod.RAW_LOAD_ALLOWLIST = {"scripts/gone.gd": 1}
        result = audit_mod.audit(self.root)
        self.assertTrue(any("ratchets down" in p
                            for p in result["problems"]))

    def test_reload_from_file_does_not_count(self):
        _write(self.root, "scripts/editor.gd",
               b'func f(): script.reload_from_file()\n')
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["raw_loads"]["calls"], 0)

    _BUFFER_SITE = (
        'var img = Image.new()\n'
        'img.load_png_from_buffer('
        'FileAccess.get_file_as_bytes(path))\n')

    def test_raw_buffer_at_allowance_passes(self):
        audit_mod.RAW_BUFFER_ALLOWLIST = {"scripts/look.gd": 2}
        audit_mod.RAW_BUFFER_GUARDS = {
            "scripts/look.gd": (
                'FIELD_OPTIONAL := "res://bellroot_optional/field/"',
                'not OS.has_feature("web")')}
        _write(self.root, "scripts/look.gd", (
            'const FIELD_OPTIONAL := '
            '"res://bellroot_optional/field/"\n'
            'var native = not OS.has_feature("web")\n'
            + self._BUFFER_SITE).encode())
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["raw_buffers"]["calls"], 2)
        self.assertEqual(result["raw_buffers"]["allowance"], 2)

    def test_new_raw_buffer_load_fails(self):
        _write(self.root, "scripts/new.gd",
               self._BUFFER_SITE.encode())
        result = audit_mod.audit(self.root)
        self.assertTrue(any("scripts/new.gd has 2 raw-buffer"
                            in p for p in result["problems"]))

    def test_lone_get_file_as_bytes_fails(self):
        _write(self.root, "scripts/new.gd",
               b'var b = FileAccess.get_file_as_bytes(path)\n')
        result = audit_mod.audit(self.root)
        self.assertTrue(any("scripts/new.gd has 1 raw-buffer"
                            in p for p in result["problems"]))

    def test_stale_raw_buffer_allowance_fails(self):
        audit_mod.RAW_BUFFER_ALLOWLIST = {"scripts/gone.gd": 2}
        result = audit_mod.audit(self.root)
        self.assertTrue(any("RAW_BUFFER_ALLOWLIST" in p
                            and "ratchets down" in p
                            for p in result["problems"]))

    def test_raw_buffer_guard_dropped_fails(self):
        audit_mod.RAW_BUFFER_ALLOWLIST = {"scripts/look.gd": 2}
        audit_mod.RAW_BUFFER_GUARDS = {
            "scripts/look.gd": ('not OS.has_feature("web")',)}
        _write(self.root, "scripts/look.gd",
               self._BUFFER_SITE.encode())
        result = audit_mod.audit(self.root)
        self.assertTrue(any("guard" in p and "is gone" in p
                            for p in result["problems"]))

    def test_excluded_png_needs_no_sidecar(self):
        _write(self.root, "art/vfx/fire/brazier/extra.png")
        cfg = (self.root / "export_presets.cfg").read_text()
        cfg = cfg.replace('art/ambience/dead.ogg"',
                          'art/ambience/dead.ogg, '
                          'art/vfx/fire/brazier/extra.png"')
        (self.root / "export_presets.cfg").write_text(cfg)
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])

    def test_dead_excluded_passes_and_reports_bytes(self):
        audit_mod.DEAD_EXCLUDED = (("art/ambience/dead.ogg", "dead"),)
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["dead_excluded"]["entries"], 1)

    def test_dead_excluded_missing_pattern_fails(self):
        audit_mod.DEAD_EXCLUDED = (("art/enemies/yeti.png", "yeti"),)
        result = audit_mod.audit(self.root)
        self.assertTrue(any("dead payload ships again" in p
                            for p in result["problems"]))

    def test_dead_excluded_live_token_fails(self):
        audit_mod.DEAD_EXCLUDED = (("art/ambience/dead.ogg", "home"),)
        result = audit_mod.audit(self.root)
        self.assertTrue(any("the art is live" in p
                            for p in result["problems"]))

    def _hero(self, stem):
        _write(self.root, f"art/heroes/{stem}.png")
        _write(self.root, f"art/heroes/{stem}.png.import",
               b"compress/mode=0\nmipmaps/generate=false\n")

    def test_unreferenced_hero_shipping_fails(self):
        self._hero("beetle_brindle_base")
        result = audit_mod.audit(self.root)
        self.assertEqual(result["heroes"]["dead_shipped"],
                         ["art/heroes/beetle_brindle_base.png"])
        self.assertTrue(any("dead payload; wire or DEAD_EXCLUDED" in p
                            for p in result["problems"]))

    def test_hero_named_in_content_json_passes(self):
        self._hero("fox_rowan_base")
        _write(self.root, "content/regions/town.json",
               b'{"sheet": "fox_rowan_base"}\n')
        cfg = (self.root / "export_presets.cfg").read_text()
        cfg = cfg.replace('include_filter="art/vfx/*.json"',
                          'include_filter="art/vfx/*.json, '
                          'content/regions/*.json"')
        (self.root / "export_presets.cfg").write_text(cfg)
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["heroes"]["shipped"], 1)

    def test_excluded_hero_needs_no_reference(self):
        self._hero("owl_archivist_festival")
        cfg = (self.root / "export_presets.cfg").read_text()
        cfg = cfg.replace('art/ambience/dead.ogg"',
                          'art/ambience/dead.ogg, '
                          'art/heroes/owl_archivist_festival.png"')
        (self.root / "export_presets.cfg").write_text(cfg)
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["heroes"]["shipped"], 0)

    def test_required_include_dropped_fails(self):
        audit_mod.REQUIRED_INCLUDES = ("content/regions/*.json",)
        result = audit_mod.audit(self.root)
        self.assertTrue(any("web silently loses" in p
                            for p in result["problems"]))

    def test_allowlisted_ogv_and_res_pass(self):
        _write(self.root, "scripts/film.gd",
               b'const FILM := "res://art/arrivals/intro.ogv"\n'
               b'const BAKED := "res://art/baked/%s.res"\n')
        _write(self.root, "art/arrivals/intro.ogv")
        _write(self.root, "art/baked/map.res")
        audit_mod.NONIMPORTABLE_ALLOWLIST = {
            "art/arrivals/intro.ogv": "live film",
            "art/baked/map.res": "baked map"}
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["nonimportable"]["files"], 3)

    def test_new_ogv_defaulting_in_fails(self):
        _write(self.root, "art/arrivals/second.ogv")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("unclassified file" in p
                            for p in result["problems"]))

    def test_stale_nonimportable_entry_fails(self):
        audit_mod.NONIMPORTABLE_ALLOWLIST = {
            "art/baked/gone.res": "baked map"}
        result = audit_mod.audit(self.root)
        self.assertTrue(any("drop the stale entry" in p
                            for p in result["problems"]))

    def test_unincluded_manifest_json_shipping_fails(self):
        _write(self.root, "art/models/kit/MANIFEST.json", b"{}\n")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("matches no include_filter" in p
                            for p in result["problems"]))

    def test_excluded_manifest_json_passes_and_counts(self):
        _write(self.root, "art/models/kit/MANIFEST.json", b"{}\n")
        cfg = (self.root / "export_presets.cfg").read_text()
        cfg = cfg.replace('art/ambience/dead.ogg"',
                          'art/ambience/dead.ogg, '
                          'art/*MANIFEST.json"')
        (self.root / "export_presets.cfg").write_text(cfg)
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(
            result["nonimportable"]["dead_json_excluded"], 1)

    def test_res_without_baked_loader_fails(self):
        _write(self.root, "art/baked/map.res")
        audit_mod.NONIMPORTABLE_ALLOWLIST = {
            "art/baked/map.res": "baked map"}
        result = audit_mod.audit(self.root)
        self.assertTrue(any("loader pattern is gone" in p
                            for p in result["problems"]))

    def test_required_include_matching_nothing_fails(self):
        cfg = (self.root / "export_presets.cfg").read_text()
        cfg = cfg.replace('include_filter="art/vfx/*.json"',
                          'include_filter="art/vfx/*.json, '
                          'content/regions/*.json"')
        (self.root / "export_presets.cfg").write_text(cfg)
        audit_mod.REQUIRED_INCLUDES = ("content/regions/*.json",)
        result = audit_mod.audit(self.root)
        self.assertTrue(any("matches no file" in p
                            for p in result["problems"]))


if __name__ == "__main__":
    unittest.main()
