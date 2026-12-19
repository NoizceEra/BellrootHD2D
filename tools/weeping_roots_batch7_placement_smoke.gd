extends SceneTree
## Weeping Roots batch 7 kit placement: all 12 props placed exactly
## once as whisper-chain/cabal-clue dressing around the story,
## batch2-6 kits, footprints (manifest size, scale)
## clear of the south road (z~36 bending south) and cross road
## (x~22), ponds, waystone, gateways, rainwick NPCs, Chorling
## spots, murmurs, sluice/cache/tablet, story/batch2-6
## landmarks and each other. Colliders on landmarks only
## (docs/WEEPING_ROOTS_BATCH6.md): moss bell rain steps +
## ring-of-ears drip well + Chorling rain song ring + Morel tea
## stand solid, chapter-light drip arch feet only (walk-through
## open, Chorling ring never caged). Tall
## pieces north of the road or far enough south to never hide it
## from the authored camera (2.5D).
## Run: godot --headless --path . --script res://tools/weeping_roots_batch7_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

const COLLIDER_KINDS := ["moss_bell_post_pair", "root_gutter_barrel_row", "hollow_log_rain_shelter", "lantern_root_cradle", "chorling_rain_bough_perch"]
const FEET_KINDS := ["root_arch_drip_chimes", "root_bridge_plank_span"]
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(24.5, 33), 3.0], # Weeping Roots waystone
	[Vector2(22, 24.5), 3.0], # north gateway
	[Vector2(22, 44), 3.0], # south gateway
	[Vector2(16, 28), 3.0], # rainwick NPC
	[Vector2(26, 39), 3.0], # rainwick NPC
	[Vector2(45, 43), 3.0], # rainwick NPC
	[Vector2(20, 32), 3.0], # Drizzlet spot
	[Vector2(-9, 38), 3.0], # Mossbell spot
	[Vector2(52, 27), 3.0], # Knockroot spot
	[Vector2(-18, 44), 3.0], # murmur
	[Vector2(4, 40), 3.0], # murmur
	[Vector2(38, 47), 3.0], # murmur
	[Vector2(70, 44), 3.0], # murmur
	[Vector2(-15, 31), 3.0], # pond
	[Vector2(4, 44), 3.0], # pond
	[Vector2(31, 45), 3.0], # pond
	[Vector2(44, 28), 3.0], # pond
	[Vector2(68, 33), 3.0], # pond
	[Vector2(-2, 29), 3.0], # pond
	[Vector2(52, 40), 3.0], # south sluice
	[Vector2(40, 43), 3.0], # cache
	[Vector2(36, 42), 3.0], # Rain-Worn Tablet
	[Vector2(25, 30), 3.0], # Witness Reed Garden
	[Vector2(12, 29), 3.0], # morel shelter (story kit)
	[Vector2(38, 29), 3.0], # wet root arch (story kit)
	[Vector2(58, 29), 3.0], # old root doorframe (story kit)
	[Vector2(72, 29), 3.0], # chorling rain perch (story kit)
	[Vector2(-8, 31), 3.0], # rain chain post (story kit)
	[Vector2(48, 31), 3.0], # rain chain post (story kit)
	[Vector2(16, 30), 3.0], # root lantern post (story kit)
	[Vector2(64, 29), 3.0], # root lantern post (story kit)
	[Vector2(-4, 42), 3.0], # drip basin cluster (story kit)
	[Vector2(-14, 41), 3.0], # mushroom umbrella cluster (story kit)
	[Vector2(10, 42), 3.0], # root bench moss (story kit)
	[Vector2(27, 42), 3.0], # sap pool rim (story kit)
	[Vector2(52, 42), 3.0], # rain barrel set (story kit)
	[Vector2(66, 30), 3.0], # knockroot root drum
	[Vector2(20, 42), 3.0], # chorling song stones
	[Vector2(52, 30), 3.0], # chalk-hand switch post
	[Vector2(-19, 28.5), 3.0], # batch2 reading nook
	[Vector2(-11, 28), 3.0], # batch2 moss lantern row
	[Vector2(2, 28), 3.0], # batch2 bark message board
	[Vector2(8.5, 28.5), 3.0], # batch2 drip curtain arch
	[Vector2(33, 28.5), 3.0], # batch2 rain gauge totem
	[Vector2(55, 28), 3.0], # batch2 root cellar hatch
	[Vector2(-13, 45), 3.0], # batch2 puddle mirror stones
	[Vector2(-6, 45.5), 3.0], # batch2 leaf canopy bench
	[Vector2(14, 45), 3.0], # batch2 spore lamp cluster
	[Vector2(28, 46), 3.0], # batch2 root bridge mini span
	[Vector2(34.5, 47.5), 3.0], # batch2 fern planter row
	[Vector2(63, 44.5), 3.0], # batch2 chorling rain swing
	[Vector2(42, 32.5), 3.0], # batch3 tea nook
	[Vector2(58, 41), 3.0], # batch3 salamander stones
	[Vector2(30, 32.5), 3.0], # batch3 rat burrow mouth
	[Vector2(0, 47.5), 3.0], # batch3 hollow lantern row
	[Vector2(48, 27), 3.0], # batch3 moss bell shrine
	[Vector2(-9, 42.5), 3.0], # batch3 dew pool basin
	[Vector2(18, 47.5), 3.0], # batch3 cushion bench
	[Vector2(56, 47.5), 3.0], # batch3 chorling perch swing
	[Vector2(-20.5, 40.5), 3.0], # batch3 whisper reed hollow
	[Vector2(61, 32.5), 3.0], # batch3 bark signpost
	[Vector2(8.5, 47.5), 3.0], # batch3 glowcap cluster
	[Vector2(47, 47.5), 3.0], # batch3 plank gate
	[Vector2(62, 27.5), 3.0], # salamander spring emblem
	[Vector2(16, 42), 3.0], # root growth burst vfx
	[Vector2(-15.5, 27.5), 3.0], # batch4 moss bell bower
	[Vector2(-4.5, 32.5), 3.0], # batch4 turtle tide-letter nook
	[Vector2(5.5, 32), 3.0], # batch4 chapter-light stand
	[Vector2(36, 32.5), 3.0], # batch4 rat sorting table
	[Vector2(69, 27.5), 3.0], # batch4 chalk hand board
	[Vector2(0, 43), 3.0], # batch4 salamander steam bath
	[Vector2(66, 43.5), 3.0], # batch4 ring-of-ears seal stone
	[Vector2(42, 47.5), 3.0], # batch4 chorling berry ring
	[Vector2(51, 47.5), 3.0], # batch4 whisper listening bench
	[Vector2(24, 47.5), 3.0], # batch4 drip harp frame
	[Vector2(-19, 47), 3.0], # batch4 glowcap market stall
	[Vector2(60, 47.5), 3.0], # batch4 dewberry trellis
	[Vector2(-6, 27.5), 3.0], # batch5 frog rain steps
	[Vector2(29, 28.5), 3.0], # batch5 owl roost post
	[Vector2(-20, 32.5), 3.0], # batch5 moss bell rain chain frame
	[Vector2(1, 32.5), 3.0], # batch5 chalk hand rain shelter
	[Vector2(10.5, 32.5), 3.0], # batch5 ring-of-ears rain shrine
	[Vector2(56, 32.5), 3.0], # batch5 chorling dew ring stand
	[Vector2(72, 32.5), 3.0], # batch5 chapter-light lantern tree
	[Vector2(33, 42.5), 3.0], # batch5 turtle rain shelter bench
	[Vector2(48, 40.5), 3.0], # batch5 fox fern nook
	[Vector2(73, 42.5), 3.0], # batch5 rain chain drip basin
	[Vector2(-10, 47.5), 3.0], # batch5 root tea rain cart
	[Vector2(67, 47.5), 3.0], # batch5 glowcap rain library
	[Vector2(-17, 39.5), 3.0], # batch7 frog log
	[Vector2(-11.5, 32.5), 3.0], # batch7 owl roost
	[Vector2(7.5, 39.5), 3.0], # batch7 salamander slab
	[Vector2(49, 44), 3.0], # batch7 fox hollow
	[Vector2(54.5, 44.5), 3.0], # batch7 rat bench
	[Vector2(43, 40.5), 3.0], # batch7 turtle spiral
	[Vector2(14.5, 34.5), 3.0], # batch7 moss bell steps
	[Vector2(33.5, 34.5), 3.0], # batch7 chalk cairn
	[Vector2(51, 33), 3.0], # batch7 ring well
	[Vector2(64.5, 34.5), 3.0], # batch7 chorling ring
	[Vector2(5, 27), 3.0], # batch7 chapter arch
	[Vector2(71.5, 47.5), 3.0], # batch7 morel stand
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WEEPING_ROOTS_BATCH7_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/weeping_roots_batch7/MANIFEST.json", FileAccess.READ)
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
	for row in Scenery.WEEPING_ROOTS_BATCH7_PLAN:
		_check_row(row, sizes, heights, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("weeping roots batch7 placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, heights: Dictionary,
		placed: Dictionary, spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/weeping_roots_batch7/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the Weeping Roots rect (x -23..75, z 25.5..49.5).
	check(at.x - half.x >= -23.0, kind + " inside region west edge")
	check(at.x + half.x <= 75.0, kind + " inside region east edge")
	check(at.y - half.y >= 25.5, kind + " inside region north edge")
	check(at.y + half.y <= 49.5, kind + " inside region south edge")
	# Roads stay walkable and visible (arch/bridge feet included:
	# both sit off-road on side paths, walk-through open).
	check(Biome.road_distance(at) > half.length() + 1.0,
		"%s clear of roads (%.2f)" % [kind, Biome.road_distance(at)])
	# Tall pieces never sit just south of the south road hiding it
	# from the camera.
	var height: float = heights.get(kind, 0.0) * row[3]
	var road_z := Biome.road_z(at.x, 1.0)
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
	elif kind in FEET_KINDS:
		check(row[5] < 0.0, kind + " feet colliders only")
	else:
		check(row[5] == 0.0, kind + " walk-through dressing")
