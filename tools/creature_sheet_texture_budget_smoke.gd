extends SceneTree
## Texture-memory ratchet (opt 2026-12-19 12:45): shipped creature
## sprite sheets imported lossless, resident at 4 B/px RGBA8:
## art/underroot/creatures (10 sheets, 9 at 1440x768 + rootglass
## warden 2880x1536), art/hinterland_chorlings (9 at 1440x768) and
## the four art/underroot/deep foe sheets (1440x768) — ~110 MiB
## set-wide. These load as direct Texture2D atlases (enemy.gd
## regional/deep frames, hinterland_chorling_habitats), never through
## the look.gd decompress-and-cache path, and carry no depth sheets,
## so Basis Universal import (compress/mode=4, transcoded DXT5/ETC2
## at 1 B/px, ~27 MiB set) is safe — same treatment art/enemies
## already has. Small deep sheets (icons/items/rat/unaa) stay
## lossless: tiny, and unaa is a UI strip. field/renaissance/
## heritage wardrobe were audited this wave and deliberately NOT
## converted: web export excludes them and the optional packs ship
## raw PNGs that look.gd loads via load_png_from_buffer, so import
## mode would not change web resident memory at all.
const Enemy := preload("res://scripts/enemy.gd")
const SAMPLE := [
	"res://art/underroot/creatures/lantern_moth.png",
	"res://art/underroot/creatures/rootglass_warden.png",
	"res://art/hinterland_chorlings/wickbun.png",
	"res://art/underroot/deep/skeleton.png",
]
const DEEP_BASIS := ["automaton", "custodian", "husk", "skeleton"]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func census(dir_path: String, min_count: int) -> void:
	var count := 0
	var dir := DirAccess.open(dir_path)
	check(dir != null, dir_path + " opens")
	if dir == null:
		return
	for file in dir.get_files():
		if not file.ends_with(".png.import"):
			continue
		count += 1
		var import_text := FileAccess.get_file_as_string(dir_path + "/" + file)
		check(import_text.contains("compress/mode=4"),
			file + " creature sheet imports Basis Universal")
	check(count >= min_count,
		"%s census >= %d, got %d" % [dir_path, min_count, count])

func _init() -> void:
	census("res://art/underroot/creatures", 10)
	census("res://art/hinterland_chorlings", 9)
	for name in DEEP_BASIS:
		var import_text := FileAccess.get_file_as_string(
			"res://art/underroot/deep/" + name + ".png.import")
		check(import_text.contains("compress/mode=4"),
			name + " deep foe sheet imports Basis Universal")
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
		var cell := 192 if path.contains("rootglass") else 96
		check(tex.get_size() == Vector2(cell * 15, cell * 8),
			path + " keeps full sheet resolution")
	# Real runtime path: enemy.gd builds AtlasTexture frames straight
	# off the imported sheet (regional_frame itself is web/QA-gated by
	# campaign_policy.art_enabled, so headless it returns null by
	# design; assert the gate, then the atlas construction it uses).
	check(Enemy.regional_frame("lantern_moth", 0, 0, false) == null
		or OS.has_feature("web"),
		"regional_frame respects campaign art gate headless")
	var moth: Texture2D = load("res://art/underroot/creatures/lantern_moth.png")
	var frame := AtlasTexture.new()
	frame.atlas = moth
	frame.region = Rect2(0, 0, 96, 96)
	check(frame.atlas != null and frame.region.size == Vector2(96, 96),
		"atlas frame constructs off Basis sheet")
	var chorling: Texture2D = load("res://art/hinterland_chorlings/wickbun.png")
	check(chorling != null and chorling.get_height() % 8 == 0,
		"chorling sheet height divides into 8 rows")
	print("creature_sheet_texture_budget_smoke: %d checks, %d failures"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
