extends SceneTree
## Texture-memory ratchet (opt 2026-12-19 08:45): the 84 hero sprite
## sheets (art/heroes, all 1200x640) imported lossless, so each sat
## resident at 4 B/px RGBA8 once loaded (249.0 MiB across the set,
## 2.93 MiB per sheet). Basis Universal import (compress/mode=4)
## transcodes to DXT5/ETC2 at 1 B/px resident (249.0 -> 62.3 MiB set)
## while the stored .ctex stays below the PNG bytes, so web download
## does not grow, unlike raw VRAM mode=2. This was the 07:45 queue
## item, gated on a portrait close-up check: decompressed vs source
## PNG lit-pixel MAE and alpha>=0.5 mask diff on archer/fox_rowan/
## beetle_brindle recorded in docs/COLOR_AND_OPTIMIZATION.md (08:45
## wave); heroes render at a few hundred screen px, far below the
## 1200x640 sheet resolution.
const SAMPLE := ["archer", "fox_rowan", "beetle_brindle", "bellstaff"]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _init() -> void:
	var sheets := 0
	var dir := DirAccess.open("res://art/heroes")
	check(dir != null, "art/heroes opens")
	if dir != null:
		for file in dir.get_files():
			if not file.ends_with(".png"):
				continue
			sheets += 1
			var import_text := FileAccess.get_file_as_string(
				"res://art/heroes/" + file + ".import")
			check(import_text.contains("compress/mode=4"),
				file + " imports Basis Universal")
	check(sheets >= 84, "hero sheet census >= 84, got %d" % sheets) # 84 tracked 2026-12-22
	for id in SAMPLE:
		var path: String = "res://art/heroes/" + id + ".png"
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
	print("hero_texture_budget_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
