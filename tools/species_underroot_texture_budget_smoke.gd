extends SceneTree
## Texture-memory ratchet (opt 2026-12-19 11:45): species layer sheets
## (art/species/layers, 40 at 1200x640) and underroot wardrobe colour
## sheets (art/underroot/wardrobe, 32 at 1200x640) imported lossless,
## resident at 4 B/px RGBA8 (~211 MiB across the 72 colour sheets).
## Basis Universal import (compress/mode=4) transcodes to DXT5/ETC2 at
## 1 B/px resident (~53 MiB set). Species layers composite alpha-over
## with no depth sheets (species_look.gd), so Basis is safe there; the
## underroot *_d depth sheets deliberately stay lossless (mode=0)
## because look.gd composites by nearest depth value and the ramps
## step by ~1 grey level. This smoke guards both halves.
const SAMPLE := [
	"res://art/species/layers/fox_rowan_body.png",
	"res://art/species/layers/beetle_brindle_body.png",
	"res://art/underroot/wardrobe/cast_survey-lantern-coat.png",
	"res://art/underroot/wardrobe/melee_rootside-hearth-apron.png",
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func census(dir_path: String, colour_min: int, depth_min: int) -> void:
	var colour := 0
	var depth := 0
	var dir := DirAccess.open(dir_path)
	check(dir != null, dir_path + " opens")
	if dir == null:
		return
	for file in dir.get_files():
		if not file.ends_with(".png.import"):
			continue
		var import_text := FileAccess.get_file_as_string(dir_path + "/" + file)
		if file.ends_with("_d.png.import"):
			depth += 1
			check(import_text.contains("compress/mode=0"),
				file + " depth sheet stays lossless")
		else:
			colour += 1
			check(import_text.contains("compress/mode=4"),
				file + " colour sheet imports Basis Universal")
	check(colour >= colour_min,
		"%s colour census >= %d, got %d" % [dir_path, colour_min, colour])
	check(depth >= depth_min,
		"%s depth census >= %d, got %d" % [dir_path, depth_min, depth])

func _init() -> void:
	census("res://art/species/layers", 40, 0)
	census("res://art/underroot/wardrobe", 32, 32)
	for path in SAMPLE:
		var tex: Texture2D = load(path)
		check(tex != null, path + " texture loads")
		if tex == null:
			continue
		var img := tex.get_image()
		var bytes_per_px := float(img.get_data().size()) \
			/ (tex.get_size().x * tex.get_size().y)
		check(bytes_per_px <= 1.01,
			"%s resident %.2f B/px <= 1.01" % [path, bytes_per_px])
		check(tex.get_size() == Vector2(1200, 640),
			path + " keeps full sheet resolution")
	# Real runtime path: species_look decompresses + alpha-overs layers.
	var SpeciesLook := preload("res://scripts/species_look.gd")
	var frame: Image = SpeciesLook.compose(
		SpeciesLook.default_id("fox"), 0, 0)
	check(frame != null and not frame.is_empty(),
		"species compose returns a frame")
	if frame != null and not frame.is_empty():
		var lit := 0
		for y in frame.get_height():
			for x in frame.get_width():
				if frame.get_pixel(x, y).a > 0.5:
					lit += 1
		check(lit > 200, "species frame has lit pixels, got %d" % lit)
	print("species_underroot_texture_budget_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
