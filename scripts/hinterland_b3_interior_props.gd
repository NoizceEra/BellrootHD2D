extends RefCounted
## Hinterland interiors batch 3 kit (art/models/hinterland_interiors_b3,
## docs/HINTERLAND_INTERIORS_B3_KIT.md) placed inside the six batch-1
## hinterland resident rooms, thinnest interior set at 2 bespoke GLBs
## each after lodge b2 (#280), two resident/chorling-trade props each:
## Alder trail marker rack + open wickbun bark perch, Pippa missing-
## season wreath + seedling mist bench, Sedge waystone perch shelf +
## root candle stand, Nerin high-water mark post + woven mat rack,
## Tallow undated drawing easel + open thimblecrab shell perch, Mallow
## journey ribbon rack + guest hammock frame.
## Local coords: room 12x9, x -6..6, z -4.5 north .. 4.5 entry.
## Batch-1 hinterland_interiors pair hug west/east or north walls;
## b3 pair flanks the entry on the south wall (x +-3.25, z 3.55,
## scale 0.9), entry corridor (x -1.4..1.4, z 1.3..4.5), resident
## spot (-3.55,2.65), rootway grate (3,2.15) and
## entry/rest/inspect/chest/gather spots stay clear.
## Built from Interiors._room, room-streamed: 2 draw calls per
## room, none outdoors. Shared vertex-colour material, shadow off,
## no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"bramble_cabin": [
		["bramble_trail_marker_rack", -3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.2)],
		["bramble_wickbun_bark_perch", 3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.4)],
	],
	"clover_pavilion": [
		["clover_missing_season_wreath", -3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.2)],
		["clover_seedling_mist_bench", 3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.8, 1, 1.5)],
	],
	"oldroot_shrine": [
		["oldroot_waystone_perch_shelf", -3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.2)],
		["oldroot_root_candle_stand", 3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.7, 1, 1.3)],
	],
	"moonreed_hut": [
		["moonreed_highwater_mark_post", -3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.2)],
		["moonreed_woven_mat_rack", 3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.2)],
	],
	"shellsong_vault": [
		["shellsong_undated_drawing_easel", -3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.7, 1, 1.2)],
		["shellsong_thimblecrab_shell_perch", 3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.6)],
	],
	"tideglass_lodge": [
		["tideglass_journey_ribbon_rack", -3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.2)],
		["tideglass_guest_hammock_frame", 3.25, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.3)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/hinterland_interiors_b3/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "HinterlandB3_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("hinterland_b3_kind", row[0])
		node.set_meta("hinterland_b3_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
