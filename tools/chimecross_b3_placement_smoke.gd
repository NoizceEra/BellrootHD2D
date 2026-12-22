extends SceneTree
## Chimecross b3 placement: all 12 props placed exactly
## once, 2 per owl/sky room, footprints (manifest size, yaw, scale)
## inside the 12x9 room and clear of entry corridor and
## entry/rest/inspect/chest/gather/counter/resident spots. Also builds each
## room through Props.build and checks the nodes, metas, shared
## vertex-colour material and shadow-off.
## Run: godot --headless --path . --script res://tools/chimecross_b3_placement_smoke.gd
const Props := preload("res://scripts/chimecross_b3_interior_props.gd")
const Rooms := preload("res://scripts/interiors.gd")
const Scenery := preload("res://scripts/scenery.gd")

## Expected prop count per room.
const EXPECTED := {
	"inn": 2,
	"store": 2,
	"smithy": 2,
	"brewery": 2,
	"mill": 2,
	"bellkeeper_cottage": 2,
}
## Existing footprints per room (centre, half-size): kind
## furnishings, chimecross_interiors/b2, thin-room and wardrobe
## props and north-wall shelves must stay clear. Bellkeeper
## north wall (z < -2.2 band centre) is player furnishing:
## no b3 prop may enter it (asserted via BESPOKE row).
const BESPOKE := {
	"inn": [[Vector2(-4.9, -3.0), Vector2(0.55, 1.0)], [Vector2(-3.4, -3.0), Vector2(0.55, 1.0)], [Vector2(-1.9, -3.0), Vector2(0.55, 1.0)], [Vector2(2.6, 1.2), Vector2(0.8, 0.5)], [Vector2(4.55, -3.85), Vector2(1.35, 0.55)], [Vector2(0.25, -3.9), Vector2(0.9, 0.45)], [Vector2(5.6, 0.2), Vector2(0.4, 1.0)], [Vector2(-3.9, 2.0), Vector2(1.5, 0.95)], [Vector2(-5.1, -0.6), Vector2(0.75, 0.9)], [Vector2(5.1, 2.9), Vector2(0.75, 0.9)], [Vector2(-3.4, 3.7), Vector2(0.81, 0.38)], [Vector2(5.15, -1.85), Vector2(0.46, 0.79)], [Vector2(2.0, -3.15), Vector2(0.83, 0.73)], [Vector2(-1.8, -4.2), Vector2(0.65, 0.225)], [Vector2(1.8, -4.2), Vector2(0.65, 0.225)]],
	"store": [[Vector2(1.6, -1.4), Vector2(1.7, 0.4)], [Vector2(-4.8, -3.2), Vector2(0.38, 0.38)], [Vector2(-4.0, -3.4), Vector2(0.38, 0.38)], [Vector2(4.9, -3.2), Vector2(0.38, 0.38)], [Vector2(4.9, 1.8), Vector2(0.38, 0.38)], [Vector2(-1.9, -3.85), Vector2(1.4, 0.6)], [Vector2(-5.1, 0.6), Vector2(0.7, 0.85)], [Vector2(5.1, -0.7), Vector2(0.75, 0.85)], [Vector2(-5.35, 2.9), Vector2(0.35, 1.2)], [Vector2(5.1, 3.15), Vector2(0.8, 0.8)], [Vector2(-3.2, 3.7), Vector2(0.77, 0.6)], [Vector2(3.2, 3.7), Vector2(0.77, 0.45)], [Vector2(2.7, -3.35), Vector2(0.74, 0.36)], [Vector2(-1.8, -4.2), Vector2(0.65, 0.225)], [Vector2(1.8, -4.2), Vector2(0.65, 0.225)]],
	"smithy": [[Vector2(-3.8, -3.2), Vector2(1.1, 0.7)], [Vector2(-1.2, -1.2), Vector2(0.5, 0.23)], [Vector2(3.6, -1.6), Vector2(0.8, 0.5)], [Vector2(0.2, -3.85), Vector2(1.0, 0.55)], [Vector2(5.15, 0.9), Vector2(0.6, 1.0)], [Vector2(-4.95, 1.6), Vector2(0.75, 1.05)], [Vector2(-1.8, -4.2), Vector2(0.65, 0.225)], [Vector2(1.8, -4.2), Vector2(0.65, 0.225)]],
	"brewery": [[Vector2(-3.8, -3.0), Vector2(0.75, 0.75)], [Vector2(-1.9, -3.0), Vector2(0.75, 0.75)], [Vector2(5.1, -1.6), Vector2(0.5, 0.5)], [Vector2(5.1, 0.2), Vector2(0.5, 0.5)], [Vector2(5.1, 2.0), Vector2(0.5, 0.5)], [Vector2(1.8, -3.95), Vector2(0.9, 0.4)], [Vector2(-5.1, 0.4), Vector2(0.75, 0.9)], [Vector2(-5.1, 2.9), Vector2(0.75, 0.85)], [Vector2(-3.3, 3.95), Vector2(1.0, 0.5)], [Vector2(3.9, 3.45), Vector2(0.85, 0.85)], [Vector2(3.6, 0.6), Vector2(0.74, 0.53)], [Vector2(-3.45, 1.2), Vector2(0.7, 0.62)], [Vector2(4.25, -3.35), Vector2(0.77, 0.45)], [Vector2(-1.8, -4.2), Vector2(0.65, 0.225)], [Vector2(1.8, -4.2), Vector2(0.65, 0.225)]],
	"mill": [[Vector2(-3.4, -2.2), Vector2(1.2, 1.2)], [Vector2(4.2, -3.1), Vector2(0.7, 0.5)], [Vector2(4.4, -0.2), Vector2(0.95, 1.45)], [Vector2(-5.1, 0.9), Vector2(0.75, 0.9)], [Vector2(5.1, 2.9), Vector2(0.75, 0.9)], [Vector2(-4.1, 3.35), Vector2(1.3, 0.9)], [Vector2(-5.2, -0.8), Vector2(0.75, 0.8)], [Vector2(3.4, 1.85), Vector2(0.77, 0.47)], [Vector2(2.9, 3.7), Vector2(0.79, 0.66)], [Vector2(0.4, -3.25), Vector2(0.72, 0.51)], [Vector2(-1.8, -4.2), Vector2(0.65, 0.225)], [Vector2(1.8, -4.2), Vector2(0.65, 0.225)]],
	"bellkeeper_cottage": [[Vector2(-4.6, -3.0), Vector2(0.55, 1.0)], [Vector2(2.8, -1.2), Vector2(0.8, 0.5)], [Vector2(-4.6, 3.4), Vector2(0.9, 0.5)], [Vector2(-2.5, 3.2), Vector2(0.85, 0.85)], [Vector2(3.0, 3.3), Vector2(1.25, 0.7)], [Vector2(-5.15, -1.2), Vector2(0.45, 1.05)], [Vector2(5.15, 3.5), Vector2(0.8, 0.85)], [Vector2(0, -3.4), Vector2(3.4, 1.1)], [Vector2(-1.8, -4.2), Vector2(0.65, 0.225)], [Vector2(1.8, -4.2), Vector2(0.65, 0.225)]],
}
const EXTRA_SPOTS := {}
const NO_COLLIDER := []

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
		push_error("CHIMECROSS_B3_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open("res://art/models/chimecross_interiors_b3/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	var total_bytes := 0
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
		total_bytes += int(p.bytes)
		check(int(p.bytes) <= 45000, p.id + " GLB byte budget")
		check(int(p.tris) <= 1500, p.id + " GLB tri budget")
	check(total_bytes / 12 <= 30000, "kit avg byte budget")
	check(sizes.size() == 12, "manifest has 12 props")
	check(Props.PLAN.size() == 6, "plan covers 6 chimecross rooms")
	var placed := {}
	for room in Props.PLAN:
		check(Rooms.LIST.has(room), room + " is a real room")
		check(EXPECTED.has(room), room + " is an expected room")
		check(Props.PLAN[room].size() == EXPECTED.get(room, -1),
			"%s gets %d props" % [room, EXPECTED.get(room, -1)])
		for row in Props.PLAN[room]:
			_check_row(room, row, sizes, placed)
		_check_build(room)
	for room in EXPECTED:
		check(Props.PLAN.has(room), room + " in plan")
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("chimecross b3 placement smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(room: String, row: Array, sizes: Dictionary, placed: Dictionary) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = room
	var scene := load("res://art/models/chimecross_interiors_b3/%s.glb" % kind) as PackedScene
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
			Rooms.gather_spot(room, 0), Rooms.gather_spot(room, 1),
			Rooms.counter_spot(room)]:
		var local := Vector2(spot.x - c.x, spot.z - c.z)
		check(not _contains(at, half, local),
			"%s in %s clear of spot %s" % [kind, room, str(local)])
	for extra in EXTRA_SPOTS.get(room, []):
		check(not _contains(at, half, extra),
			"%s in %s clear of extra spot %s" % [kind, room, str(extra)])
	for b in BESPOKE.get(room, []):
		check(not _overlaps(at, half, b[0], b[1]),
			"%s in %s clear of existing bespoke prop" % [kind, room])
	if kind in NO_COLLIDER:
		check(row[6] == Vector3.ZERO, kind + " has no collider")
	else:
		check(row[6] != Vector3.ZERO, kind + " has a collider")

func _check_build(room: String) -> void:
	var world := WorldStub.new()
	root.add_child(world)
	Props.build(world, room, Rooms.centre(room))
	var want_colliders := 0
	for row in Props.PLAN[room]:
		var kind: String = row[0]
		if row[6] != Vector3.ZERO:
			want_colliders += 1
		var node := world.get_node_or_null("ChimecrossB3_" + kind) as Node3D
		check(node != null, "%s built in %s" % [kind, room])
		if node == null:
			continue
		check(node.get_meta("chimecross_b3_kind", "") == kind,
			kind + " kind meta")
		check(node.get_meta("chimecross_b3_room", "") == room,
			kind + " room meta")
		var meshes := node.find_children("*", "MeshInstance3D", true, false)
		check(not meshes.is_empty(), kind + " has meshes")
		for mesh in meshes:
			check(mesh.material_override == Scenery.vertex_material(false),
				kind + " shared vertex material")
			check(mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				kind + " shadow off")
	check(world.get_child_count() == Props.PLAN[room].size(),
		"%s builds exactly its props" % room)
	check(world.colliders.size() == want_colliders,
		"%s collider count want %d got %d" % [room, want_colliders, world.colliders.size()])
	world.queue_free()

func _overlaps(at: Vector2, half: Vector2, other: Vector2, other_half: Vector2) -> bool:
	return absf(at.x - other.x) < half.x + other_half.x \
		and absf(at.y - other.y) < half.y + other_half.y

func _contains(at: Vector2, half: Vector2, point: Vector2) -> bool:
	return absf(point.x - at.x) <= half.x and absf(point.y - at.y) <= half.y
