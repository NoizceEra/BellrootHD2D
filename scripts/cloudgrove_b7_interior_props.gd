extends RefCounted
## Cloudgrove interiors batch 7 kit
## (art/models/cloudgrove_interiors_b7,
## docs/CLOUDGROVE_INTERIORS_B7_KIT.md) placed inside the
## thinnest-tier rooms after b6 (6 tier GLB each), six
## keeper-trade props each, distinct from existing bespoke,
## thin-room and code furniture: Windwrights' Guild tether
## coil winch stand, skywrought shear press, kite spar
## sorting rack, rope splice bench, gust gauge test frame
## and apprentice harness stand (Zephyra); Lenswright
## Laboratory lens blank sorting cabinet, prism angle test
## bench, grinding slurry filter stand, wind current smoke
## tunnel, missing-year sample case and lens coating kettle
## stand. Local coords: room is 12x9, x -6..6, z -4.5 north
## wall .. 4.5 entry. Guild north flanks (+-3.55,-3.9 scale
## 0.7), west wall z -2.0/3.25, east wall z -2.15/3.25;
## laboratory north corners (+-4.85,-3.9 scale 0.65), side
## walls z -2.15/3.3. Clear of banner/charter table/perch
## ring/ledger desk/thin south pair, Zephyra (0,-1), alchemy
## benches/astrolabe/gardens/thin side pair/south b4 pair,
## entry corridor (x -1.4..1.4) and entry/rest/inspect/
## chest/gather/counter spots. Built from Interiors._room,
## so props stream with their room (room_stream keeps <=2
## rooms live): 6 draw calls per dressed room, none
## outdoors. Shared vertex-colour material, shadow off, no
## new lights (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"guild": [
		["guild_tether_coil_winch_stand", -3.55, -3.9, 0.0, 0.7, 0.0, Vector3(1.46, 1, 0.95)],
		["guild_skywrought_shear_press", 3.55, -3.9, 0.0, 0.7, 0.0, Vector3(1.37, 1, 0.9)],
		["guild_kite_spar_sorting_rack", -5.2, -2.0, PI / 2.0, 0.7, 0.0, Vector3(0.67, 1, 1.41)],
		["guild_rope_splice_bench", -5.2, 3.25, PI / 2.0, 0.7, 0.0, Vector3(0.92, 1, 1.39)],
		["guild_gust_gauge_test_frame", 5.2, -2.15, -PI / 2.0, 0.7, 0.0, Vector3(0.91, 1, 1.37)],
		["guild_apprentice_harness_stand", 5.2, 3.25, -PI / 2.0, 0.7, 0.0, Vector3(0.83, 1, 1.23)],
	],
	"cloudgrove_laboratory": [
		["lab_lens_blank_sorting_cabinet", -4.85, -3.9, 0.0, 0.65, 0.0, Vector3(1.17, 1, 0.7)],
		["lab_prism_angle_test_bench", 4.85, -3.9, 0.0, 0.65, 0.0, Vector3(1.24, 1, 0.85)],
		["lab_grinding_slurry_filter_stand", -5.2, -2.15, PI / 2.0, 0.7, 0.0, Vector3(0.99, 1, 1.37)],
		["lab_wind_current_smoke_tunnel", 5.2, -2.15, -PI / 2.0, 0.7, 0.0, Vector3(0.82, 1, 1.3)],
		["lab_missing_year_sample_case", -5.2, 3.3, PI / 2.0, 0.7, 0.0, Vector3(0.81, 1, 1.29)],
		["lab_lens_coating_kettle_stand", 5.2, 3.3, -PI / 2.0, 0.7, 0.0, Vector3(0.92, 1, 1.3)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/cloudgrove_interiors_b7/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CloudgroveB7_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("cloudgrove_b7_kind", row[0])
		node.set_meta("cloudgrove_b7_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
