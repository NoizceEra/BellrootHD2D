extends SceneTree
## Texture-memory ratchet (opt 2026-12-19 05:45): the four ambient
## weather sheets main.gd spawns camera-mounted (clear/drought/fog/
## wind) are 4160-4800x4320. Lossless import kept each resident at
## 68.6-79.1 MiB RGBA8 for a 320x180-frame additive overlay at
## alpha 0.32. VRAM compression (compress/mode=2, DXT5/ETC2) holds
## the same resolution at 1 byte/px (17.1-19.8 MiB); orchard --shot
## texMB 408.8 -> 340.2 with draws/prims identical. Web never ships
## these files (export exclude + optional half-size packs), so the
## larger .ctex only trades desktop PCK bytes for VRAM. Combat VFX
## sheets stay lossless for now: alpha-cut discard edges are not
## yet verified under DXT5 alpha interpolation.
const SHEETS := [
	"god-rays/god-rays", "fireflies/fireflies",
	"falling-leaves/falling-leaves", "fog/fog",
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _init() -> void:
	for id in SHEETS:
		var path: String = "res://art/vfx/weather/" + id + ".png"
		var import_text: String = FileAccess.get_file_as_string(path + ".import")
		check(import_text.contains("compress/mode=2"),
			id + " imports VRAM-compressed")
		check(import_text.contains("\"vram_texture\": true"),
			id + " import records vram_texture")
		var tex: Texture2D = load(path)
		check(tex != null, id + " texture loads")
		if tex == null:
			continue
		var img := tex.get_image()
		var bytes_per_px := float(img.get_data().size()) \
			/ (tex.get_size().x * tex.get_size().y)
		check(bytes_per_px <= 1.01,
			"%s resident %.2f B/px <= 1.01" % [id, bytes_per_px])
		check(tex.get_size().x >= 4000.0,
			id + " keeps full sheet resolution")
	print("weather_texture_budget_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
