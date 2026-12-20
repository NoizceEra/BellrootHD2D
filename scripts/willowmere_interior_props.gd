extends RefCounted
## Willowmere interiors kit (art/models/willowmere_interiors,
## docs/WILLOWMERE_INTERIORS_KIT.md) placed inside the real rooms:
## Reedmarket Rest gets its woven-reed trade counter on the east
## wall and the marsh trade scale on the west; the Willow Archive
## a shell-tablet shelf east and a lily lantern stand SW; the
## Reedsmith Cottage a marsh tea hearth SE over a woven reed rug
## set SW; Heron House a heron-feather screen east and a shell
## chime curtain west; the Quay Keeper's Hut the quay ledger desk
## SE and a turtle-shell bed nook SW; the Sedgewater Seed Kiosk
## its pigeonhole seed cabinet east and reed basket stack SE.
## Turtle reed/shell/marsh identity, distinct from Chimecross.
## Local coords: room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. Existing north-band furnishings (row/quay bed-loom/
## hearth/oars tables, sedge counter/shelf), entry corridor
## (x -1.4..1.4, z 1.3..4.5), rest/inspect/chest spots and the
## reedmarket/sedge counter spots all stay clear; colliders on
## large furniture only (rug set and chime curtain none). Built
## from Interiors._room, so props stream with their room
## (room_stream keeps <=2 rooms live): 2 draw calls per room,
## none outdoors. Shared vertex-colour material, shadow off,
## no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"willow_reedmarket": [
		["reed_woven_counter", 5.2, -0.6, -PI / 2.0, 1.0, 0.0, Vector3(1.1, 1, 2.7)],
		["marsh_trade_scale", -5.2, 0.6, PI / 2.0, 1.0, 0.0, Vector3(1.1, 1, 2.4)],
	],
	"willow_archive": [
		["shell_tablet_shelf", 5.55, -1.6, -PI / 2.0, 1.0, 0.0, Vector3(0.8, 1, 2.6)],
		["lily_lantern_stand", -4.9, 2.9, 0.0, 1.0, 0.0, Vector3.ZERO],
	],
	"willow_row_reed": [
		["marsh_tea_hearth", 4.3, 2.6, 0.0, 1.0, 0.0, Vector3(2.6, 1, 1.5)],
		["woven_reed_rug_set", -3.9, 2.7, 0.0, 1.0, 0.0, Vector3.ZERO],
	],
	"willow_row_heron": [
		["heron_feather_screen", 5.3, 0.4, -PI / 2.0, 1.0, 0.0, Vector3(1.2, 1, 3.1)],
		["shell_chime_curtain", -5.55, 0.9, PI / 2.0, 1.0, 0.0, Vector3.ZERO],
	],
	"willow_quay_hut": [
		["quay_ledger_desk", 4.2, 2.7, 0.0, 1.0, 0.0, Vector3(2.5, 1, 1.6)],
		["turtle_shell_bed_nook", -4.2, 2.8, 0.0, 1.0, 0.0, Vector3(2.5, 1, 1.6)],
	],
	"willow_sedge_kiosk": [
		["sedge_seed_cabinet", 5.5, -0.8, -PI / 2.0, 1.0, 0.0, Vector3(0.9, 1, 2.9)],
		["reed_basket_stack", 4.4, 2.7, 0.0, 1.0, 0.0, Vector3(2.1, 1, 1.3)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/willowmere_interiors/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "WillowmereInterior_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("willowmere_interior_kind", row[0])
		node.set_meta("willowmere_interior_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
