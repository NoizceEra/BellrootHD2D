extends SceneTree
## Wren Epilogue kit placement: all 12 props placed exactly once as
## an epilogue garden nook in a west/south crescent around the
## Chimecross story circle (picture_book ring, centre -1.2, 21.2),
## footprints (manifest size, scale) clear of the picture_book ring
## props, pond, sluice gate, river, south road and each other.
## Colliders on landmarks only (docs/WREN_EPILOGUE_KIT.md); the
## Chorling carry-home perch is feet-only so the arch stays open
## (never caged) and the second lantern post is placed glowing.
## Run: godot --headless --path . --script res://tools/wren_epilogue_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

const COLLIDER_KINDS := ["garden_wall_mended_gate",
	"second_lantern_post", "mended_crossing_rail",
	"crossing_bell_post", "dawn_horizon_marker"]
const FEET_KINDS := ["chorling_carry_home_perch"]
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(-1.2, 21.2), 3.4], # story circle rug
	[Vector2(-1.2, 16.2), 3.4], # open picture book stand
	[Vector2(1.83, 16.99), 3.4], # page turning lectern
	[Vector2(3.89, 19.12), 3.4], # picture frame easel
	[Vector2(4.34, 21.91), 3.4], # chorling story perch
	[Vector2(3.03, 24.47), 3.4], # dewberry snack bowl table
	[Vector2(0.38, 26.0), 3.4], # cushion ring seat
	[Vector2(-2.78, 26.0), 3.4], # closed picture book stack
	[Vector2(-5.43, 24.47), 3.4], # bookmark ribbon stand
	[Vector2(-6.74, 21.91), 3.4], # inkwell quill desk
	[Vector2(-6.29, 19.12), 3.4], # garden wall story gate miniature
	[Vector2(-4.23, 16.99), 3.4], # lantern reading post
	[Vector2(-11, 18), 4.5], # pond
	[Vector2(-16.5, 18.5), 3.4], # sluice gate
	[Vector2(-17, 11), 3.4], # rain bell shrine
	[Vector2(-14, 14), 3.4], # drizzlet rain basin
	[Vector2(-9.5, 16.5), 3.4], # floating water lantern
	[Vector2(-6.5, 14), 3.4], # frog waymarker emblem
	[Vector2(-8, 31), 2.4], # rain chain post (small post)
	[Vector2(-2, 29), 3.6], # roots pond
	[Vector2(12, 29), 3.4], # morel shelter
	[Vector2(16, 30), 3.4], # root lantern post
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WREN_EPILOGUE_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/wren_epilogue/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	# The second lantern is the epilogue light: placed via _glowing.
	var src := FileAccess.get_file_as_string("res://scripts/scenery.gd")
	check(src.contains("_glowing(\"wren_epilogue/second_lantern_post\""),
		"second_lantern_post placed glowing")
	var placed := {}
	var spots: Array[Vector2] = []
	for row in Scenery.WREN_EPILOGUE_PLAN:
		_check_row(row, sizes, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("wren epilogue placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary,
		placed: Dictionary, spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/wren_epilogue/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# West/south crescent around the story circle, west of the river.
	check(at.x - half.x >= -23.0, kind + " inside region west edge")
	check(at.x + half.x <= 7.4, kind + " west of the river channel")
	check(at.y - half.y >= 14.0, kind + " south of the village square")
	check(at.y + half.y <= 35.5, kind + " north of the south road")
	# Roads stay walkable and visible.
	check(Biome.road_distance(at) > half.length() + 0.4,
		"%s clear of roads (%.2f)" % [kind, Biome.road_distance(at)])
	for keep in KEEP_CLEAR:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	for other in spots:
		check(at.distance_to(other) >= 3.4,
			"%s spaced from %s" % [kind, str(other)])
	spots.append(at)
	check(row[3] >= 1.1 and row[3] <= 1.3, kind + " scale in guidance")
	check(absf(row[4]) <= 0.35, kind + " yaw near camera-facing")
	if kind in COLLIDER_KINDS:
		check(row[5] > 0.0, kind + " landmark collider")
	elif kind in FEET_KINDS:
		# Open arch, feet only: a perch offered, never a cage.
		check(row[5] < 0.0, kind + " open perch, feet colliders only")
	else:
		check(row[5] == 0.0, kind + " walk-through dressing")
