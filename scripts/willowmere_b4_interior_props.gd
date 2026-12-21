extends RefCounted
## Willowmere interiors batch 4 kit
## (art/models/willowmere_interiors_b4,
## docs/WILLOWMERE_INTERIORS_B4_KIT.md) placed inside the six
## Willowmere rooms, two keeper-trade props each, distinct from
## the willowmere_interiors, _b2 and _b3 pairs already there:
## Reedmarket Rest mud-boot drying rack + guest shell-hook rack,
## Willow Archive flood-account comparison stand + root/journey
## scroll cradle, Reedsmith Cottage wet-reed steaming rack +
## finished braid hanging rail (Orra), Heron House wading stilt
## rack + molted-feather sorting stand (Hesh), Quay Keeper's Hut
## lantern wick-trimming bench + boat-hook rack, Sedgewater Seed
## Kiosk germination test tray stand + dried seed-pod sorting
## table.
## Local coords: room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. B4 pair takes the north side-wall segments
## (x +-5.15..5.35, z -3.3, yaw +-PI/2, scale 0.75, nudged out
## where authored depth must clear row/quay beds, loom, hearth
## and oars), clear of b1 side/south props, b2 side/south props,
## b3 north band and code furniture. Archive shelves/globe
## block that band, so its low pair sits in the north corners
## (x +-4.95, z -3.95, yaw 0, scale 0.62); reedmarket inn beds
## block the west segment, so the boot rack takes the free
## mid-west floor (-3.4, 1.7). Entry corridor (x -1.4..1.4) and
## entry/rest/inspect/chest/gather/counter spots (incl.
## reedmarket (2.8,-1.2) and sedge (-3.4,-1.7)) all stay clear.
## Built from Interiors._room, so props stream with their room
## (room_stream keeps <=2 rooms live): 2 draw calls per dressed
## room, none outdoors. Shared vertex-colour material, shadow
## off, no new lights (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"willow_reedmarket": [
		["reedmarket_mud_boot_drying_rack", -3.4, 1.7, 0.0, 0.75, 0.0, Vector3(1.2, 1, 0.9)],
		["reedmarket_guest_shell_hook_rack", 5.15, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(0.75, 1, 1.1)],
	],
	"willow_archive": [
		["archive_flood_account_comparison_stand", -4.95, -3.95, 0.0, 0.62, 0.0, Vector3(1.0, 1, 0.62)],
		["archive_root_journey_scroll_cradle", 4.95, -3.95, 0.0, 0.62, 0.0, Vector3(1.0, 1, 0.62)],
	],
	"willow_row_reed": [
		["reedsmith_wet_reed_steaming_rack", -5.25, -3.3, PI / 2.0, 0.75, 0.0, Vector3(0.86, 1, 1.17)],
		["reedsmith_finished_braid_hanging_rail", 5.15, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(0.7, 1, 1.4)],
	],
	"willow_row_heron": [
		["heron_wading_stilt_rack", -5.3, -3.3, PI / 2.0, 0.75, 0.0, Vector3(0.99, 1, 1.09)],
		["heron_molted_feather_sorting_stand", 5.15, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(0.82, 1, 1.43)],
	],
	"willow_quay_hut": [
		["quay_lantern_wick_trimming_bench", -5.25, -3.3, PI / 2.0, 0.75, 0.0, Vector3(0.82, 1, 1.43)],
		["quay_boat_hook_rack", 5.35, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(0.95, 1, 1.07)],
	],
	"willow_sedge_kiosk": [
		["sedge_germination_test_tray_stand", -5.15, -3.3, PI / 2.0, 0.75, 0.0, Vector3(0.72, 1, 1.13)],
		["sedge_dried_seed_pod_sorting_table", 5.15, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(0.82, 1, 1.43)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/willowmere_interiors_b4/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "WillowmereB4_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("willowmere_b4_kind", row[0])
		node.set_meta("willowmere_b4_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
