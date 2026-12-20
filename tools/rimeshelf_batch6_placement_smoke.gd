extends SceneTree
## Rimeshelf batch 6 kit placement: all 12 props placed exactly
## once as lean cozy snow-day dressing around the story/batch-2..5 kits,
## footprints (manifest size, scale) clear of the north road
## (z~-36 bending south), the Frozen Peal shrine, glacier
## waystone/rimewarden, Hoarwen, the Listening Stone, the
## Rimeshelf waystone, Cindersong's spot, spawns, story-kit
## (docs/RIMESHELF_BATCH6_KIT.md): moss bell shelf, chalk hand
## wall, chapter lantern and ice steps solid; Chorling ice ring
## open and uncaged (no collider, spaced from every other prop).
## The shelf is densely dressed by story/batch-2/batch-3, so
## keep-clear/prior-kit spacing is 2.4 m for these compact
## (~2.3 m) props; batch-6 props space >=3.2 m from each other.
## Run: godot --headless --path . --script res://tools/rimeshelf_batch6_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

const COLLIDER_KINDS := ["frozen_sound_arc_sculpture",
	"icicle_organ_pipe_frame", "chalk_hand_ice_window",
	"thaw_drip_bell_basin"]
const PERCH_KIND := "chorling_thaw_bough_perch"
## Frozen discs painted in scenery _rimeshelf(): [centre, radius].
const ICE_DISCS := [
	[Vector2(-14, -30), 2.4],
	[Vector2(-5, -41), 1.8],
	[Vector2(2, -29), 1.6],
]
## Batch-2 placed spots that must stay clear.
const PRIOR_SPOTS := [
	Vector2(-20.5, -44.5), Vector2(-16.5, -44.5), Vector2(-8, -44),
	Vector2(-5, -41), Vector2(-1, -40), Vector2(6, -41),
	Vector2(-21.5, -37.5), Vector2(-20.5, -34), Vector2(-18, -28.5),
	Vector2(-15, -26.5), Vector2(-4, -26.5), Vector2(4.5, -26.8),
	Vector2(-22.2, -41.8), Vector2(-22, -31), Vector2(-20.6, -47.6),
	Vector2(-15, -47.8), Vector2(-14.6, -35.4), Vector2(-12, -33),
	Vector2(-5, -47.8), Vector2(-4.8, -44.2), Vector2(-2.8, -29.6),
	Vector2(-0.2, -26.8), Vector2(1, -47.6), Vector2(6, -29.6),
	Vector2(-18, -47.5), Vector2(-7.5, -47), Vector2(-16, -40.5),
	Vector2(-11, -40.5), Vector2(-2.5, -42.5), Vector2(2, -42.5),
	Vector2(6, -45.5), Vector2(-17.5, -35), Vector2(-11, -35.5),
	Vector2(-9.5, -31), Vector2(-12, -26.5), Vector2(-7.5, -26.5),
	Vector2(-22.5, -46), Vector2(-12.5, -48.75), Vector2(-1.75, -48.75),
	Vector2(6.5, -48.75), Vector2(-10.5, -43), Vector2(-14.25, -38.5),
	Vector2(5, -38.25), Vector2(-9.25, -37.5), Vector2(-3.75, -37.25),
	Vector2(1, -36.25), Vector2(-7, -31.25), Vector2(-19.25, -26.25),
]
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(-12, -45), 2.4], # Frozen Peal shrine
	[Vector2(-2, -45.5), 2.4], # glacier waystone
	[Vector2(-2, -46), 2.4], # rimewarden
	[Vector2(-19, -41), 2.4], # Hoarwen marker
	[Vector2(-8, -40), 2.4], # frost bell post (west)
	[Vector2(4, -44), 2.4], # frost bell post (east)
	[Vector2(-16, -32), 2.4], # ice lantern (west)
	[Vector2(0, -31), 2.4], # ice lantern (east)
	[Vector2(-10, -28), 2.4], # frozen pool rim
	[Vector2(-12, -29), 2.4], # Cindersong spot
	[Vector2(-17, -38), 2.4], # glowing ice spire (west)
	[Vector2(-6, -29), 2.4], # glowing ice spire (mid)
	[Vector2(3, -40), 2.4], # glowing ice spire (east)
	[Vector2(-11.8, -37.8), 2.4], # Hoarwen the hermit
	[Vector2(-13, -42), 2.4], # Listening Stone (heritage)
	[Vector2(-14, -42), 2.4], # cloudsilver item
	[Vector2(-21, -28), 2.4], # creature spawn (west)
	[Vector2(-10, -48), 2.4], # creature spawn (mid)
	[Vector2(4, -47), 2.4], # creature spawn (east)
	[Vector2(-18, -32), 2.4], # big crystals (west)
	[Vector2(0, -44), 2.4], # big crystals (east)
	[Vector2(-9, -34), 2.4], # Rimeshelf waystone
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("RIMESHELF_BATCH6_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/rimeshelf_batch6/MANIFEST.json", FileAccess.READ)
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
	for row in Scenery.RIMESHELF_BATCH6_PLAN:
		_check_row(row, sizes, heights, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("rimeshelf batch6 placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, heights: Dictionary,
		placed: Dictionary, spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/rimeshelf_batch6/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the Rimeshelf rect (x -24..8, z -50..-25).
	check(at.x - half.x >= -24.0, kind + " inside region west edge")
	check(at.x + half.x <= 8.0, kind + " inside region east edge")
	check(at.y - half.y >= -50.0, kind + " inside region north edge")
	check(at.y + half.y <= -25.0, kind + " inside region south edge")
	# The north road stays walkable and visible: clear of it, and
	# tall pieces never sit just south of it hiding the party.
	check(Biome.road_distance(at) > half.length() + 1.0,
		"%s clear of roads (%.2f)" % [kind, Biome.road_distance(at)])
	var height: float = heights.get(kind, 0.0) * row[3]
	if height >= 1.6 and at.x >= -9.0:
		var road := Biome.road_z(at.x, -1.0)
		check(not (at.y > road and at.y < road + height * 1.7),
			kind + " does not hide the road from camera")
	for keep in KEEP_CLEAR:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	for spot in PRIOR_SPOTS:
		check(at.distance_to(spot) >= 2.4,
			"%s spaced from prior kit %s" % [kind, str(spot)])
	# Frozen discs stay clear of prior-kit dressing.
	for disc in ICE_DISCS:
		var centre: Vector2 = disc[0]
		check(at.distance_to(centre) > disc[1] + 0.8,
			"%s clear of ice disc %s" % [kind, str(centre)])
	for other in spots:
		check(at.distance_to(other) >= 3.2,
			"%s spaced from %s" % [kind, str(other)])
	spots.append(at)
	check(row[3] >= 1.1 and row[3] <= 1.3, kind + " scale in guidance")
	check(absf(row[4]) <= 0.35, kind + " yaw near camera-facing")
	if kind in COLLIDER_KINDS:
		check(row[5] > 0.0, kind + " landmark collider")
	else:
		check(row[5] == 0.0, kind + " walk-through dressing")
	if kind == PERCH_KIND:
		# Open and uncaged: no collider, open ground around it.
		check(row[5] == 0.0, kind + " open, no collider")
		for other in spots:
			if other != at:
				check(at.distance_to(other) >= 3.2,
					kind + " open ground vs " + str(other))
