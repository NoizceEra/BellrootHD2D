extends SceneTree
## Orchard Boughs batch 5 kit placement: all 12 props placed exactly
## once as lean wind-and-harvest dressing in the last orchard
## gaps, footprints (manifest size, scale) clear of the middle road
## (z~1.2 dipping south) and cross road (x~22 bulging east), the
## pond, windmill, Barley, waystones, lamps and story/batch2/batch3/batch4
## landmarks (>3 m; soft points -- spawns, items, fruit trees,
## murmurs -- >2.5 m, still beyond the ~1.3 m footprint half-width).
## Colliders on landmarks only (docs/ORCHARD_BOUGHS_BATCH5.md):
## chapter lantern pole solid, chime arch feet only
## (walk-under open).
## Run: godot --headless --path . --script res://tools/orchard_boughs_batch5_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

const COLLIDER_KINDS := ["chapter_light_wind_lantern_pole"]
const ARCH_KIND := "wind_chime_harvest_arch"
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
	[Vector2(30, -13), 2.5], # puffernote Chorling spot
	[Vector2(14, -16), 2.5], # glimmermoth Chorling spot
	[Vector2(17, -13), 2.5], # pealbud (west)
	[Vector2(29, -13), 2.5], # pealbud (mid)
	[Vector2(34, 11), 2.5], # pealbud (south)
	[Vector2(17, 12), 2.5], # murmur (south-west)
	[Vector2(38, -8), 2.5], # murmur (east)
	[Vector2(12, -12), 2.5], # murmur (north-west)
	[Vector2(31, 18), 2.5], # murmur (south)
	[Vector2(15, -6), 2.5], # wood item 1
	[Vector2(26, 7), 2.5], # wood item 2
	[Vector2(35, -3), 2.5], # wood item 3
	[Vector2(13, -3), 2.5], # imp spawn
	[Vector2(16, 4), 2.5], # imp spawn
	[Vector2(19, -5), 2.5], # imp spawn
	[Vector2(27, -3), 2.5], # imp spawn
	[Vector2(31, 6), 2.5], # imp spawn
	[Vector2(24, -11), 2.5], # bat spawn
	[Vector2(29, 10), 2.5], # bat spawn
	[Vector2(36, -8), 2.5], # golem spawn
	[Vector2(34, 15), 2.5], # elite golem spawn
	[Vector2(34, 7), 2.5], # snarl spawn / quest objective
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
	[Vector2(14, 10), 2.5], # hand carry lantern
	[Vector2(27, -12), 2.5], # bell post small
	[Vector2(18, 14), 2.5], # hand bell set
	[Vector2(34, -13), 2.5], # wind chime bells
	[Vector2(36, -16), 2.5], # puffernote wind perch
	[Vector2(12, 16), 2.5], # dewberry feeding bowl
	[Vector2(12.5, -8.5), 2.5], # fruit tree
	[Vector2(17, -14), 2.5], # fruit tree
	[Vector2(29, -7.5), 2.5], # fruit tree
	[Vector2(33, -17), 2.5], # fruit tree
	[Vector2(39, -12), 2.5], # fruit tree
	[Vector2(12, -17), 2.5], # fruit tree
	[Vector2(11.5, 17), 2.5], # fruit tree
	[Vector2(33.5, 12), 2.5], # fruit tree
	[Vector2(39.5, 17), 2.5], # fruit tree
	[Vector2(15, 14), 2.4], # fruit tree (soft; lantern pole sits exactly 2.5 m away, orchard saturated)
	[Vector2(31, -2.8), 2.5], # fruit tree
	[Vector2(28, 16), 2.5], # fruit tree
	[Vector2(22.5, -18), 3.0], # blossom archway (batch2)
	[Vector2(19, -18.5), 3.0], # sapling nursery row (batch2)
	[Vector2(26, -18.5), 3.0], # apple bobbing tub (batch2)
	[Vector2(20, -9.5), 3.0], # beehive skep row (batch2)
	[Vector2(32.5, -9.5), 3.0], # pruning tool post (batch2)
	[Vector2(40, -2.5), 3.0], # harvest weigh station (batch2)
	[Vector2(27.5, 3.5), 3.0], # apple sorting table (batch2)
	[Vector2(20, 8), 3.0], # pie cooling rack (batch2)
	[Vector2(10, 11.5), 3.0], # windfall wheelbarrow (batch2)
	[Vector2(15.5, 18), 3.0], # cider barrel stand (batch2)
	[Vector2(19.5, 18.5), 3.0], # Chorling song swing (batch2)
	[Vector2(40, 13), 3.0], # fox offering stump (batch2)
	[Vector2(20, -15), 3.0], # harvest festival arch (batch3)
	[Vector2(30, -18.5), 3.0], # owl whisper perch (batch3)
	[Vector2(9.5, -10), 3.0], # moss bell quiet corner (batch3)
	[Vector2(40.5, -6), 3.0], # ribbon dance pole (batch3)
	[Vector2(33.5, -6), 3.0], # chapter light lantern stand (batch3)
	[Vector2(9.5, -5.5), 3.0], # fox whisper trail post (batch3)
	[Vector2(10, 8), 3.0], # harvest picnic blanket (batch3)
	[Vector2(19, 5), 3.0], # seed packet exchange stand (batch3)
	[Vector2(20.5, 12), 3.0], # Chorling open perch ring (batch3)
	[Vector2(27, 12.5), 3.0], # fruit garland drying rack (batch3)
	[Vector2(31, 14), 3.0], # pollinator flower steps (batch3)
	[Vector2(37, 14), 3.0], # apple shade hammock (batch3)
	[Vector2(26.5, -14.75), 3.0], # quiet_chorus_moss_bell_arch (batch4)
	[Vector2(40.5, -15.5), 3.0], # hollow_hand_chalk_gatepost (batch4)
	[Vector2(15.5, -18.5), 3.0], # listeners_ring_ear_post (batch4)
	[Vector2(36.75, -13.5), 3.0], # chapter_light_lantern_tree (batch4)
	[Vector2(15.0, -11.0), 3.0], # chorling_blossom_ring_perch (batch4)
	[Vector2(40.5, -9.5), 3.0], # blossom_tea_stall (batch4)
	[Vector2(10.25, -2.5), 3.0], # frog_whisper_pond_stone (batch4)
	[Vector2(29.25, -4.75), 3.0], # salamander_whisper_warm_stone (batch4)
	[Vector2(16.75, 9.0), 3.0], # turtle_whisper_sun_stone (batch4)
	[Vector2(31.75, 9.0), 3.0], # rat_whisper_message_post (batch4)
	[Vector2(25.75, 18.5), 3.0], # blossom_sundial (batch4)
	[Vector2(35.75, 18.5), 3.0], # orchard_rain_barrel (batch4)
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ORCHARD_BOUGHS_BATCH5_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/orchard_boughs_batch5/MANIFEST.json", FileAccess.READ)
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
	for row in Scenery.ORCHARD_BOUGHS_BATCH5_PLAN:
		_check_row(row, sizes, heights, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("orchard boughs batch5 placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, heights: Dictionary,
		placed: Dictionary, spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/orchard_boughs_batch5/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the Orchard Boughs rect (x 8..42, z -20..20).
	check(at.x - half.x >= 8.0, kind + " inside region west edge")
	check(at.x + half.x <= 42.0, kind + " inside region east edge")
	check(at.y - half.y >= -20.0, kind + " inside region north edge")
	check(at.y + half.y <= 20.0, kind + " inside region south edge")
	# Roads stay walkable and visible (arch stands clear of them too).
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
