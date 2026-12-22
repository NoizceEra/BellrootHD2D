extends SceneTree
## Texture-memory ratchet (opt 2026-12-19 10:45): the classic wardrobe
## colour sheets (art/layers, 1200x640) imported lossless, resident at
## 4 B/px RGBA8 (2.93 MiB per sheet, ~645 MiB across the 220 imported
## colour sheets). Basis Universal import (compress/mode=4) transcodes
## to DXT5/ETC2 at 1 B/px resident (~161 MiB set).
## The *_d depth sheets deliberately stay lossless (mode=0): look.gd
## composites layers by nearest depth value and the depth ramps step by
## ~1 grey level, so lossy Basis error could flip layer ordering where
## two layers sit close. This smoke guards both halves of that split.
## 9 crest alias PNGs ship excluded (export_presets.cfg) with no
## committed .import; look.gd resolves them to their heavy_* canonicals.
const SAMPLE := ["cast_body", "cast_robe0", "melee_sword1"]
# Export-excluded crest aliases: no committed .import, but a local
# editor import generates untracked mode=0 sidecars on disk -- skip
# them or every warm worktree false-fails (QA 2026-12-22).
const ALIAS_NO_IMPORT := [
	"melee_order_arcanist_crest.png.import",
	"melee_order_arcanist_crest_d.png.import",
	"melee_order_knight_crest.png.import",
	"melee_order_knight_crest_d.png.import",
	"melee_order_ranger_crest_d.png.import",
	"melee_order_skywarden_crest.png.import",
	"melee_order_skywarden_crest_d.png.import",
	"melee_order_windblade_crest.png.import",
	"melee_order_windblade_crest_d.png.import",
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _init() -> void:
	var colour := 0
	var depth := 0
	var dir := DirAccess.open("res://art/layers")
	check(dir != null, "art/layers opens")
	if dir != null:
		for file in dir.get_files():
			if not file.ends_with(".png.import") or file in ALIAS_NO_IMPORT:
				continue
			var import_text := FileAccess.get_file_as_string(
				"res://art/layers/" + file)
			if file.ends_with("_d.png.import"):
				depth += 1
				check(import_text.contains("compress/mode=0"),
					file + " depth sheet stays lossless")
			else:
				colour += 1
				check(import_text.contains("compress/mode=4"),
					file + " colour sheet imports Basis Universal")
	check(colour >= 220, "colour sheet census >= 220, got %d" % colour)
	check(depth >= 219, "depth sheet census >= 219, got %d" % depth)
	for id in SAMPLE:
		var path: String = "res://art/layers/" + id + ".png"
		var tex: Texture2D = load(path)
		check(tex != null, id + " texture loads")
		if tex == null:
			continue
		var img := tex.get_image()
		var bytes_per_px := float(img.get_data().size()) \
			/ (tex.get_size().x * tex.get_size().y)
		check(bytes_per_px <= 1.01,
			"%s resident %.2f B/px <= 1.01" % [id, bytes_per_px])
		check(tex.get_size() == Vector2(1200, 640),
			id + " keeps full sheet resolution")
	# The real runtime path: look.gd decompresses + composites by depth.
	var Look := preload("res://scripts/look.gd")
	var frame: Image = Look.compose("look:robe0.none.staff0", 0, 0)
	check(frame != null and not frame.is_empty(), "look compose returns a frame")
	if frame != null and not frame.is_empty():
		var lit := 0
		for y in frame.get_height():
			for x in frame.get_width():
				if frame.get_pixel(x, y).a > 0.5:
					lit += 1
		check(lit > 200, "composed frame has lit pixels, got %d" % lit)
	print("layers_texture_budget_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
