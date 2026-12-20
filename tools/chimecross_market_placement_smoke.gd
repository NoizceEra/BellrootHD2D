extends SceneTree
## Chimecross Market & Harvest kit placement: all 12 props placed
## exactly once inside the village walls (x -20.7..7 river, z -16.4..14),
## footprints (manifest size, scale) clear of the cobbled square centre /
## player spawn (0.6,1.8), bell post, gates, houses, NPC routes, the
## middle road / west cobble path lane (z~1.2) and each other.
## Colliders on landmarks only; arch + lantern poles collide on feet
## only (block -1) so walk-throughs stay open.
## Run: godot --headless --path . --script res://tools/chimecross_market_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")

## Authored village points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(0.6, 1.8), 3.0], # player spawn / square centre
	[Vector2(-1.6, -0.8), 2.0], # bell post
	[Vector2(-20.7, 1.2), 3.0], # west gate
	[Vector2(-8.1, -16.4), 2.6], # north gate
	[Vector2(-8.1, 14.0), 2.6], # south gate
	[Vector2(2.4, -5.8), 3.0], [Vector2(-2.6, -6.4), 3.0], # houses
	[Vector2(-13.5, -2.5), 2.8], [Vector2(-15.0, 7.5), 3.0],
	[Vector2(-5.0, -13.0), 3.2], [Vector2(-8.0, -3.4), 2.6], # treehouse
	[Vector2(-3, 7), 2.2], [Vector2(2.5, 4), 1.8], # farmer/brewer routes
	[Vector2(-9, 4), 1.8], [Vector2(-11, 11), 1.8], # merchant/gatherer
	[Vector2(-9, 7.5), 1.6], # route map table
	[Vector2(-17, 11), 1.6], # rain bell shrine
	[Vector2(-18, 8), 1.8], # lantern arch gate
	[Vector2(0, -9.5), 2.2], # existing lantern string
	[Vector2(-7.5, -6.5), 1.6], # inn mailbox
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CHIMECROSS_MARKET_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/chimecross_market/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	var placed := {}
	var spots: Array[Vector2] = []
	for row in Scenery.CHIMECROSS_MARKET_PLAN:
		_check_row(row, sizes, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("chimecross market placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, placed: Dictionary,
		spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/chimecross_market/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the village walls, west of the river.
	check(at.x - half.x >= -20.7 and at.x + half.x <= 7.0,
		kind + " inside x walls")
	check(at.y - half.y >= -16.4 and at.y + half.y <= 14.0,
		kind + " inside z walls")
	# Middle road east + west cobble path lane (z~1.2) stays walkable;
	# the notice board sits north of the path, everything else is clear.
	check(not (absf(at.y - 1.2) < half.y + 1.0),
		kind + " clear of road/path lane")
	for keep in KEEP_CLEAR:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	for other in spots:
		check(at.distance_to(other) >= 3.2,
			"%s spaced from %s" % [kind, str(other)])
	spots.append(at)
	check(row[3] >= 1.1 and row[3] <= 1.25, kind + " scale in guidance")
	check(absf(row[4]) <= 0.35, kind + " yaw near camera-facing")
	if kind in ["bell_pepper_garland_arch", "lantern_string_market_poles"]:
		check(row[5] < 0.0, kind + " collides on feet only")
	else:
		check(row[5] > 0.0, kind + " landmark collider")
