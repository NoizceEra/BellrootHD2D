extends SceneTree
## Plains Outer Watch kit placement: all 12 props placed exactly once
## in Great Plains — Outer Watch (local x +-44, z +-28) via
## story_kit_props PLAINS_PLANS["great_plains"], footprints (manifest
## size, scale) inside the region and clear of the winding road
## polyline (4.2 m wide; the watch arch alone spans it, feet only),
## arrival (-39,0), east gate (39,0), NPC/prompt spots, fox camp,
## rooms, stalls and existing story props. Colliders on landmarks
## only; arches collide on feet only (block -1), and the road arch's
## feet rotate with its pi/2 yaw to the road edges.
## Run: godot --headless --path . --script res://tools/plains_outerwatch_placement_smoke.gd
const Props := preload("res://scripts/underroot/story_kit_props.gd")

## Road centreline (great_plains_region.gd), local coords.
const ROAD := [Vector2(-43, 0), Vector2(-32, 1.5), Vector2(-22, 5),
	Vector2(-10, 3), Vector2(1, -3.5), Vector2(13, 1.5), Vector2(24, -3),
	Vector2(33, -1), Vector2(43, 0)]
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(-39, 0), 3.0], # arrival / vault return
	[Vector2(39, 0), 3.2], # east gate to Windgrass
	[Vector2(-14, 6), 2.6], # Rowan fox scout
	[Vector2(0, -8), 2.6], # owl liaison
	[Vector2(14, 6), 2.6], # automaton
	[Vector2(28, -6), 2.6], # Sable fox keeper
	[Vector2(-10, 10), 3.0], # court proof prompt
	[Vector2(-4, 15), 3.0], # Rowan companion prompt
	[Vector2(38, -16), 3.4], # bridge defence prompt
	[Vector2(-25, -3), 2.2], # roadwork sites
	[Vector2(-5, -3), 2.2],
	[Vector2(22, 3), 2.2],
	[Vector2(-30, 5), 2.6], # courier dispatch
	[Vector2(-30, -5), 2.6], # shop
	[Vector2(-18, 14), 4.6], # fox camp tents/fire/table
	[Vector2(-19, -10), 4.6], # hearth room
	[Vector2(12, -10), 4.6], # route archive
	[Vector2(-28, -17), 3.4], # market stalls
	[Vector2(20, -17), 3.4],
	[Vector2(21, -10), 3.2], # existing outer watch post
	[Vector2(-24, 10), 3.2], # fox scout cairn
	[Vector2(-30, -10), 3.2], # wind ribbon pole
	[Vector2(38, -21), 3.4], # horizon tree
	[Vector2(28, 1), 2.6], # milestone + lantern
]
const LANDMARKS := ["waystation_bench_shelter", "sedges_lantern_shrine",
	"windgrass_streamer_pole", "ancient_bridge_segment_arch",
	"ancient_bridge_rail_pylon"]
const ARCHES := ["outer_watch_post_arch", "chorling_perch_windgrass_arch"]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PLAINS_OUTERWATCH_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/plains_outerwatch/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	var placed := {}
	var spots := []
	for row in Props.PLAINS_PLANS["great_plains"]:
		if row[0] != "plains_outerwatch":
			continue
		_check_row(row, sizes, placed)
		spots.append([row[1], Vector2(row[2], row[3])])
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			check(spots[i][1].distance_to(spots[j][1]) >= 4.0,
				"%s clear of %s" % [spots[i][0], spots[j][0]])
	# Dressing actually instantiates: 12 kit nodes under the host,
	# and the road arch's foot colliders sit at the road edges
	# (z ~1.0 +- 1.62), not on the road centre.
	var parent := Node3D.new()
	root.add_child(parent)
	Props.dress_plains(parent, "great_plains", false)
	var host := parent.get_node_or_null("GreatPlainsStoryProps")
	check(host != null, "dress_plains host built")
	if host != null:
		var kit_nodes := 0
		var arch_feet: Array[float] = []
		for child in host.get_children():
			if child is MeshInstance3D and \
					str(child.get_meta("story_kit_kind", "")) in sizes:
				kit_nodes += 1
			if child is StaticBody3D and \
					absf(child.position.x + 35.5) < 0.1 and \
					absf(child.position.z - 1.0) < 2.5:
				arch_feet.append(child.position.z)
		check(kit_nodes == 12, "12 kit nodes dressed (%d)" % kit_nodes)
		check(arch_feet.size() == 2, "arch has 2 foot colliders")
		for z in arch_feet:
			check(absf(absf(z - 1.0) - 1.62) < 0.05,
				"arch foot at road edge z=%.2f" % z)
	_finish()

func _finish() -> void:
	print("plains outerwatch placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _road_distance(at: Vector2) -> float:
	var best := INF
	for i in ROAD.size() - 1:
		var a: Vector2 = ROAD[i]
		var b: Vector2 = ROAD[i + 1]
		var t := clampf((at - a).dot(b - a) / a.distance_squared_to(b), 0.0, 1.0)
		best = minf(best, at.distance_to(a.lerp(b, t)))
	return best

func _check_row(row: Array, sizes: Dictionary, placed: Dictionary) -> void:
	var kind: String = row[1]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/plains_outerwatch/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[2], row[3])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[5] / 2.0
	# Inside Great Plains bounds (x +-44, z +-28); rotated arch swaps axes.
	var ext := Vector2(half.y, half.x) if absf(row[4]) > 1.0 else half
	check(at.x - ext.x >= -44.0 and at.x + ext.x <= 44.0,
		kind + " inside x bounds")
	check(at.y - ext.y >= -28.0 and at.y + ext.y <= 28.0,
		kind + " inside z bounds")
	# Clear of the road (half-width 2.1 + footprint), arch excepted:
	# it spans the road with its feet at the edges.
	if kind == "outer_watch_post_arch":
		check(_road_distance(at) < 0.6, "arch centred on road")
		check(absf(row[4] - PI / 2.0) < 0.01, "arch yaw spans road")
	else:
		check(_road_distance(at) >= 2.1 + maxf(half.x, half.y) + 0.8,
			kind + " clear of road")
	check(row[5] >= 1.1 and row[5] <= 1.3, kind + " scale 1.1-1.3")
	if kind != "outer_watch_post_arch":
		check(absf(row[4]) <= 0.2, kind + " yaw keeps streamers +X")
	for keep in KEEP_CLEAR:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	if kind in ARCHES:
		check(row[6] < 0.0, kind + " collides on feet only")
	elif kind in LANDMARKS:
		check(row[6] > 0.0, kind + " landmark collider")
	else:
		check(row[6] == 0.0, kind + " no collider")
