extends SceneTree
## Willowmere batch 6 kit placement: all 12 props placed exactly
## once as tide-letter / kettle-landing dressing in the gaps the
## story set and batches 2-5 left, footprints (manifest size,
## scale) clear of roads
## (z~-33..-36, cross x~134-140), waystone, Sunken Hollow door,
## every Reedmarsh creature spawn, the story set, batch 2 and
## each other; no prop sits in pond water. Tall pieces never hide
## the road from the authored camera (2.5D). Colliders on
## landmarks only (docs/WILLOWMERE_BATCH6.md); boardwalk and the
## Chorling perch arch get feet colliders only (walk-through
## open, never caged).
## Run: godot --headless --path . --script res://tools/willowmere_batch6_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

const COLLIDER_KINDS := ["tide_gauge_float_post",
	"tide_letter_drying_rack", "reed_harvest_rick",
	"ferry_kettle_tripod", "three_voice_choir_stones",
	"ferry_rope_coil_bollard"]
const FEET_KINDS := ["stilt_boardwalk_segment",
	"chorling_reed_perch_arch"]
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(135, -37.8), 3.2], # Reedmarsh waystone
	[Vector2(150, -41), 3.2], # Sunken Hollow dungeon door
	# Reedmarsh creature spawns (zones.gd SPOTS + at 110,-50)
	[Vector2(118, -42), 3.2], [Vector2(128, -28), 3.2],
	[Vector2(124, -6), 3.2], [Vector2(152, -44), 3.2],
	[Vector2(156, -26), 3.2], [Vector2(156, -6), 3.2],
	[Vector2(120, -20), 3.2], [Vector2(162, -32), 3.2],
	[Vector2(150, -28), 3.2], [Vector2(134, -38), 3.2],
	[Vector2(140, -16), 3.2], [Vector2(162, -16), 3.2],
	[Vector2(142, -34), 3.2], [Vector2(132, -8), 3.2],
	[Vector2(146, -38), 3.2],
	# willowmere_story set + icons/chorling/vfx context
	[Vector2(118, -44), 3.0], [Vector2(121, -41), 3.0],
	[Vector2(128, -46), 3.0], [Vector2(133, -42), 3.0],
	[Vector2(135.5, -44), 3.0], [Vector2(131, -39.5), 3.0],
	[Vector2(146, -43), 3.0], [Vector2(154, -45), 3.0],
	[Vector2(160, -41), 3.0], [Vector2(150, -29), 3.0],
	[Vector2(157, -27), 3.0], [Vector2(163, -40), 3.0],
	[Vector2(149, -44.5), 3.0], [Vector2(131, -11), 3.0],
	# willowmere_batch2 plan (replace/merge, no stacking)
	[Vector2(120.5, -12.5), 3.0], [Vector2(127.5, -9), 3.0],
	[Vector2(130, -16.5), 3.0], [Vector2(145, -16), 3.0],
	[Vector2(158, -12.5), 3.0], [Vector2(152, -20), 3.0],
	[Vector2(115, -18.5), 3.0], [Vector2(115, -25), 3.0],
	[Vector2(121, -26.5), 3.0], [Vector2(141.5, -24), 3.0],
	[Vector2(113.5, -45), 3.0], [Vector2(166, -43), 3.0],
	# willowmere_batch3 plan (replace/merge, no stacking)
	[Vector2(144, -7.5), 3.0], [Vector2(117, -5.5), 3.0],
	[Vector2(112.5, -30.8), 3.0], [Vector2(167, -29.5), 3.0],
	[Vector2(133, -29), 3.0], [Vector2(161, -5), 3.0],
	[Vector2(149, -10.5), 3.0], [Vector2(124.5, -20.5), 3.0],
	[Vector2(112, -10.5), 3.0], [Vector2(138.5, -20), 3.0],
	[Vector2(167, -20), 3.0], [Vector2(112.5, -39.5), 3.0],
	# willowmere_batch4 plan (replace/merge, no stacking)
	[Vector2(130, -4), 3.0], [Vector2(148, -24), 3.0],
	[Vector2(138, -47), 3.0], [Vector2(113, -22), 3.0],
	[Vector2(112, -16.5), 3.0], [Vector2(163, -46.5), 3.0],
	[Vector2(166, -11), 3.0], [Vector2(155, -14), 3.0],
	[Vector2(117, -48), 3.0], [Vector2(160, -37.5), 3.0],
	[Vector2(121, -2), 3.0], [Vector2(124, -29), 3.0],
	# willowmere_batch5 plan (replace/merge, no stacking)
	[Vector2(143.5, -3), 3.0], [Vector2(149, -3), 3.0],
	[Vector2(163, -25), 3.0], [Vector2(130, -23), 3.0],
	[Vector2(127, -17), 3.0], [Vector2(157, -19), 3.0],
	[Vector2(167, -3), 3.0], [Vector2(113, -3), 3.0],
	[Vector2(143, -29), 3.0], [Vector2(145, -47.5), 3.0],
	[Vector2(123, -47.5), 3.0], [Vector2(155, -39), 3.0],
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WILLOWMERE_BATCH6_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/willowmere_batch6/MANIFEST.json",
		FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	var heights := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
		heights[p.id] = p.size_m[1]
	check(sizes.size() == 12, "manifest has 12 props")
	var placed := {}
	var spots: Array[Vector2] = []
	for row in Scenery.WILLOWMERE_BATCH6_PLAN:
		_check_row(row, sizes, heights, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("willowmere batch6 placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, heights: Dictionary,
		placed: Dictionary, spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/willowmere_batch6/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the Reedmarsh rect (x 110..170, z -50..0).
	check(at.x - half.x >= 110.0, kind + " inside region west edge")
	check(at.x + half.x <= 170.0, kind + " inside region east edge")
	check(at.y - half.y >= -50.0, kind + " inside region north edge")
	check(at.y + half.y <= 0.0, kind + " inside region south edge")
	# Biome roads (long road + cross road + door path) stay
	# walkable and visible.
	check(Biome.road_distance(at) > half.length() + 1.0,
		"%s clear of roads (%.2f)" % [kind, Biome.road_distance(at)])
	# Tall pieces south of the long road must not hide it from
	# the authored camera (scenery hides_road rule, 2.5D).
	var height: float = heights.get(kind, 0.0) * row[3]
	var road := Biome.road_z(at.x, -1.0)
	check(not (height >= 1.6 and at.y > road
			and at.y < road + height * 1.7),
		kind + " does not hide the road")
	# Shore props may lap the bank but never sit in open water.
	var pond_edge := 99.0
	for w in Biome.PONDS:
		pond_edge = minf(pond_edge,
			at.distance_to(Vector2(w.x, w.y)) - w.z)
	check(pond_edge > -1.0,
		"%s on the bank, not in water (%.2f)" % [kind, pond_edge])
	for keep in KEEP_CLEAR:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	for other in spots:
		check(at.distance_to(other) >= 4.0,
			"%s spaced from %s" % [kind, str(other)])
	spots.append(at)
	check(row[3] >= 1.1 and row[3] <= 1.3, kind + " scale in guidance")
	check(absf(row[4]) <= 0.35, kind + " yaw near camera-facing")
	if kind in COLLIDER_KINDS:
		check(row[5] > 0.0, kind + " landmark collider")
	elif kind in FEET_KINDS:
		check(row[5] < 0.0, kind + " feet colliders only")
	else:
		check(row[5] == 0.0, kind + " walk-through dressing")
