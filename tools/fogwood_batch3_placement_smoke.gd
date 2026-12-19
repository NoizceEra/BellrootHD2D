extends SceneTree
## Fogwood batch 3 kit placement: all 12 props placed exactly once in
## Fogwood (scenery FOGWOOD_BATCH3_PLAN) — tall row north of the
## z~-36 road, low row south of it — footprints (manifest size,
## scale) clear of roads, cross road, pond, spirit lanterns and
## wave1/wave2/habitat/icon props and each other. Colliders per kit
## guidance (docs/FOGWOOD_BATCH3_KIT.md): arch/frame/gate/perch
## feet-only so walk-throughs stay open (perch never caged),
## reading nook solid, rest walk-through.
## Run: godot --headless --path . --script res://tools/fogwood_batch3_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

const SOLID_KINDS := ["hollow_log_reading_nook"]
const FEET_KINDS := ["dew_web_gate", "moss_bell_arch",
	"mist_curtain_frame", "chorling_fog_perch"]
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(48, -45), 4.6], # pond (r 2.8) + rim
	[Vector2(48, -47.5), 3.4], # veiled chime shrine
	[Vector2(16, -43), 3.4], # spiderweb arch
	[Vector2(16, -44), 3.4], # mossbell moss cradle
	[Vector2(21, -44), 3.4], # echo stone
	[Vector2(30, -42), 3.4], # moss quiet bell post
	[Vector2(33, -44), 3.4], # fog brazier
	[Vector2(36, -46), 3.4], # hollow log
	[Vector2(44, -44), 3.4], # hushcap quiet nook
	[Vector2(44, -41.5), 3.4], # mist catcher
	[Vector2(57, -45), 3.4], # spirit lantern
	[Vector2(58, -42), 3.4], # glimmermoth lantern perch
	[Vector2(58, -47.5), 3.4], # moss bell emblem
	[Vector2(63, -45), 3.4], # quiet bell moss
	[Vector2(63, -42), 3.4], # fog bell post
	[Vector2(66, -46.5), 3.4], # hollow log east
	[Vector2(70, -41), 3.4], # spirit lantern
	[Vector2(75, -44), 3.4], # owl watch emblem
	[Vector2(17, -29), 3.4], # fog bell post south
	[Vector2(24.5, -25.5), 3.4], # waymarker shard
	[Vector2(27, -30.5), 3.4], # wick lantern workbench
	[Vector2(38, -30.8), 3.4], # senderless letter post
	[Vector2(39, -27), 3.4], # echo stone south
	[Vector2(47, -30), 3.4], # fog bell post south-east
	[Vector2(56, -30.5), 3.4], # drowned signpost
	[Vector2(58, -27.5), 3.4], # root bench
	[Vector2(68, -30), 3.4], # echo stone east
	[Vector2(69, -31), 3.4], # fog brazier east
	[Vector2(22, -22), 3.4], # gateway
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FOGWOOD_BATCH3_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/fogwood_batch3/MANIFEST.json", FileAccess.READ)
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
	for row in Scenery.FOGWOOD_BATCH3_PLAN:
		_check_row(row, sizes, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("fogwood batch3 placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary,
		placed: Dictionary, spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/fogwood_batch3/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the Fogwood dressing rect (scenery _fogwood area).
	check(at.x - half.x >= 9.0, kind + " inside region west edge")
	check(at.x + half.x <= 75.0, kind + " inside region east edge")
	check(at.y - half.y >= -49.5, kind + " inside region north edge")
	check(at.y + half.y <= -20.5, kind + " inside region south edge")
	# Roads (north long road + cross road) stay walkable and visible.
	check(Biome.road_distance(at) > half.length() + 0.4,
		"%s clear of roads (%.2f)" % [kind, Biome.road_distance(at)])
	# Tall row north of the road, low row south of it (2.5D camera).
	if kind in FEET_KINDS or kind in SOLID_KINDS \
			or kind == "spore_glow_cluster":
		check(at.y < Biome.road_z(at.x, -1.0) - 6.0,
			kind + " tall piece north of road")
	else:
		check(at.y > Biome.road_z(at.x, -1.0) + 4.0,
			kind + " low piece south of road")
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
	if kind in SOLID_KINDS:
		check(row[5] > 0.0, kind + " landmark collider")
	elif kind in FEET_KINDS:
		# Open arch/frame/gate/perch, feet only: never a cage.
		check(row[5] < 0.0, kind + " open, feet colliders only")
	else:
		check(row[5] == 0.0, kind + " walk-through dressing")
