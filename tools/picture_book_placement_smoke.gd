extends SceneTree
## Picture Book kit placement: all 12 props placed exactly once as a
## story circle south of the Chimecross south wall (rug centre
## -1.2, 21.2), footprints (manifest size, scale) clear of the
## middle road / west cobble path lane (z~1.2), the market rows,
## spawn/square centre, south gate lane, pond, river / fallen-log
## gate and each other. Colliders on landmarks only.
## Run: godot --headless --path . --script res://tools/picture_book_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")

const CENTRE := Vector2(-1.2, 21.2)
const COLLIDER_KINDS := ["open_picture_book_stand", "page_turning_lectern",
	"lantern_reading_post", "chorling_story_perch",
	"garden_wall_story_gate_miniature"]
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(0.6, 1.8), 3.0], # player spawn / square centre
	[Vector2(-8.1, 14.0), 2.6], # south gate
	[Vector2(-6.5, 14.0), 1.8], # frog waymarker emblem
	[Vector2(-11, 18), 4.2], # mill pond (r 2.8)
	[Vector2(-9.5, 16.5), 2.0], # floating water lantern
	[Vector2(-16.5, 18.5), 2.0], # sluice gate
	[Vector2(-14, 14), 2.0], # drizzlet rain basin
	[Vector2(7.5, 20), 3.0], # river fallen-log gate
	[Vector2(12, 16), 2.0], # dewberry feeding bowl
	[Vector2(-2, 29), 2.6], # south pond (r 1.8)
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PICTURE_BOOK_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/picture_book/MANIFEST.json", FileAccess.READ)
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
	for row in Scenery.PICTURE_BOOK_PLAN:
		_check_row(row, sizes, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("picture book placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, placed: Dictionary,
		spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/picture_book/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# South of the village wall (z 14), west of the river (x ~7.5).
	check(at.y - half.y >= 14.6, kind + " south of village wall")
	check(at.x + half.x <= 6.2, kind + " west of river")
	# Middle road east + west cobble path lane (z~1.2) stays walkable.
	check(not (absf(at.y - 1.2) < half.y + 1.0),
		kind + " clear of road/path lane")
	# Rug at the centre, everything else on the ring around it.
	if kind == "story_circle_rug":
		check(at.distance_to(CENTRE) < 0.01, kind + " at circle centre")
	else:
		var ring := at.distance_to(CENTRE)
		check(ring >= 4.4 and ring <= 5.8,
			"%s on ring (%.2f)" % [kind, ring])
	for keep in KEEP_CLEAR:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	for market in Scenery.CHIMECROSS_MARKET_PLAN:
		check(at.distance_to(Vector2(market[1], market[2])) >= 3.2,
			"%s clear of market %s" % [kind, market[0]])
	for other in spots:
		check(at.distance_to(other) >= 2.7,
			"%s spaced from %s" % [kind, str(other)])
	spots.append(at)
	check(row[3] >= 1.1 and row[3] <= 1.15, kind + " scale in guidance")
	check(absf(row[4]) <= 0.35, kind + " yaw near camera-facing")
	if kind in COLLIDER_KINDS:
		check(row[5] > 0.0, kind + " landmark collider")
	else:
		check(row[5] == 0.0, kind + " walk-through dressing")
