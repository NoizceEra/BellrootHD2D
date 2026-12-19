extends SceneTree
## Storm Crown batch 7 kit placement: all 12 props placed exactly
## once as cozy storm-weather dressing east of the cross road,
## footprints (manifest size, scale) clear of the long roads
## (z~+-36), the cross road (x~80-82.5), Cog's stall, the
## observatories, the Stormglass Stand, the stormwarden and each
## other. Colliders on landmarks only (docs/STORMCROWN_BATCH7.md).
## Run: godot --headless --path . --script res://tools/stormcrown_batch7_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

const COLLIDER_KINDS := ["moss_bell_dawn_shrine_steps",
	"ring_of_ears_dawn_well", "storm_dawn_bell_cradle"]
const ARCH_KINDS := ["dawn_chapter_lantern_arch"]
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(83.2, 7.0), 3.0], # Cog the Storm Tinker
	[Vector2(85.4, 6.4), 2.6], # Cog's stall
	[Vector2(93.3, 5.5), 2.6], # Silverwind gardener
	[Vector2(103.8, 5.5), 2.6], # visiting archivist
	[Vector2(104, 17), 5.0], # south observatory
	[Vector2(102, -39), 3.4], # north observatory
	[Vector2(92, 18), 3.4], # Stormglass Stand (heritage)
	[Vector2(101, 33), 4.5], # stormwarden
	[Vector2(93, -18), 3.0], # north sluice
	[Vector2(92, -20), 3.0], # Thundersnoot spot
	[Vector2(88, -18), 3.0], # wind vane post
	[Vector2(86, -8), 3.0], # cog marker
	[Vector2(98, -26), 3.0], # observatory dish
	[Vector2(104, -24), 3.0], # sky anchor rock
	[Vector2(93, 12), 2.8], # rain chain barrel
	[Vector2(89, 28), 3.0], # storm bell post (south)
	[Vector2(108, 8), 3.0], # east waystone/spawn point
	[Vector2(100, 2), 3.0], # creature spawn point
	[Vector2(99, -13), 3.2], # rain gauge garden (batch2)
	[Vector2(95, -10), 3.2], # rain chime post (batch2)
	[Vector2(107, -14), 3.4], # dawn after storm marker (batch2)
	[Vector2(88, -29), 3.4], # storm jar shelf (batch3)
	[Vector2(92, -29), 3.4], # barometer kiosk (batch3)
	[Vector2(101, 27), 3.4], # Chorling rain perch (batch3)
	[Vector2(106, 24), 3.4], # cloud watching perch (batch2)
	[Vector2(92, 44), 3.0], # storm rod (south)
	[Vector2(96, -45), 3.4], # Thunder Toll shrine
	[Vector2(85, -44), 3.2], # lightning rod cluster
	[Vector2(107, -45), 3.2], # storm bell post (north)
	[Vector2(96, -20), 3.4], # rainbow prism arch (batch4)
	[Vector2(102, -18), 3.4], # owl whisper roost (batch4)
	[Vector2(87, -24), 3.4], # salamander nook (batch4)
	[Vector2(85, -31.5), 3.4], # frog whisper stones (batch4)
	[Vector2(88, 33), 3.4], # rain barrel planters (batch4)
	[Vector2(92, 32), 3.4], # story circle stools (batch4)
	[Vector2(96, 31.5), 3.4], # canvas sail shade (batch4)
	[Vector2(106, 32), 3.4], # bell-rope frame (batch4)
	[Vector2(89, 41), 3.4], # nursery beds (batch4)
	[Vector2(96, 43), 3.4], # kite-tail table (batch4)
	[Vector2(100.5, 41), 3.4], # Chorling swing (batch4)
	[Vector2(106, 41), 3.4], # lookout steps (batch4)
	[Vector2(90, -47), 3.4], # storm chapter lantern (batch5)
	[Vector2(101, -46), 3.4], # wind harp frame (batch5)
	[Vector2(88, -41.5), 3.4], # fox whisper den (batch5)
	[Vector2(93, -24), 3.4], # chalk hand storm wall (batch5)
	[Vector2(86, -15.5), 3.4], # moss bell storm shelf (batch5)
	[Vector2(107, -8), 3.4], # ring of ears storm post (batch5)
	[Vector2(101, 12.5), 3.4], # rat post storm box (batch5)
	[Vector2(86, 17), 3.4], # turtle rain shelter (batch5)
	[Vector2(85, 27), 3.4], # Chorling storm ring perch (batch5)
	[Vector2(107, 27.5), 3.4], # thunder soup tripod (batch5)
	[Vector2(92, 47.5), 3.4], # puddle boat dock (batch5)
	[Vector2(101, 47), 3.4], # pinwheel storm garden (batch5)
	[Vector2(94, -41), 3.4], # lightning rod garden post (batch6)
	[Vector2(99, -41), 3.4], # storm bell rope pulley (batch6)
	[Vector2(108, -40), 3.4], # thunder toll bowl stand (batch6)
	[Vector2(84.8, -39), 3.4], # fox whisper signpost (batch6)
	[Vector2(85.6, -20.5), 3.4], # chalk hand storm cairn (batch6)
	[Vector2(107, -20), 3.4], # moss bell wind frame (batch6)
	[Vector2(86, -1.5), 3.4], # rat whisper tunnel door (batch6)
	[Vector2(86, 12.5), 3.4], # cog tool cart (batch6)
	[Vector2(108, 3), 3.4], # ring of ears notice ring (batch6)
	[Vector2(93, 25.5), 3.4], # turtle whisper pond stones (batch6)
	[Vector2(85, 46.5), 3.4], # chorling open song ring (batch6)
	[Vector2(107, 46.5), 3.4], # dawn lantern gateposts (batch6)
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("STORMCROWN_BATCH7_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/stormcrown_batch7/MANIFEST.json", FileAccess.READ)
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
	for row in Scenery.STORMCROWN_BATCH7_PLAN:
		_check_row(row, sizes, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("stormcrown batch7 placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, placed: Dictionary,
		spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/stormcrown_batch7/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the Storm Crown area, east of the cross road.
	check(at.x - half.x >= 83.0, kind + " east of cross road")
	check(at.x + half.x <= 110.0, kind + " inside region east edge")
	# Long roads (z~+-36, bending south) stay walkable and visible.
	check(Biome.road_distance(at) > half.length() + 1.0,
		"%s clear of roads (%.2f)" % [kind, Biome.road_distance(at)])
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
	elif kind in ARCH_KINDS:
		check(row[5] < 0.0, kind + " arch feet colliders only")
	else:
		check(row[5] == 0.0, kind + " walk-through dressing")
