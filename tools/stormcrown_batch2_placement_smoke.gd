extends SceneTree
## Storm Crown batch 2 kit placement: all 12 props placed exactly
## once inside the Storm area (Rect2(77,-49.5,32,99)), footprints
## (manifest size, scale) clear of the north/south roads, the cross
## road (x~80-82.5), existing observatories, storm_rod glow spots,
## float rocks, stormcrown_story landmarks and the thundersnoot
## post (>=4 units centre to centre), and each other. Tall pieces
## never hide a road from the camera (north of the north road or
## far enough south of it; dawn marker north of the south road).
## Colliders on landmarks only per docs/STORMCROWN_BATCH2.md.
## Run: godot --headless --path . --script res://tools/stormcrown_batch2_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

const AREA := Rect2(77, -49.5, 32, 99)
const COLLIDER_KINDS := ["storm_lantern_tripod", "wind_sock_mast",
	"cloud_watching_perch", "storm_shutter_lean_to",
	"dawn_after_storm_marker"]
## Existing authored Storm Crown points that must stay >=4 clear:
## observatories, storm_rod glow spots, float rocks,
## stormcrown_story landmarks, thundersnoot storm post.
const KEEP_CLEAR := [
	Vector2(102, -39), Vector2(104, 17),
	Vector2(77.8, -24), Vector2(82.4, -12), Vector2(77.8, 12),
	Vector2(82.4, 24), Vector2(90, -4), Vector2(103, -6),
	Vector2(92, 44),
	Vector2(87, -26), Vector2(106, -20), Vector2(94, 18),
	Vector2(107, 40), Vector2(86, 40), Vector2(98, -44),
	Vector2(91, -38),
	Vector2(96, -45), Vector2(85, -44), Vector2(107, -45),
	Vector2(89, 28), Vector2(98, -26), Vector2(104, -24),
	Vector2(88, -18), Vector2(86, -8), Vector2(93, 12),
	Vector2(92, -32),
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("STORMCROWN_BATCH2_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/stormcrown_batch2/MANIFEST.json",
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
	for row in Scenery.STORMCROWN_BATCH2_PLAN:
		_check_row(row, sizes, heights, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("stormcrown batch2 placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, heights: Dictionary,
		placed: Dictionary, spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/stormcrown_batch2/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the Storm area, footprint included.
	check(AREA.has_point(at - half) and AREA.has_point(at + half),
		kind + " footprint inside Storm area")
	# Roads stay walkable: centre well off every road line, and a
	# tall piece never sits just south of a road hiding it.
	var road_d := Biome.road_distance(at)
	check(road_d > half.length() + 1.0,
		"%s clear of roads (%.2f)" % [kind, road_d])
	var height: float = heights.get(kind, 0.0) * row[3]
	if height >= 1.6:
		for side in [-1.0, 1.0]:
			var rz := Biome.road_z(at.x, side)
			check(not (at.y > rz and at.y < rz + height * 1.7),
				kind + " does not hide road z=%.1f" % rz)
	for keep in KEEP_CLEAR:
		check(at.distance_to(keep) >= 4.0,
			"%s >=4 from existing %s" % [kind, str(keep)])
	for other in spots:
		check(at.distance_to(other) >= 4.0,
			"%s spaced from %s" % [kind, str(other)])
	spots.append(at)
	check(row[3] >= 1.1 and row[3] <= 1.3, kind + " scale in guidance")
	check(absf(row[4]) <= 0.35, kind + " yaw near camera-facing")
	if kind in COLLIDER_KINDS:
		check(row[5] > 0.0, kind + " landmark collider")
	else:
		check(row[5] == 0.0, kind + " walk-through dressing")
