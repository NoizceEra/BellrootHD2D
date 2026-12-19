extends SceneTree
## Texture-memory ratchet (opt 2026-12-19 07:45): the 63 enemy sprite
## sheets (art/enemies) imported lossless, so each sat resident at
## 4 B/px RGBA8 once spawned (375.5 MiB across the set; a 2880x1536
## warden sheet alone 16.9 MiB, the 18 1920x1024 sheets 7.5 MiB each).
## Basis Universal import (compress/mode=4) transcodes to DXT5/ETC2 at
## 1 B/px resident (375.5 -> 93.9 MiB set) while the stored .ctex stays
## at or below the PNG bytes, so web download does not grow, unlike raw
## VRAM mode=2. Alpha-edge check: decompressed vs source PNG on
## boss/willowsnap_gharial/imp, lit-pixel MAE and alpha>=0.5 mask diff
## recorded in docs/COLOR_AND_OPTIMIZATION.md (07:45 wave); sprites
## render at a few hundred screen px, far below sheet resolution.
## Hero/citizen sheets stay lossless for now (player-facing portraits).
const SAMPLE := ["boss", "willowsnap_gharial", "imp", "stormwarden"]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _init() -> void:
	var sheets := 0
	var dir := DirAccess.open("res://art/enemies")
	check(dir != null, "art/enemies opens")
	if dir != null:
		for file in dir.get_files():
			if not file.ends_with(".png"):
				continue
			sheets += 1
			var import_text := FileAccess.get_file_as_string(
				"res://art/enemies/" + file + ".import")
			check(import_text.contains("compress/mode=4"),
				file + " imports Basis Universal")
	check(sheets >= 63, "enemy sheet census >= 63, got %d" % sheets)
	for id in SAMPLE:
		var path: String = "res://art/enemies/" + id + ".png"
		var tex: Texture2D = load(path)
		check(tex != null, id + " texture loads")
		if tex == null:
			continue
		var img := tex.get_image()
		var bytes_per_px := float(img.get_data().size()) \
			/ (tex.get_size().x * tex.get_size().y)
		check(bytes_per_px <= 1.01,
			"%s resident %.2f B/px <= 1.01" % [id, bytes_per_px])
		check(tex.get_size().x >= 1440.0,
			id + " keeps full sheet resolution")
	print("enemy_texture_budget_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
