extends SceneTree
## Open Sky Bridge kit placement: all 12 props placed exactly once
## in Great Plains (local x +-44, z +-28) via story_kit_props
## PLAINS_PLANS["great_plains"] as Chapter V finale bridge-defence
## dressing at the east bridgehead (wide deck + answering pylon +
## rail lantern post + dawn beacon along the north skyline,
## horizon other-trees + floating islet north-edge background,
## three ally standards + open Chorling perch + planter barricade
## + bell-defence chime frame on the south-east muster green),
## footprints (manifest size, scale) inside the region and clear
## of the winding road polyline (4.2 m wide), east gate, bridge
## defence prompt, NPC spots, market stalls, hills and existing
## bridgehead props. Colliders on landmarks only (pylon,
## standards, planter, chime frame, beacon); deck walk-over,
## horizon/islet/perch/rail post no collider. Dressed nodes use
## the shared vertex-colour shader material, shadow off, 58 m
## cull (story_kit_props._dress).
## Run: godot --headless --path . --script res://tools/open_sky_bridge_placement_smoke.gd
const Props := preload("res://scripts/underroot/story_kit_props.gd")

## Road centreline (great_plains_region.gd), local coords.
const ROAD := [Vector2(-43, 0), Vector2(-32, 1.5), Vector2(-22, 5),
	Vector2(-10, 3), Vector2(1, -3.5), Vector2(13, 1.5), Vector2(24, -3),
	Vector2(33, -1), Vector2(43, 0)]
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(39, 0), 3.2], # east gate to Windgrass
	[Vector2(38, -16), 3.4], # bridge defence prompt
	[Vector2(28, -6), 2.6], # Sable fox keeper
	[Vector2(28, 1), 2.6], # milestone + lantern
	[Vector2(34, 14), 2.6], # lantern keeper resident
	[Vector2(20, 16), 2.6], # fox trail worker resident
	[Vector2(20, -14), 2.6], # watch messenger resident
	[Vector2(9, -18), 2.6], # signal archivist resident
	[Vector2(17, -8), 2.6], # owl mapkeeper
	[Vector2(20, -17), 3.4], # market stall east
	[Vector2(12, -10), 4.6], # route archive room
	[Vector2(21, -10), 3.2], # existing outer watch post
	[Vector2(33, -14), 3.0], # outerwatch bridge segment arch
	[Vector2(28.5, -13.5), 3.0], # outerwatch bridge rail pylon
	[Vector2(40, -12), 3.2], # outerwatch horizon other-tree
	[Vector2(34, 7), 2.6], # windgrass tuft cluster
	[Vector2(17.6, -18), 3.2], # north hill centre
	[Vector2(35.8, -18), 3.2], # north-east hill centre
	[Vector2(26.7, 18), 3.2], # south hill centre
	[Vector2(35.8, 18), 3.2], # south-east hill centre
]
const LANDMARKS := ["bridge_pylon_answering_lantern",
	"ally_standard_quiet_chorus", "ally_standard_hollow_hand",
	"ally_standard_court_listeners", "planter_barricade",
	"bell_defence_chime_frame", "dawn_light_beacon"]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("OPEN_SKY_BRIDGE_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/open_sky_bridge/MANIFEST.json",
		FileAccess.READ)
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
		if row[0] != "open_sky_bridge":
			continue
		_check_row(row, sizes, placed)
		spots.append([row[1], Vector2(row[2], row[3])])
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			check(spots[i][1].distance_to(spots[j][1]) >= 3.4,
				"%s spaced from %s" % [spots[i][0], spots[j][0]])
	# Dressing actually instantiates: 12 kit nodes under the host,
	# shared material, shadow off, 58 m cull, landmark colliders.
	var parent := Node3D.new()
	root.add_child(parent)
	Props.dress_plains(parent, "great_plains", false)
	var host := parent.get_node_or_null("GreatPlainsStoryProps")
	check(host != null, "dress_plains host built")
	if host != null:
		var kit_nodes := 0
		for child in host.get_children():
			if child is MeshInstance3D and \
					str(child.get_meta("story_kit_kind", "")) in sizes:
				kit_nodes += 1
				check(child.material_override != null,
					child.name + " shared vertex-colour material")
				check(child.cast_shadow == \
					GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
					child.name + " shadow off")
				check(absf(child.visibility_range_end - 58.0) < 0.01,
					child.name + " 58m cull")
		check(kit_nodes == 12, "12 kit nodes dressed (%d)" % kit_nodes)
	_finish()

func _finish() -> void:
	print("open sky bridge placement smoke: %d checks, failures: %d"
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
	var scene := load("res://art/models/open_sky_bridge/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[2], row[3])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[5] / 2.0
	check(at.x - half.x >= -44.0 and at.x + half.x <= 44.0,
		kind + " inside x bounds")
	check(at.y - half.y >= -28.0 and at.y + half.y <= 28.0,
		kind + " inside z bounds")
	# Clear of the road (half-width 2.1 + footprint + margin);
	# the deck sits on the north skyline, not over the road.
	check(_road_distance(at) >= 2.1 + maxf(half.x, half.y) + 0.8,
		"%s clear of road (%.2f)" % [kind, _road_distance(at)])
	check(row[5] >= 1.1 and row[5] <= 1.3, kind + " scale 1.1-1.3")
	check(absf(row[4]) <= 0.2, kind + " yaw near camera-facing")
	for keep in KEEP_CLEAR:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	if kind in LANDMARKS:
		check(row[6] > 0.0, kind + " landmark collider")
	else:
		check(row[6] == 0.0, kind + " walk-over / no collider")
