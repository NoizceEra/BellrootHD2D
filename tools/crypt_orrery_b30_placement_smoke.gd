extends SceneTree
## Crypt/orrery b30 placement: all 12 props placed
## exactly once, 6 each in starweft_crypt and
## starweft_orrery (inner-flank x +-2.6,
## z -0.7/0.35/1.95 both rooms); wall/north/south
## gaps left free for the placement lane. Footprints
## (manifest size, yaw, scale) inside the 12x9 room
## and clear of thin PLAN/PLAN2/PLAN3 rows, bark
## pillars/shelves/centrepiece, foe spawns
## (+-2.6,-1.6), cache (0,-3), exits, gather spots,
## entry corridor and entry/rest/inspect/chest/
## gather/counter spots, and of each other. Also
## builds each room through Props.build (live spawn:
## nodes, metas, shared vertex-colour material,
## shadow-off, colliders) and source-locks the
## Interiors._room bark-branch hook line (bark rooms
## return before the shared hook list).
## Run: godot --headless --path . --script res://tools/crypt_orrery_b30_placement_smoke.gd
const Props := preload("res://scripts/crypt_orrery_b30_interior_props.gd")
const Rooms := preload("res://scripts/interiors.gd")
const Scenery := preload("res://scripts/scenery.gd")

const EXPECTED := {
	"starweft_crypt": 6,
	"starweft_orrery": 6,
}
## Existing footprints per room (centre, half-size):
## thin south row (+-2.45/+-5.2, 3.85), thin north
## row (+-2.95,-3.85), orrery thin side walls
## (+-5.25,0.1), crypt bark pillars (+-4.75,
## -3.3/-0.3/2.1), orrery archive shelves (+-4.4,
## -3.2/-1.8/2.0) and orrery centrepiece (0,-1.4).
const BESPOKE := {
	"starweft_crypt": [[Vector2(-2.45, 3.85), Vector2(0.8, 0.6)], [Vector2(2.45, 3.85), Vector2(0.75, 0.55)], [Vector2(-5.2, 3.85), Vector2(0.58, 0.35)], [Vector2(5.2, 3.85), Vector2(0.58, 0.43)], [Vector2(-2.95, -3.85), Vector2(0.73, 0.7)], [Vector2(2.95, -3.85), Vector2(0.7, 0.55)], [Vector2(-4.75, -3.3), Vector2(0.43, 0.43)], [Vector2(4.75, -3.3), Vector2(0.43, 0.43)], [Vector2(-4.75, -0.3), Vector2(0.43, 0.43)], [Vector2(4.75, -0.3), Vector2(0.43, 0.43)], [Vector2(-4.75, 2.1), Vector2(0.43, 0.43)], [Vector2(4.75, 2.1), Vector2(0.43, 0.43)]],
	"starweft_orrery": [[Vector2(-2.45, 3.85), Vector2(0.8, 0.55)], [Vector2(2.45, 3.85), Vector2(0.8, 0.6)], [Vector2(-5.2, 3.85), Vector2(0.6, 0.45)], [Vector2(5.2, 3.85), Vector2(0.6, 0.45)], [Vector2(-2.95, -3.85), Vector2(0.6, 0.45)], [Vector2(2.95, -3.85), Vector2(0.6, 0.45)], [Vector2(-5.25, 0.1), Vector2(0.48, 0.63)], [Vector2(5.25, 0.1), Vector2(0.45, 0.63)], [Vector2(-4.4, -3.2), Vector2(0.4, 0.23)], [Vector2(4.4, -3.2), Vector2(0.4, 0.23)], [Vector2(-4.4, -1.8), Vector2(0.4, 0.23)], [Vector2(4.4, -1.8), Vector2(0.4, 0.23)], [Vector2(-4.4, 2.0), Vector2(0.4, 0.23)], [Vector2(4.4, 2.0), Vector2(0.4, 0.23)], [Vector2(0, -1.4), Vector2(0.57, 0.57)]],
}
const EXTRA_SPOTS := {"starweft_crypt": [Vector2(-2.6, -1.6), Vector2(2.6, -1.6), Vector2(0, -3.0), Vector2(-3.7, 2.8), Vector2(3.7, 2.8), Vector2(-4.65, 0), Vector2(4.65, 0), Vector2(-1.85, 1.0), Vector2(1.85, 1.0)], "starweft_orrery": [Vector2(-2.6, -1.6), Vector2(2.6, -1.6), Vector2(0, -3.0), Vector2(-3.7, 2.8), Vector2(3.7, 2.8), Vector2(-4.65, 0), Vector2(4.65, 0), Vector2(-1.85, 1.0), Vector2(1.85, 1.0)]}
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
		push_error("CRYPT_ORRERY_B30_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open("res://art/models/crypt_orrery_interiors_b30/MANIFEST.json", FileAccess.READ)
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
	check(hook.contains('preload(\"res://scripts/crypt_orrery_b30_interior_props.gd\").build(world,id,c)'),
		"interiors bark-branch hook line present (live spawn wiring)")
	var bark_at := hook.find("if Bark.ROOMS.has(id):")
	var thin_at := hook.find('thin_room_interior_props.gd").build(world,id,c)', bark_at)
	var b30_at := hook.find('crypt_orrery_b30_interior_props.gd").build(world,id,c)', bark_at)
	var return_at := hook.find("\t\treturn", bark_at)
	check(bark_at >= 0 and thin_at > bark_at and b30_at > thin_at and return_at > b30_at,
		"b30 hook inside bark branch after thin props, before return")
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
	print("crypt orrery b30 placement smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(room: String, row: Array, sizes: Dictionary, placed: Dictionary) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = room
	var scene := load("res://art/models/crypt_orrery_interiors_b30/%s.glb" % kind) as PackedScene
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
		var node := world.get_node_or_null("CryptOrreryB30_" + kind) as Node3D
		check(node != null, "%s built in %s" % [kind, room])
		if node == null:
			continue
		check(node.get_meta("crypt_orrery_b30_kind", "") == kind,
			kind + " kind meta")
		check(node.get_meta("crypt_orrery_b30_room", "") == room,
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
