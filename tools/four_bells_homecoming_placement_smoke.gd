extends SceneTree
## Four Bells Homecoming kit placement: all 12 props placed exactly
## once as Chapter V homecoming dressing for Chimecross (celebration
## green outside the Roots Gate west of the mill pond, garland arch
## over the west arrival path, banner poles north of the square,
## quiet corners in the north garden), footprints (manifest size,
## scale) clear of the west cobble path lane (arch straddles it,
## feet only), market/picture-book props, pond, sluice, gates,
## houses, NPC routes, spawn/waystone/Wren, garden wall, Flourpuff
## pocket, story props and each other. Colliders on landmarks only
## (docs/FOUR_BELLS_HOMECOMING_KIT.md): bell stands + chorus risers
## solid, garland arch + banner poles feet only (walk-through open).
## Run: godot --headless --path . --script res://tools/four_bells_homecoming_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

const COLLIDER_KINDS := ["four_bell_stands_blank", "chorus_risers_ribbons"]
const FEET_KINDS := ["homecoming_garland_arch", "blank_banner_poles"]
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(0.6, 1.8), 3.0], # player spawn / square centre
	[Vector2(2.8, -1.4), 3.0], # Elder Wren (homecoming return)
	[Vector2(-3.4, 5.2), 3.0], # Chimecross waystone
	[Vector2(-20.7, 1.2), 3.0], # Westbank Gate
	[Vector2(-8.1, -16.4), 2.6], # Rimeshelf Gate
	[Vector2(-8.1, 14.0), 2.6], # Roots Gate
	[Vector2(4.1, 0.75), 2.6], # Orchard Gate
	[Vector2(2.4, -5.8), 3.0], [Vector2(-2.6, -6.4), 3.0], # houses
	[Vector2(-13.5, -2.5), 2.8], [Vector2(-15.0, 7.5), 3.0],
	[Vector2(-5.0, -13.0), 3.2], [Vector2(-8.0, -3.4), 2.6], # treehouse
	[Vector2(-3, 7), 2.2], [Vector2(2.5, 4), 1.8], # farmer/brewer routes
	[Vector2(-9, 4), 1.8], [Vector2(-11, 11), 1.8], # merchant/gatherer
	[Vector2(-9.5, 1.9), 1.8], [Vector2(-7.5, 3.7), 1.8], # gardener walk
	[Vector2(-13.5, -5.8), 1.8], # sunleaf apprentice walk
	[Vector2(-11, 18), 3.4], # mill pond
	[Vector2(-16.5, 18.5), 2.6], # sluice gate
	[Vector2(-9.5, 16.5), 2.6], # floating water lantern
	[Vector2(-9, 21), 2.6], # murmur
	[Vector2(-17, 11), 2.6], # rain bell shrine
	[Vector2(-18, 8), 2.6], # lantern arch gate
	[Vector2(-18, -6), 2.4], # Cindersong ember hearth
	[Vector2(-11.0, -1.1), 2.6], # market notice board
	[Vector2(-11.5, 5.0), 2.6], # market jam stand
	[Vector2(-7.0, 10.5), 2.6], # market stall
	[Vector2(-2.5, 12.2), 2.6], # market Chorling perch
	[Vector2(-4.2, -9.6), 2.6], # market bread oven
	[Vector2(0, -9.5), 2.6], # lantern string
	[Vector2(3, -15), 2.6], # chime lantern post
	[Vector2(2, -16), 2.6], # picture book page frame
	[Vector2(6, -7), 2.6], # icons bell emblem stand
	[Vector2(-7.5, -6.5), 2.6], # inn mailbox
	[Vector2(-19.5, -19.5), 2.6], # garden wall segment
	[Vector2(-14.5, -20.5), 2.6], # garden wall segment
	[Vector2(-9.5, -20.5), 2.6], # garden wall segment
	[Vector2(-12, -18), 2.6], # Chorling travel cushion
	[Vector2(-6, -18), 2.6], # ear-ring seal postbox
	[Vector2(0, -21.2), 2.6], # Flourpuff home
	[Vector2(-1.2, 21.2), 2.6], # picture book story rug
	[Vector2(-6.74, 21.91), 2.6], # picture book inkwell desk
	[Vector2(-5.43, 24.47), 2.6], # picture book bookmark stand
	[Vector2(-18, 22.5), 3.0], # wren epilogue mended gate
	[Vector2(-13.8, 23), 3.0], # wren epilogue garden bench
	[Vector2(-18, 27), 3.0], # wren epilogue mended rail
	[Vector2(-13.8, 27.5), 3.0], # wren epilogue carry-home perch
	[Vector2(-9.2, 25.8), 3.0], # wren epilogue second lantern
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FOUR_BELLS_HOMECOMING_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/four_bells_homecoming/MANIFEST.json",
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
	for row in Scenery.FOUR_BELLS_HOMECOMING_PLAN:
		_check_row(row, sizes, heights, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("four bells homecoming placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, heights: Dictionary,
		placed: Dictionary, spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/four_bells_homecoming/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the Chimecross rect (x -24..8, z -25..25; the south
	# green rows sit just past z 25 like the picture-book circle).
	check(at.x - half.x >= -24.0, kind + " inside region west edge")
	check(at.x + half.x <= 8.0, kind + " inside region east edge")
	check(at.y - half.y >= -25.0, kind + " inside region north edge")
	check(at.y + half.y <= 27.0, kind + " inside region south edge")
	# Biome roads stay walkable and visible.
	check(Biome.road_distance(at) > half.length() + 1.0,
		"%s clear of roads (%.2f)" % [kind, Biome.road_distance(at)])
	# West cobble path lane (z~1.2): only the garland arch straddles
	# it, feet colliders only, walk-through open.
	if kind == "homecoming_garland_arch":
		check(absf(at.y - 1.2) < 0.1, kind + " centred on arrival path")
	else:
		check(not (absf(at.y - 1.2) < half.y + 1.0),
			kind + " clear of road/path lane")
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
		check(row[5] < 0.0, kind + " feet colliders only")
	else:
		check(row[5] == 0.0, kind + " walk-through dressing")
