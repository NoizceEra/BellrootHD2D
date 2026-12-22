extends SceneTree
## Interiors finale placement: cloudgrove_interiors_b2 (12 props,
## guild/reeve/netmender) + sunleaf_satellites (12 props,
## sunleaf_tailor/reedwatch_house/amber_seedbank + 3 rootways)
## placed exactly once across the final nine rooms, footprints
## (manifest size, yaw, scale) inside the 12x9 room and clear of
## entry corridor and entry/rest/inspect/chest/gather spots.
## Lantern rack and Chorling perch carry no collider (kit doc).
## Also builds each room through Props.build and checks nodes,
## metas, shared vertex-colour material and shadow-off. With
## these nine, interior audit reaches 83/83 uniquely dressed.
## Run: godot --headless --path . --script res://tools/interiors_finale_placement_smoke.gd
const Rooms := preload("res://scripts/interiors.gd")
const Scenery := preload("res://scripts/scenery.gd")

const KITS := [
	{
		"dir": "cloudgrove_interiors_b2",
		"props": preload("res://scripts/cloudgrove_b2_interior_props.gd"),
		"prefix": "CloudgroveB2Interior_",
		"meta": "cloudgrove_b2_interior",
		"expected": {"guild": 4, "reeve": 5, "netmender": 3},
		"no_collider": ["reeve_lantern_rack", "sky_chorling_perch_open"],
	},
	{
		"dir": "sunleaf_satellites",
		"props": preload("res://scripts/sunleaf_interior_props.gd"),
		"prefix": "SunleafInterior_",
		"meta": "sunleaf_interior",
		"expected": {
			"sunleaf_tailor": 3,
			"reedwatch_house": 3,
			"amber_seedbank": 3,
			"bramble_rootway": 1,
			"sky_rootway": 1,
			"fen_rootway": 1,
		},
		"no_collider": [],
	},
]

## Stub world for Props.build: records colliders instead of
## building real collision.
class WorldStub:
	extends Node3D
	var colliders := []
	func _collider(at: Vector3, size: Vector3) -> void:
		colliders.append([at, size])

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("INTERIORS_FINALE_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var total_rooms := 0
	for kit in KITS:
		total_rooms += _check_kit(kit)
	check(total_rooms == 9, "finale covers final 9 rooms (%d)" % total_rooms)
	check(Rooms.LIST.size() == 83, "83 enterable rooms (%d)" % Rooms.LIST.size())
	print("interiors finale placement smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_kit(kit: Dictionary) -> int:
	var f := FileAccess.open("res://art/models/%s/MANIFEST.json" % kit.dir, FileAccess.READ)
	check(f != null, kit.dir + " manifest readable")
	if f == null:
		return 0
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, kit.dir + " manifest has 12 props")
	var plan: Dictionary = kit.props.PLAN
	check(plan.size() == kit.expected.size(), kit.dir + " plan room count")
	var placed := {}
	for room in plan:
		check(Rooms.LIST.has(room), room + " is a real room")
		check(plan[room].size() == kit.expected.get(room, -1),
			"%s gets %d props" % [room, kit.expected.get(room, -1)])
		for row in plan[room]:
			_check_row(kit, room, row, sizes, placed)
		_check_build(kit, room)
	for room in kit.expected:
		check(plan.has(room), room + " in plan")
	check(placed.size() == 12, kit.dir + " all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	return plan.size()

func _check_row(kit: Dictionary, room: String, row: Array, sizes: Dictionary, placed: Dictionary) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = room
	var scene := load("res://art/models/%s/%s.glb" % [kit.dir, kind]) as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var size: Vector2 = sizes.get(kind, Vector2.ZERO) * row[4]
	if absf(sin(row[3])) > 0.5:
		size = Vector2(size.y, size.x)
	var half := size / 2.0
	check(absf(at.x) + half.x <= 6.05, "%s in %s inside x walls" % [kind, room])
	check(at.y - half.y >= -4.55 and at.y + half.y <= 4.55,
		"%s in %s inside z walls" % [kind, room])
	check(not _overlaps(at, half, Vector2(0, 2.9), Vector2(1.4, 1.6)),
		"%s in %s clear of entry corridor" % [kind, room])
	var c := Rooms.centre(room)
	for spot in [Rooms.entry_spot(room), Rooms.rest_spot(room),
			Rooms.inspect_spot(room), Rooms.chest_spot(room),
			Rooms.gather_spot(room, 0), Rooms.gather_spot(room, 1)]:
		var local := Vector2(spot.x - c.x, spot.z - c.z)
		check(not _contains(at, half, local),
			"%s in %s clear of spot %s" % [kind, room, str(local)])
	if kind in kit.no_collider:
		check(row[6] == Vector3.ZERO, kind + " has no collider")
	else:
		check(row[6] != Vector3.ZERO, kind + " has a collider")

func _check_build(kit: Dictionary, room: String) -> void:
	var world := WorldStub.new()
	root.add_child(world)
	kit.props.build(world, room, Rooms.centre(room))
	var want_colliders := 0
	for row in kit.props.PLAN[room]:
		var kind: String = row[0]
		if row[6] != Vector3.ZERO:
			want_colliders += 1
		var node := world.get_node_or_null(kit.prefix + kind) as Node3D
		check(node != null, "%s built in %s" % [kind, room])
		if node == null:
			continue
		check(node.get_meta(kit.meta + "_kind", "") == kind, kind + " kind meta")
		check(node.get_meta(kit.meta + "_room", "") == room, kind + " room meta")
		var meshes := node.find_children("*", "MeshInstance3D", true, false)
		check(not meshes.is_empty(), kind + " has meshes")
		for mesh in meshes:
			check(mesh.material_override == Scenery.vertex_material(false),
				kind + " shared vertex material")
			check(mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				kind + " shadow off")
	check(world.get_child_count() == kit.props.PLAN[room].size(),
		"%s builds exactly its props" % room)
	check(world.colliders.size() == want_colliders,
		"%s collider count want %d got %d" % [room, want_colliders, world.colliders.size()])
	world.queue_free()

func _overlaps(at: Vector2, half: Vector2, other: Vector2, other_half: Vector2) -> bool:
	return absf(at.x - other.x) < half.x + other_half.x \
		and absf(at.y - other.y) < half.y + other_half.y

func _contains(at: Vector2, half: Vector2, point: Vector2) -> bool:
	return absf(point.x - at.x) <= half.x and absf(point.y - at.y) <= half.y
