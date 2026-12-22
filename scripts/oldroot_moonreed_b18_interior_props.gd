extends RefCounted
## Oldroot/moonreed interiors batch 18 kit
## (art/models/oldroot_moonreed_interiors_b18,
## docs/OLDROOT_MOONREED_INTERIORS_B18_KIT.md) placed
## inside oldroot_shrine (Oldroot Wayside Shrine, Burdock
## the wayside keeper, 8 PLAN GLBs) and moonreed_hut
## (Moonreed Reedweaver's Hut, Nerin the reedweaver,
## 8 PLAN GLBs), next two of the hinterland four queued
## by b17 #732, six keeper-trade props each, distinct
## from existing bespoke and code furniture: Burdock
## twin-root bell arch, departure/reunion token board
## (one token taken), mist offering bowls, pilgrim staff
## rack, pebblebeak nest shelf and wayside ledger stand
## (two blank accounts); Nerin tide-door sample frame
## (mark kept high), two-dates weaving bench,
## wickthread dye crocks, moonreed tie bundle stand,
## siltwhisk reed perch and crescent reed screen. Local
## coords: room is 12x9, x -6..6, z -4.5 north wall ..
## 4.5 entry. Oldroot: inner flanks (-2.7,-1.9 /
## 2.7,-1.75 clear of the globe / -2.7,1.7), west side
## gap (-5.3,0.2 between archive shelves), east side gap
## (5.35,1.55 between shelf and offering shelf), north
## gap (1.75,-3.9 between picture book and globe).
## Moonreed: inner flanks (+-2.45,-1.9 clear of atelier
## tables / -2.7,1.7), SE pocket (2.1,1.55 clear of the
## rootway grate), west side gap (-5.3,-2.2 between reed
## baskets and loom), north gap (0,-3.9 between basket
## stack and bundle sorter). Clear of archive shelves/
## globe, atelier tables, resident spot, rootway grate,
## inspect pedestal, thin PLAN+PLAN2 rows, entry
## corridor and entry/rest/inspect/chest/gather/counter
## spots. Built from Interiors._room, so props stream
## with their room and bake into the room surface via
## room-props join (#654): no net new draws, none
## outdoors. Shared vertex-colour material, shadow off,
## no new lights (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"oldroot_shrine": [
		["oldroot_twin_root_bell_arch", -2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["oldroot_departure_reunion_tokens", 2.7, -1.75, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["oldroot_mist_offering_bowls", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["oldroot_pilgrim_staff_rack", -5.3, 0.2, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["oldroot_pebblebeak_nest_shelf", 5.35, 1.55, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["oldroot_wayside_ledger_stand", 1.75, -3.9, 0.0, 0.6, 0.0, Vector3(0.8, 1, 0.65)],
	],
	"moonreed_hut": [
		["moonreed_tide_door_sample_frame", -2.45, -1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["moonreed_two_dates_weaving_bench", 2.45, -1.9, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["moonreed_wickthread_dye_crocks", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["moonreed_tie_bundle_stand", 2.1, 1.55, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["moonreed_siltwhisk_reed_perch", -5.3, -2.2, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["moonreed_crescent_reed_screen", 0.0, -3.9, 0.0, 0.6, 0.0, Vector3(0.8, 1, 0.65)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/oldroot_moonreed_interiors_b18/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "OldrootMoonreedB18_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("oldroot_moonreed_b18_kind", row[0])
		node.set_meta("oldroot_moonreed_b18_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
