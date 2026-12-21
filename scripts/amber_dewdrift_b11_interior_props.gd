extends RefCounted
## Amber/dewdrift interiors batch 11 kit
## (art/models/amber_dewdrift_interiors_b11,
## docs/AMBER_DEWDRIFT_INTERIORS_B11_KIT.md) placed inside
## amber_seedbank and dewdrift (both 7-PLAN-GLB tier queued
## by cloudgrove b10), six keeper-trade props each, distinct
## from existing bespoke and code furniture: Amber Seedbank
## possible-season log stand, seed drawer label press,
## chorling seed tray, latecomer lamp shelf, seed packet
## sealing bench and sprout counting frame (Saffron);
## Dewdrift Conservatory spring-count bead frame, sky-dew
## jar shelf, seedling shade frame, bell-chime garden rail,
## root basket hanger and watering can stand (Luma). Local
## coords: room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. Amber: north centre between sorting/vault, north
## side gaps between greenhouse beds, inner flanks.
## Dewdrift: south corners, north side gaps between
## greenhouse beds, inner north flanks.
## Clear of sunleaf/thin PLAN+PLAN2/cloudgrove b1+b3 rows,
## greenhouse beds, entry corridor and
## entry/rest/inspect/chest/gather/counter/resident spots.
## Built from Interiors._room, so props stream with their
## room and bake into the room surface via room-props join
## (#654): no net new draws, none outdoors. Shared
## vertex-colour material, shadow off, no new lights
## (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"amber_seedbank": [
		["amber_possible_season_log_stand", 0.0, -3.95, 0.0, 0.62, 0.0, Vector3(1.15, 1, 0.8)],
		["amber_seed_drawer_label_press", -5.2, -1.15, PI / 2.0, 0.6, 0.0, Vector3(0.8, 1, 1.1)],
		["amber_chorling_seed_tray", 5.2, -1.15, -PI / 2.0, 0.6, 0.0, Vector3(0.75, 1, 1.1)],
		["amber_latecomer_lamp_shelf", 2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.75)],
		["amber_seed_packet_sealing_bench", -2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["amber_sprout_counting_frame", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.65)],
	],
	"dewdrift": [
		["dewdrift_spring_count_bead_frame", -4.85, 3.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.65)],
		["dewdrift_sky_dew_jar_shelf", 4.85, 3.9, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.75)],
		["dewdrift_seedling_shade_frame", -5.2, -1.15, PI / 2.0, 0.6, 0.0, Vector3(0.75, 1, 1.1)],
		["dewdrift_bell_chime_garden_rail", 5.2, -1.15, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 1.2)],
		["dewdrift_root_basket_hanger", -2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.2, 1, 0.7)],
		["dewdrift_watering_can_stand", 2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.75)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/amber_dewdrift_interiors_b11/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "AmberDewdriftB11_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("amber_dewdrift_b11_kind", row[0])
		node.set_meta("amber_dewdrift_b11_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
