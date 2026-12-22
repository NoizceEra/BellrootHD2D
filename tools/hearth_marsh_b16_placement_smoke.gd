extends SceneTree
## Hearth/marsh b16 placement: all 12 props placed
## exactly once, 6 each in lebellia_hearth/lodge_marsh on
## inner-flank, SE-pocket, side-gap and north-gap
## segments, footprints (manifest size, yaw, scale)
## inside the 12x9 room and clear of beds, hospitality
## table/benches/patrons, counter/keeper, innkeeper host,
## record stand, fireplace, thin PLAN+PLAN2 rows, entry
## corridor and entry/rest/inspect/chest/gather/counter
## spots, and of each other. Also builds each room
## through Props.build (live spawn: nodes, metas, shared
## vertex-colour material, shadow-off, colliders) and
## source-locks the Interiors._room hook line so the kit
## cannot silently stop spawning.
## Run: godot --headless --path . --script res://tools/hearth_marsh_b16_placement_smoke.gd
const Props := preload("res://scripts/hearth_marsh_b16_interior_props.gd")
const Rooms := preload("res://scripts/interiors.gd")
const Scenery := preload("res://scripts/scenery.gd")

## Expected prop count per room.
const EXPECTED := {
	"lebellia_hearth": 6,
	"lodge_marsh": 6,
}
## Existing footprints per room (centre, half-size):
## beds, hospitality table/benches, record stand,
## fireplace/logs, flowers/ferns/lanterns, counter,
## chest prop, reed cluster, thin PLAN+PLAN2 rows.
const BESPOKE := {
	"lebellia_hearth": [[Vector2(-4.9, -3.0), Vector2(0.55, 1.0)], [Vector2(-3.4, -3.0), Vector2(0.55, 1.0)], [Vector2(-1.9, -3.0), Vector2(0.55, 1.0)], [Vector2(-3.0, 3.7), Vector2(0.85, 0.625)], [Vector2(3.0, 3.7), Vector2(0.9, 0.55)], [Vector2(1.6, -3.85), Vector2(0.925, 0.575)], [Vector2(5.15, 1.2), Vector2(0.55, 0.9)], [Vector2(5.15, -1.7), Vector2(0.45, 0.95)], [Vector2(-5.15, -1.55), Vector2(0.55, 0.9)], [Vector2(-3.6, -3.85), Vector2(0.725, 0.625)], [Vector2(5.15, 2.7), Vector2(0.45, 0.95)], [Vector2(2.6, 1.2), Vector2(0.8, 0.5)], [Vector2(2.6, 0.36), Vector2(0.625, 0.17)], [Vector2(2.6, 2.02), Vector2(0.625, 0.17)], [Vector2(0, -2.0), Vector2(0.55, 0.45)], [Vector2(4.65, -3.52), Vector2(0.85, 0.625)], [Vector2(3.4, -3.25), Vector2(0.35, 0.35)], [Vector2(-5.12, 0.9), Vector2(0.3, 0.3)], [Vector2(-5.25, 2.6), Vector2(0.3, 0.3)], [Vector2(5.25, 2.6), Vector2(0.3, 0.3)], [Vector2(-5.25, -0.2), Vector2(0.25, 0.25)], [Vector2(5.25, -0.2), Vector2(0.25, 0.25)]],
	"lodge_marsh": [[Vector2(-4.9, -3.0), Vector2(0.55, 1.0)], [Vector2(-5.15, 0.9), Vector2(0.6, 1.3)], [Vector2(5.05, -0.4), Vector2(0.85, 1.15)], [Vector2(-3.5, 3.55), Vector2(0.95, 0.6)], [Vector2(3.5, 3.55), Vector2(0.95, 0.55)], [Vector2(-3.6, -3.8), Vector2(0.625, 0.375)], [Vector2(3.6, -3.8), Vector2(0.65, 0.425)], [Vector2(-5.15, 2.85), Vector2(0.6, 0.9)], [Vector2(5.15, 2.85), Vector2(0.65, 0.9)], [Vector2(-5.15, -1.15), Vector2(0.35, 0.825)], [Vector2(5.15, -2.15), Vector2(0.425, 0.625)], [Vector2(0, -2.22), Vector2(1.16, 0.25)], [Vector2(2.6, 1.2), Vector2(0.8, 0.5)], [Vector2(4.4, -3.4), Vector2(0.45, 0.3)], [Vector2(-2.36, -3.43), Vector2(0.35, 0.15)]],
}
const EXTRA_SPOTS := {"lebellia_hearth": [Vector2(-3.9, 2.2), Vector2(1.42, 1.2), Vector2(3.78, 1.2)], "lodge_marsh": [Vector2(0, -3.2), Vector2(1.42, 1.2), Vector2(3.78, 1.2)]}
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
		push_error("HEARTH_MARSH_B16_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open("res://art/models/hearth_marsh_interiors_b16/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	var total_bytes := 0
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
		total_bytes += int(p.bytes)
		check(int(p.bytes) <= 40000, p.id + " GLB byte budget")
		check(int(p.tris) <= 1500, p.id + " GLB tri budget")
	check(total_bytes / 12 <= 28000, "kit avg byte budget")
	check(sizes.size() == 12, "manifest has 12 props")
	check(Props.PLAN.size() == 2, "plan covers 2 keeper rooms")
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
	var hook := FileAccess.get_file_as_string("res://scripts/interiors.gd")
	check(hook.contains('load(\"res://scripts/hearth_marsh_b16_interior_props.gd\").build(world,id,c)'),
		"interiors hook line present (live spawn wiring)")
	for room in Props.PLAN:
		var rows: Array = Props.PLAN[room]
		for i in rows.size():
			for j in range(i + 1, rows.size()):
				var a: Array = rows[i]
				var b: Array = rows[j]
				var ha := _half(a, sizes)
				var hb := _half(b, sizes)
				check(not _overlaps(Vector2(a[1], a[2]), ha, Vector2(b[1], b[2]), hb),
					"%s clear of sibling %s in %s" % [a[0], b[0], room])
	_finish()

func _finish() -> void:
	print("hearth marsh b16 placement smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(room: String, row: Array, sizes: Dictionary, placed: Dictionary) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = room
	var scene := load("res://art/models/hearth_marsh_interiors_b16/%s.glb" % kind) as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half := _half(row, sizes)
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
		var node := world.get_node_or_null("HearthMarshB16_" + kind) as Node3D
		check(node != null, "%s built in %s" % [kind, room])
		if node == null:
			continue
		check(node.get_meta("hearth_marsh_b16_kind", "") == kind,
			kind + " kind meta")
		check(node.get_meta("hearth_marsh_b16_room", "") == room,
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

func _half(row: Array, sizes: Dictionary) -> Vector2:
	var size: Vector2 = sizes.get(row[0], Vector2.ZERO) * row[4]
	if absf(sin(row[3])) > 0.5:
		size = Vector2(size.y, size.x)
	return size / 2.0

func _overlaps(at: Vector2, half: Vector2, other: Vector2, other_half: Vector2) -> bool:
	return absf(at.x - other.x) < half.x + other_half.x \
		and absf(at.y - other.y) < half.y + other_half.y

func _contains(at: Vector2, half: Vector2, point: Vector2) -> bool:
	return absf(point.x - at.x) <= half.x and absf(point.y - at.y) <= half.y
