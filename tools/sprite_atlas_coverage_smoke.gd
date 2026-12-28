extends SceneTree
## Regression for compressed Image frame coverage; also census actual imported
## sheets using the exact same function as the full native selftest.
const Tests := preload("res://scripts/tests.gd")
const Data := preload("res://scripts/data.gd")
const TILE := 16
var checks := 0
var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, what: String) -> void:
	checks += 1
	fails += 0 if ok else 1
	print("PASS " if ok else "FAIL ", what)

func fixture(blank := Vector2i(-1, -1), opaque := Vector2i(-1, -1)) -> Image:
	var image := Image.create_empty(15 * TILE, 8 * TILE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	for dir in 8:
		for col in 15:
			var at := Vector2i(col, dir)
			if at == blank:
				continue
			var origin := at * TILE
			if at == opaque:
				image.fill_rect(Rect2i(origin, Vector2i(TILE, TILE)), Color.WHITE)
			else:
				image.fill_rect(Rect2i(origin + Vector2i(4, 4), Vector2i(8, 8)), Color("80c2fe"))
	return image

func _run() -> void:
	var positive := fixture()
	var blank := Vector2i(14, 7)
	var negative := fixture(blank)
	var opaque := fixture(Vector2i(-1, -1), blank)
	var valid := Tests.atlas_frame_coverage(positive, TILE)
	check(valid.ok and valid.checked == 120, "uncompressed complete grid is accepted")
	var rejected := Tests.atlas_frame_coverage(negative, TILE)
	check(not rejected.ok and rejected.checked == 120 and rejected.blank == [blank], "last blank tile is caught, no early-pass escape")
	var reject_opaque := Tests.atlas_frame_coverage(opaque, TILE)
	check(not reject_opaque.ok and reject_opaque.checked == 120 and reject_opaque.opaque == [blank], "opaque square impostor is rejected")
	check(not Tests.atlas_frame_coverage(null).ok, "missing image fails closed")
	check(not Tests.atlas_frame_coverage(Image.new()).ok, "empty image fails closed")
	var malformed := Image.create_empty(positive.get_width() - 1, positive.get_height(), false, Image.FORMAT_RGBA8)
	check(not Tests.atlas_frame_coverage(malformed).ok, "malformed atlas width is rejected")
	var truncated := Image.create_empty(positive.get_width(), positive.get_height() - 1, false, Image.FORMAT_RGBA8)
	check(not Tests.atlas_frame_coverage(truncated).ok, "non-divisible atlas height is rejected")
	check(not Tests.atlas_frame_coverage(positive, 80).ok, "wrong fixed hero tile size fails closed")
	for case_ in [{"img": positive, "ok": true}, {"img": negative, "ok": false}, {"img": opaque, "ok": false}]:
		var source: Image = case_.img
		var compressed := source.duplicate() as Image
		var code := compressed.compress(Image.COMPRESS_S3TC)
		check(code == OK and compressed.is_compressed(), "fixture really compressed before test")
		if code != OK or not compressed.is_compressed():
			continue
		var before := compressed.get_data()
		var result := Tests.atlas_frame_coverage(compressed, TILE)
		check(result.ok == case_.ok and result.compressed and result.checked == 120, "compressed fixture coverage is correct: %s" % result)
		check(compressed.is_compressed() and compressed.get_data() == before, "source compressed bytes remain untouched")
		if source == negative:
			check(result.blank == [blank], "compressed blank tile is identified at exact cell")
		elif source == opaque:
			check(result.opaque == [blank], "compressed opaque tile is identified at exact cell")

	var imported_sheets := 0
	var imported_frames := 0
	var compressed_sheets := 0
	var specs: Array[Dictionary] = []
	for id in ["bellstaff", "bow", "blades", "hammer", "windhook", "sage"]:
		specs.append({"path": "res://art/heroes/%s.png" % id, "tile": 80})
	for id in Data.ENEMIES:
		specs.append({"path": "res://art/enemies/%s.png" % id, "tile": 0})
	for spec in specs:
		var sheet: Texture2D = load(spec.path) as Texture2D if ResourceLoader.exists(spec.path, "Texture2D") else null
		var coverage := Tests.atlas_texture_coverage(sheet, spec.tile)
		check(coverage.ok and coverage.checked == 120, "%s actual atlas %s" % [spec.path, coverage])
		imported_sheets += 1 if coverage.ok else 0
		imported_frames += int(coverage.checked)
		compressed_sheets += 1 if coverage.compressed else 0
	print("ATLAS_CENSUS sheets=", imported_sheets, "/", specs.size(), " frames=", imported_frames,
		" compressed_sheets=", compressed_sheets)
	check(imported_sheets == specs.size() and imported_frames == specs.size() * 120, "all actual frames were inspected")
	print("SPRITE_ATLAS_COVERAGE ", checks - fails, "/", checks, " failures=", fails)
	quit(0 if fails == 0 else 1)
