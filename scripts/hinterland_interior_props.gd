extends RefCounted
## Hinterland interiors kit batch 1 (art/models/hinterland_interiors,
## docs/HINTERLAND_INTERIORS_KIT.md) placed inside the real thin
## hinterland rooms, two resident-trade props each: Alder seed tally
## board + keeper tool wall (bramble_cabin), Pippa seed sorting table
## + petal planters (clover_pavilion), Sedge calendar ring + offering
## shelf (oldroot_shrine), Nerin loom frame + tide thread rack
## (moonreed_hut), Tallow tablet shelf + listening shells
## (shellsong_vault), Mallow guestbook stand + host tea shelf
## (tideglass_lodge). Local coords: room is 12x9, x -6..6, z -4.5
## north wall .. 4.5 entry. Greenhouse beds / archive shelves already
## line the side walls, so clover/oldroot/shellsong props take the
## north wall (and east-south for the archive pair); home/atelier
## props take west/east walls. Entry corridor (x -1.4..1.4,
## z 1.3..4.5), entry/rest/inspect/chest/gather spots, resident spot
## (-3.55,2.65) and rootway floor grate (3,2.15) all stay clear.
## Built from Interiors._room, so props stream with their room:
## 2 draw calls per room, none outdoors. Shared vertex-colour
## material, shadow off, no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"bramble_cabin": [
		["bramble_seed_tally_board", -5.15, 0.9, PI / 2.0, 1.0, 0.0, Vector3(1.2, 1, 2.6)],
		["bramble_keeper_tool_wall", 5.05, -0.2, -PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 2.7)],
	],
	"clover_pavilion": [
		["clover_seed_sorting_table", -2.8, -3.65, 0.0, 1.0, 0.0, Vector3(2.3, 1, 1.6)],
		["clover_petal_planters", 2.8, -3.7, 0.0, 1.0, 0.0, Vector3(2.5, 1, 1.3)],
	],
	"oldroot_shrine": [
		["oldroot_calendar_ring", -2.7, -3.65, 0.0, 1.0, 0.0, Vector3(2.6, 1, 1.5)],
		["oldroot_offering_shelf", 5.1, 3.0, -PI / 2.0, 1.0, 0.0, Vector3(1.4, 1, 2.1)],
	],
	"moonreed_hut": [
		["moonreed_loom_frame", -5.15, 0.3, PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 2.7)],
		["moonreed_tide_thread_rack", 5.05, 0.5, -PI / 2.0, 1.0, 0.0, Vector3(1.4, 1, 2.3)],
	],
	"shellsong_vault": [
		["shellsong_tablet_shelf", -2.7, -3.6, 0.0, 1.0, 0.0, Vector3(2.1, 1, 1.7)],
		["shellsong_listening_shells", 5.05, 2.9, -PI / 2.0, 1.0, 0.0, Vector3(1.6, 1, 2.2)],
	],
	"tideglass_lodge": [
		["tideglass_host_tea_shelf", -5.15, 0.9, PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 2.5)],
		["tideglass_guestbook_stand", 5.05, 0.2, -PI / 2.0, 1.0, 0.0, Vector3(1.6, 1, 2.2)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/hinterland_interiors/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "HinterlandInterior_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("hinterland_interior_kind", row[0])
		node.set_meta("hinterland_interior_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
