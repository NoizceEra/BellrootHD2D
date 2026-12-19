extends SceneTree
## Orchard Boughs batch 2 kit placement: all 12 props placed exactly
## once as cozy orchard dressing around the orchard_boughs_story kit,
## footprints (manifest size, scale) clear of the middle road
## (z~1.2 dipping south) and cross road (x~22 bulging east), the
## pond, windmill, Barley, waystones, lamps, spawns, story spots,
## story-kit landmarks and each other. Colliders on landmarks only
## (docs/ORCHARD_BOUGHS_BATCH2_KIT.md): weigh station + Chorling song
## swing solid, blossom arch feet only (walk-under open, straddling
## the cross road at its north end).
## Run: godot --headless --path . --script res://tools/orchard_boughs_batch2_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

const COLLIDER_KINDS := ["harvest_weigh_station", "chorling_song_swing"]
const ARCH_KIND := "blossom_archway"
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(11.2, 3.8), 3.0], # Barley, Orchard Keeper
	[Vector2(24.5, -2.4), 3.0], # Orchard Boughs waystone
	[Vector2(39.5, 4.6), 3.0], # Tower Gate waystone
	[Vector2(11, 3), 3.0], # lamp (west)
	[Vector2(20, -2), 3.0], # lamp (mid)
	[Vector2(31, 3), 3.0], # lamp (east)
	[Vector2(40, 3.6), 3.0], # lamp (tower)
	[Vector2(38, 9.5), 3.0], # Resting Ring heritage / Hidden Garden Bell
	[Vector2(30, -13), 3.0], # puffernote Chorling spot
	[Vector2(14, -16), 3.0], # glimmermoth Chorling spot
	[Vector2(17, -13), 3.0], # pealbud (west)
	[Vector2(29, -13), 3.0], # pealbud (mid)
	[Vector2(34, 11), 3.0], # pealbud (south)
	[Vector2(17, 12), 3.0], # murmur (south-west)
	[Vector2(38, -8), 3.0], # murmur (east)
	[Vector2(12, -12), 3.0], # murmur (north-west)
	[Vector2(31, 18), 3.0], # murmur (south)
	[Vector2(15, -6), 3.0], # wood item 1
	[Vector2(26, 7), 3.0], # wood item 2
	[Vector2(35, -3), 3.0], # wood item 3
	[Vector2(13, -3), 3.0], # imp spawn
	[Vector2(16, 4), 3.0], # imp spawn
	[Vector2(19, -5), 3.0], # imp spawn
	[Vector2(27, -3), 3.0], # imp spawn
	[Vector2(31, 6), 3.0], # imp spawn
	[Vector2(24, -11), 3.0], # bat spawn
	[Vector2(29, 10), 3.0], # bat spawn
	[Vector2(36, -8), 3.0], # golem spawn
	[Vector2(34, 15), 3.0], # elite golem spawn
	[Vector2(34, 7), 3.0], # snarl spawn / quest objective
	[Vector2(13, 9), 3.0], # pond
	[Vector2(36.5, -17), 3.0], # windmill
	[Vector2(16, -2.6), 3.0], # lantern string (west)
	[Vector2(28.5, -8), 3.0], # lantern string (east)
	[Vector2(14, -14), 3.0], # streamer pole set (story kit)
	[Vector2(30, -15), 3.0], # orchard bell post (story kit)
	[Vector2(37, -9), 3.0], # windbent sapling (story kit)
	[Vector2(16, -8), 3.0], # kind scarecrow (story kit)
	[Vector2(11.5, -16), 3.0], # chorling blossom perch (story kit)
	[Vector2(27, -7), 3.0], # wind chime post (story kit)
	[Vector2(15, 6), 3.0], # harvest ladder cart (story kit)
	[Vector2(29, 7), 3.0], # cider press (story kit)
	[Vector2(17, 13), 3.0], # fruit crate cluster (story kit)
	[Vector2(33, 4), 3.0], # grafting bench (story kit)
	[Vector2(11, 15), 3.0], # harvest basket cluster (story kit)
	[Vector2(14, 10), 3.0], # hand carry lantern
	[Vector2(27, -12), 3.0], # bell post small
	[Vector2(18, 14), 3.0], # hand bell set
	[Vector2(34, -13), 3.0], # wind chime bells
	[Vector2(36, -16), 3.0], # puffernote wind perch
	[Vector2(12, 16), 3.0], # dewberry feeding bowl
	[Vector2(12.5, -8.5), 3.0], # fruit tree
	[Vector2(17, -14), 3.0], # fruit tree
	[Vector2(29, -7.5), 3.0], # fruit tree
	[Vector2(33, -17), 3.0], # fruit tree
	[Vector2(39, -12), 3.0], # fruit tree
	[Vector2(12, -17), 3.0], # fruit tree
	[Vector2(11.5, 17), 3.0], # fruit tree
	[Vector2(33.5, 12), 3.0], # fruit tree
	[Vector2(39.5, 17), 3.0], # fruit tree
	[Vector2(15, 14), 3.0], # fruit tree
	[Vector2(31, -2.8), 3.0], # fruit tree
	[Vector2(28, 16), 3.0], # fruit tree
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ORCHARD_BOUGHS_BATCH2_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/orchard_boughs_batch2/MANIFEST.json", FileAccess.READ)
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
	for row in Scenery.ORCHARD_BOUGHS_BATCH2_PLAN:
		_check_row(row, sizes, heights, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("orchard boughs batch2 placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, heights: Dictionary,
		placed: Dictionary, spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/orchard_boughs_batch2/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the Orchard Boughs rect (x 8..42, z -20..20).
	check(at.x - half.x >= 8.0, kind + " inside region west edge")
	check(at.x + half.x <= 42.0, kind + " inside region east edge")
	check(at.y - half.y >= -20.0, kind + " inside region north edge")
	check(at.y + half.y <= 20.0, kind + " inside region south edge")
	if kind == ARCH_KIND:
		# Walk-under: centred on the cross road, feet clear of it.
		var road_x := Biome.cross_x(22.0, at.y)
		check(absf(at.x - road_x) < 0.5,
			"%s straddles cross road (%.2f)" % [kind, road_x])
		for side in [-1.0, 1.0]:
			check(absf(at.x + side * 1.45 - road_x) > 1.0,
				kind + " foot clear of road")
	else:
		# Roads stay walkable and visible.
		check(Biome.road_distance(at) > half.length() + 1.0,
			"%s clear of roads (%.2f)" % [kind, Biome.road_distance(at)])
	# Tall pieces never sit just south of the middle road hiding it
	# from the camera.
	var height: float = heights.get(kind, 0.0) * row[3]
	var road_z := Biome.middle_z(at.x)
	if height >= 1.6:
		check(not (at.y > road_z and at.y < road_z + height * 1.7),
			kind + " does not hide the road from camera")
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
	elif kind == ARCH_KIND:
		check(row[5] < 0.0, kind + " arch feet colliders only")
	else:
		check(row[5] == 0.0, kind + " walk-through dressing")
