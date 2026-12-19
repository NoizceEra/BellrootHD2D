extends SceneTree
## Texture-memory ratchet (opt 2026-12-19 09:45): the 128 capital
## citizen sheets (art/capital_pixel, all 800x640) imported lossless,
## so each sat resident at 4 B/px RGBA8 once loaded (250.0 MiB across
## the set, 1.95 MiB per sheet). Basis Universal import
## (compress/mode=4) transcodes to DXT5/ETC2 at 1 B/px resident
## (250.0 -> 62.5 MiB set) while the stored .ctex stays below the PNG
## bytes, so web download does not grow, unlike raw VRAM mode=2.
## Citizens render at a few hundred screen px, far below the 800x640
## sheet resolution; decompressed-vs-source lit MAE and alpha mask
## diff recorded in docs/COLOR_AND_OPTIMIZATION.md (09:45 wave).
const SAMPLE := ["anise", "chorus_harpist", "crown_north"]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _init() -> void:
	var sheets := 0
	var dir := DirAccess.open("res://art/capital_pixel")
	check(dir != null, "art/capital_pixel opens")
	if dir != null:
		for file in dir.get_files():
			if not file.ends_with(".png"):
				continue
			sheets += 1
			var import_text := FileAccess.get_file_as_string(
				"res://art/capital_pixel/" + file + ".import")
			check(import_text.contains("compress/mode=4"),
				file + " imports Basis Universal")
	check(sheets >= 128, "citizen sheet census >= 128, got %d" % sheets)
	for id in SAMPLE:
		var path: String = "res://art/capital_pixel/" + id + ".png"
		var tex: Texture2D = load(path)
		check(tex != null, id + " texture loads")
		if tex == null:
			continue
		var img := tex.get_image()
		var bytes_per_px := float(img.get_data().size()) \
			/ (tex.get_size().x * tex.get_size().y)
		check(bytes_per_px <= 1.01,
			"%s resident %.2f B/px <= 1.01" % [id, bytes_per_px])
		check(tex.get_size() == Vector2(800, 640),
			id + " keeps full sheet resolution")
	print("capital_pixel_texture_budget_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
