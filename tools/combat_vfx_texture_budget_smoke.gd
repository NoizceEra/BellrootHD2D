extends SceneTree
## Texture-memory ratchet (opt 2026-12-19 06:45): the 91 combat pixelfx
## sheets (art/vfx minus weather minus preview contact sheets) imported
## lossless/lossy, so each sat resident at 4 B/px RGBA8 once cast
## (657 MiB across the set; the 25 web-shipped sheets alone 204 MiB).
## Basis Universal import (compress/mode=4) transcodes to DXT5/ETC2 at
## 1 B/px resident while the stored .ctex stays smaller than the PNG
## (meteor 994 KB vs 1869 KB PNG), so web download shrinks too, unlike
## raw VRAM mode=2. Alpha-cut edge check (the 05:45 blocker): decompressed
## vs source PNG on flame-pillar/lightning-strike/meteor, lit-pixel MAE
## 3.0-6.6/255 (flame-pillar better than its old lossy import, 7.6),
## alpha>=0.5 mask differs on <0.07% of pixels; combat spawns are
## additive, so residual edge error adds light, never a dark fringe.
const SAMPLE := [
	"fire/meteor/meteor", "fire/flame-pillar/flame-pillar",
	"lightning/lightning-strike/lightning-strike",
	"ice/frost-nova/frost-nova", "impacts/ground-slam/ground-slam",
	"holy/holy-pillar/holy-pillar",
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _init() -> void:
	var sheets := 0
	var stack: Array[String] = ["res://art/vfx"]
	while not stack.is_empty():
		var dir_path: String = stack.pop_back()
		var dir := DirAccess.open(dir_path)
		if dir == null:
			continue
		for sub in dir.get_directories():
			if sub != "weather":
				stack.append(dir_path + "/" + sub)
		for file in dir.get_files():
			if not file.ends_with(".png") or file == "contact.png":
				continue
			sheets += 1
			var import_text := FileAccess.get_file_as_string(
				dir_path + "/" + file + ".import")
			check(import_text.contains("compress/mode=4"),
				dir_path + "/" + file + " imports Basis Universal")
	check(sheets >= 91, "combat sheet census >= 91, got %d" % sheets)
	for id in SAMPLE:
		var path: String = "res://art/vfx/" + id + ".png"
		var tex: Texture2D = load(path)
		check(tex != null, id + " texture loads")
		if tex == null:
			continue
		var img := tex.get_image()
		var bytes_per_px := float(img.get_data().size()) \
			/ (tex.get_size().x * tex.get_size().y)
		check(bytes_per_px <= 1.01,
			"%s resident %.2f B/px <= 1.01" % [id, bytes_per_px])
		check(tex.get_size().x >= 2000.0,
			id + " keeps full sheet resolution")
	print("combat_vfx_texture_budget_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
