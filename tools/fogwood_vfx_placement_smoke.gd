extends SceneTree
## Fogwood batch3 + VFX placement: all 24 props (last unplaced kits)
## placed exactly once, footprints clear of roads and open pond water,
## tall pieces never hide the road, colliders per kit docs (arches/gates
## feet-only, VFX non-physical), and every prop goes through landmark()
## which range-culls at 58 m with shadows off (draw-call ratchet lock).
## Run: godot --headless --path . --script res://tools/fogwood_vfx_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FOGWOOD_VFX_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	# Draw-call ratchet lock: landmark() must keep its 58 m cull.
	var src := FileAccess.get_file_as_string("res://scripts/scenery.gd")
	check(src.contains("visibility_range_end = 58.0"),
		"landmark 58m visibility cull present")
	check(src.contains("_fogwood_batch3()") and src.contains("_vfx_placement()"),
		"both placement passes wired in build()")
	_check_kit("fogwood_batch3", Scenery.FOGWOOD_BATCH3_PLAN,
		["hollow_log_reading_nook", "old_signpost_moss", "chorling_fog_perch"],
		["moss_bell_arch", "mist_curtain_frame", "dew_web_gate"])
	_check_kit("vfx", Scenery.VFX_PLAN, [], [])
	print("fogwood+vfx placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_kit(kit: String, plan: Array, collider_kinds: Array,
		feet_kinds: Array) -> void:
	var f := FileAccess.open("res://art/models/%s/MANIFEST.json" % kit,
		FileAccess.READ)
	check(f != null, kit + " manifest readable")
	if f == null:
		return
	var sizes := {}
	var heights := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
		heights[p.id] = p.size_m[1]
	check(sizes.size() == 12, kit + " manifest has 12 props")
	check(plan.size() == 12, kit + " plan has 12 rows")
	var placed := {}
	var spots: Array[Vector2] = []
	for row in plan:
		var kind: String = row[0]
		check(sizes.has(kind), kind + " in manifest")
		check(not placed.has(kind), kind + " placed once")
		placed[kind] = true
		var scene := load("res://art/models/%s/%s.glb" % [kit, kind]) \
			as PackedScene
		check(scene != null, kind + " GLB loads")
		var at := Vector2(row[1], row[2])
		var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
		check(Biome.road_distance(at) > half.length() + 0.8,
			"%s clear of roads (%.2f)" % [kind, Biome.road_distance(at)])
		var height: float = heights.get(kind, 0.0) * row[3]
		var road := Biome.road_z(at.x, -1.0 if at.y < 0.0 else 1.0)
		check(not (height >= 1.6 and at.y > road
			and at.y < road + height * 1.7),
			kind + " does not hide the road")
		var pond_edge := 99.0
		for w in Biome.PONDS:
			pond_edge = minf(pond_edge,
				at.distance_to(Vector2(w.x, w.y)) - w.z)
		check(pond_edge > -0.6,
			"%s not in open water (%.2f)" % [kind, pond_edge])
		for other in spots:
			check(at.distance_to(other) >= 3.5,
				"%s spaced from %s" % [kind, str(other)])
		spots.append(at)
		check(row[3] >= 1.1 and row[3] <= 1.3, kind + " scale in guidance")
		check(absf(row[4]) <= 0.35, kind + " yaw near camera-facing")
		if kind in collider_kinds:
			check(row[5] > 0.0, kind + " landmark collider")
		elif kind in feet_kinds:
			check(row[5] < 0.0, kind + " feet colliders only")
		else:
			check(row[5] == 0.0, kind + " walk-through / non-physical")
	check(placed.size() == 12, kit + " all 12 placed")
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
