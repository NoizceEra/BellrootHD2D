extends SceneTree
## Eastern Waystation kit placement: all 12 props placed exactly once
## in Windgrass Reach (local x +-50, z +-30) via story_kit_props
## PLAINS_PLANS["windgrass"], footprints (manifest size, scale) inside
## the region and clear of the road band, the existing shrine interact
## ring (21,11), automaton (28,5), platform (28,13), supply cache
## (35,11), road-friend perch (22,18), bridge segment (42,-9),
## lantern pair (42,7.5), horizon label (45,0), roadwork site (25,-3)
## and service lantern (37,4). Colliders on landmarks only; the
## Chorling arch collides on its feet only (block -1).
## Run: godot --headless --path . --script res://tools/eastern_waystation_placement_smoke.gd
const Props := preload("res://scripts/underroot/story_kit_props.gd")

## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(21, 11), 3.4], # existing shrine + interact ring r2.2
	[Vector2(28, 5), 3.0], # waystation automaton
	[Vector2(28, 13), 4.6], # waystation platform centre
	[Vector2(35, 11), 3.2], # supply cache
	[Vector2(22, 18), 3.2], # Chorling road-friend perch
	[Vector2(42, -9), 3.4], # ancient bridge segment
	[Vector2(42, 7.5), 3.2], # bridge lantern pair
	[Vector2(45, 0), 3.0], # eastern horizon label / exit line
	[Vector2(25, -3), 2.6], # roadwork bench site
	[Vector2(37, 4), 2.6], # eastern service lantern
	[Vector2(37, 3.8), 2.6], # road lantern
	[Vector2(24, -5.5), 3.0], # road-home signpost
]
const LANDMARKS := ["waystation_shelter", "sedge_lantern_shrine_post",
	"blank_note_board", "route_cairn", "supply_crate_stack"]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("EASTERN_WAYSTATION_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/eastern_waystation/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	var placed := {}
	var spots := []
	for row in Props.PLAINS_PLANS["windgrass"]:
		if row[0] != "eastern_waystation":
			continue
		_check_row(row, sizes, placed)
		spots.append([row[1], Vector2(row[2], row[3])])
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	# No two kit props crowd each other (footprints ~3-4 m wide).
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			check(spots[i][1].distance_to(spots[j][1]) >= 4.0,
				"%s clear of %s" % [spots[i][0], spots[j][0]])
	_finish()

func _finish() -> void:
	print("eastern waystation placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, placed: Dictionary) -> void:
	var kind: String = row[1]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/eastern_waystation/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[2], row[3])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[5] / 2.0
	# Inside Windgrass bounds (x +-50, z +-30).
	check(at.x - half.x >= -50.0 and at.x + half.x <= 50.0,
		kind + " inside x bounds")
	check(at.y - half.y >= -30.0 and at.y + half.y <= 30.0,
		kind + " inside z bounds")
	# Road band near the waystation runs z ~-1..2, 4.5 m wide:
	# no footprint may enter z -3.5..4.5 at x 14..49.
	check(not (at.x > 14.0 and at.y - half.y < 4.5 and at.y + half.y > -3.5),
		kind + " clear of road band")
	# Scale in the kit guidance band; yaw near 0 keeps wind +X.
	check(row[5] >= 1.1 and row[5] <= 1.3, kind + " scale 1.1-1.3")
	check(absf(row[4]) <= 0.2, kind + " yaw keeps streamers +X")
	for keep in KEEP_CLEAR:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	if kind == "chorling_carry_home_arch":
		check(row[6] < 0.0, "arch collides on feet only")
	elif kind in LANDMARKS:
		check(row[6] > 0.0, kind + " landmark collider")
	else:
		check(row[6] == 0.0, kind + " no collider")
