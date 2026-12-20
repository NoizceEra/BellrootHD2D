extends SceneTree
## Texture-memory ratchet (wave 39 slice B): the last large shipped
## non-Basis plates. Full census of shipped (non-export-excluded)
## textures: every sprite/layer colour set is already Basis; the
## remaining big lossless pool is the *_d depth sheets, which stay
## lossless on purpose (look.gd nearest-depth compositing, ~1 grey
## level ramps). What was left convertible: the two painted arrival
## crests (mode=1 lossy, 1536x1024 + 1518x1036 RGBA, 12.0 MiB
## resident), the title plate (1280x720 RGB, 2.64 MiB, preloaded by
## hud.gd at boot) and the Lebellia town atlas (1280x1190 RGB,
## 4.36 MiB, windows.gd guide) — 19.0 MiB resident set-wide at
## 3-4 B/px. All four are direct Texture2D plates (TextureRect),
## never decompress-and-cache, no depth data, so Basis Universal
## import (compress/mode=4, transcoded DXT5/ETC2 at ~1 B/px,
## ~5.3 MiB set-wide incl. block padding) is safe — same treatment
## the sprite sheets already have. Storybook/icons/UI sheets stay
## lossless: ~7 MiB combined across ~500 tiny sheets, pixel-crisp
## UI, Basis stored size would not reliably shrink.
const PLATES := [
	["res://art/arrivals/chimecross_painted.png", Vector2(1536, 1024)],
	["res://art/arrivals/cloudgrove_painted.png", Vector2(1518, 1036)],
	["res://art/title.png", Vector2(1280, 720)],
	["res://art/living_world/lebellia_town.png", Vector2(1280, 1190)],
]
## Resident ceiling for the set: Basis at 1 B/px plus 4x4 block
## padding on the two non-multiple-of-4 plates is ~5.34 MiB;
## 5.6 MiB leaves headroom without letting a lossless regression
## (19.0 MiB) back in.
const SET_RESIDENT_MAX_MIB := 5.6

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _init() -> void:
	var set_bytes := 0
	for entry in PLATES:
		var path: String = entry[0]
		var want_size: Vector2 = entry[1]
		var import_text := FileAccess.get_file_as_string(path + ".import")
		check(import_text.contains("compress/mode=4"),
			path + " imports Basis Universal")
		var tex: Texture2D = load(path)
		check(tex != null, path + " texture loads")
		if tex == null:
			continue
		check(tex.get_size() == want_size,
			"%s keeps full resolution %s, got %s"
			% [path, str(want_size), str(tex.get_size())])
		var img := tex.get_image()
		var bytes := img.get_data().size()
		set_bytes += bytes
		var bytes_per_px := float(bytes) \
			/ (tex.get_size().x * tex.get_size().y)
		check(bytes_per_px <= 1.01,
			"%s resident %.3f B/px <= 1.01" % [path, bytes_per_px])
		# Plate must not decode blank/flat: sample a coarse grid and
		# require real colour variance (painted gradients survive).
		# get_pixel on the compressed image is not meaningful, so
		# sample a decompressed copy (bytes above already measured).
		img = img.duplicate()
		img.decompress()
		var seen := {}
		var step_x := maxi(1, int(tex.get_size().x) / 32)
		var step_y := maxi(1, int(tex.get_size().y) / 32)
		var lit := 0
		for y in range(0, int(tex.get_size().y), step_y):
			for x in range(0, int(tex.get_size().x), step_x):
				var px := img.get_pixel(x, y)
				if px.a >= 0.5:
					lit += 1
					seen[px.to_rgba32() >> 8] = true
		check(lit > 100, path + " decodes with lit pixels")
		check(seen.size() > 32,
			"%s keeps painted colour variance (%d sampled colours)"
			% [path, seen.size()])
	var set_mib := float(set_bytes) / 1048576.0
	check(set_mib <= SET_RESIDENT_MAX_MIB,
		"painted plate set resident %.2f MiB <= %.1f (was 19.0 lossless/lossy)"
		% [set_mib, SET_RESIDENT_MAX_MIB])
	print("painted_plate_texture_budget_smoke: %d checks, %d failures, set resident %.2f MiB"
		% [checks, failures, set_mib])
	quit(1 if failures > 0 else 0)
