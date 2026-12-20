extends SceneTree
## Great Plains batch 2 kit placement: all 12 props placed exactly
## once via story_kit_props PLAINS_PLANS — 6 in Great Plains (local
## x +-44, z +-28), 6 in Windgrass Reach (x +-50, z +-30) —
## footprints (manifest size, scale) inside each region, clear of
## both road polylines, authored NPC/prompt/camp points and every
## existing plains kit prop. Colliders on landmarks only
## (docs/GREAT_PLAINS_BATCH2.md); whisper-chain props walk-through.
## Run: godot --headless --path . --script res://tools/great_plains_batch2_placement_smoke.gd
const Props := preload("res://scripts/underroot/story_kit_props.gd")

const LANDMARKS := ["plains_chapter_lantern",
	"moss_bell_roadside_shrine", "chalk_hand_road_marker",
	"waystation_bread_oven", "ring_of_ears_milestone"]
## Road centrelines (great_plains_region.gd / windgrass_region.gd).
const ROADS := {
	"great_plains": [Vector2(-43, 0), Vector2(-32, 1.5),
		Vector2(-22, 5), Vector2(-10, 3), Vector2(1, -3.5),
		Vector2(13, 1.5), Vector2(24, -3), Vector2(33, -1),
		Vector2(43, 0)],
	"windgrass": [Vector2(-49, 0), Vector2(-30, 2),
		Vector2(-15, -2), Vector2(0, 1), Vector2(17, -1),
		Vector2(33, 2), Vector2(49, 0)],
}
const BOUNDS := {"great_plains": Vector2(44, 28),
	"windgrass": Vector2(50, 30)}
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := {
	"great_plains": [
		[Vector2(-39, 0), 3.0], # arrival / vault return
		[Vector2(39, 0), 3.2], # east gate to Windgrass
		[Vector2(-14, 6), 2.6], # Rowan fox scout
		[Vector2(0, -8), 2.6], # owl liaison
		[Vector2(0, -15), 3.4], # owl lookout
		[Vector2(14, 6), 2.6], # automaton
		[Vector2(14, 13), 4.0], # outer watch post structure
		[Vector2(28, -6), 2.6], # Sable fox keeper
		[Vector2(28, 1), 2.6], # milestone + lantern
		[Vector2(-18, 14), 4.6], # fox camp tents/fire/table
		[Vector2(-19, -10), 4.6], # hearth room
		[Vector2(12, -10), 4.6], # route archive
		[Vector2(-28, -17), 3.4], # market stalls
		[Vector2(20, -17), 3.4], # market stalls
		[Vector2(38, -16), 3.4], # bridge defence prompt
		[Vector2(-4, 15), 3.0], # Rowan companion prompt
		[Vector2(-10, 10), 3.0], # court proof prompt
	],
	"windgrass": [
		[Vector2(-45, 0), 3.0], # return to Outer Watch
		[Vector2(45, 0), 3.0], # eastern horizon label / exit
		[Vector2(-22, 14), 4.6], # fox courier station
		[Vector2(-22, 7), 2.6], # Aster road courier
		[Vector2(4, -16.5), 3.6], # owl signal tower
		[Vector2(4, -8), 2.6], # watch liaison
		[Vector2(28, 5), 3.0], # waystation automaton
		[Vector2(28, 13), 4.6], # eastern waystation platform
		[Vector2(21, 11), 3.4], # shrine + interact ring
		[Vector2(25, -3), 2.6], # roadwork bench site
		[Vector2(24, -5.5), 3.0], # road-home signpost
	],
}

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("GREAT_PLAINS_BATCH2_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/great_plains_batch2/MANIFEST.json",
		FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	var placed := {}
	for region in ["great_plains", "windgrass"]:
		var existing: Array[Vector2] = []
		var mine: Array = []
		for row in Props.PLAINS_PLANS[region]:
			if row[0] == "great_plains_batch2":
				mine.append(row)
			else:
				existing.append(Vector2(row[2], row[3]))
		check(mine.size() == 6,
			"%s places 6 batch2 props (%d)" % [region, mine.size()])
		var spots: Array[Vector2] = []
		for row in mine:
			_check_row(region, row, sizes, placed, spots, existing)
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("great plains batch2 placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _road_distance(region: String, at: Vector2) -> float:
	var road: Array = ROADS[region]
	var best := 1e9
	for i in road.size() - 1:
		var a: Vector2 = road[i]
		var b: Vector2 = road[i + 1]
		var ab := b - a
		var t := clampf((at - a).dot(ab) / ab.length_squared(),
			0.0, 1.0)
		best = minf(best, at.distance_to(a + ab * t))
	return best

func _check_row(region: String, row: Array, sizes: Dictionary,
		placed: Dictionary, spots: Array[Vector2],
		existing: Array[Vector2]) -> void:
	var kind: String = row[1]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/great_plains_batch2/%s.glb"
		% kind) as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[2], row[3])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[5] / 2.0
	var bounds: Vector2 = BOUNDS[region]
	check(absf(at.x) + half.x <= bounds.x,
		kind + " inside region x")
	check(absf(at.y) + half.y <= bounds.y,
		kind + " inside region z")
	# Roads stay walkable and visible (4.2-4.5 m wide).
	check(_road_distance(region, at) > half.length() + 2.2,
		"%s clear of road (%.2f)"
		% [kind, _road_distance(region, at)])
	for keep in KEEP_CLEAR[region]:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	for other in existing:
		check(at.distance_to(other) >= 3.4,
			"%s spaced from existing %s" % [kind, str(other)])
	for other in spots:
		check(at.distance_to(other) >= 4.0,
			"%s spaced from %s" % [kind, str(other)])
	spots.append(at)
	check(row[5] >= 1.1 and row[5] <= 1.3,
		kind + " scale in guidance")
	check(absf(row[4]) <= 0.35, kind + " yaw near camera-facing")
	if kind in LANDMARKS:
		check(row[6] > 0.0, kind + " landmark collider")
	else:
		check(row[6] == 0.0, kind + " walk-through dressing")
