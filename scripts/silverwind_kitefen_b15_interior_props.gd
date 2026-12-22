extends RefCounted
## Silverwind/kitefen interiors batch 15 kit
## (art/models/silverwind_kitefen_interiors_b15,
## docs/SILVERWIND_KITEFEN_INTERIORS_B15_KIT.md) placed
## inside silverwind_herbarium and kitefen (both Cloudgrove
## owl rooms; silverwind 7 PLAN GLBs, last of the 7-tier,
## kitefen 8 PLAN GLBs, 8-tier), six keeper-trade props
## each, distinct from existing bespoke and code furniture:
## Silverwind Herbarium suspended basket pulley rail,
## seed-drift sorting tray, wind-seed capture net, grafting
## wax bench, rain-mist mister stand and specimen tag
## drying rack (earliest gardeners, suspended baskets);
## Kitefen Atelier spar bending jig, bridle tension board,
## tail ribbon sorting rail, sail patch mending frame,
## wind-current sketch easel (blank; two currents, neither
## crossed out) and spool winder bench (kite_silk). Local
## coords: room is 12x9, x -6..6, z -4.5 north wall ..
## 4.5 entry. Silverwind: inner flanks (+-2.7,-1.9 /
## +-2.7,1.7), narrow side-gap frames (-5.3,-1.15 /
## 5.3,1.3 between greenhouse beds). Kitefen: inner
## flanks (+-2.45,-1.9 clear of atelier tables /
## +-2.7,1.7), side-gap frames (+-5.3,-1.6 clear of kite
## workbench/silk rack). Clear of cloudgrove bespoke, thin
## PLAN+PLAN2 rows, greenhouse beds, atelier tables/sail
## panels, entry corridor and entry/rest/inspect/chest/
## gather/counter spots. Built from Interiors._room, so
## props stream with their room and bake into the room
## surface via room-props join (#654): no net new draws,
## none outdoors. Shared vertex-colour material, shadow
## off, no new lights (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"silverwind_herbarium": [
		["silverwind_basket_pulley_rail", -2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.2, 1, 0.65)],
		["silverwind_seed_drift_sorting_tray", 2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["silverwind_wind_seed_capture_net", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.8)],
		["silverwind_grafting_wax_bench", 2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["silverwind_rain_mist_mister_stand", -5.3, -1.15, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["silverwind_specimen_tag_drying_rack", 5.3, 1.3, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
	],
	"kitefen": [
		["kitefen_spar_bending_jig", -2.45, -1.9, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["kitefen_bridle_tension_board", 2.45, -1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.65)],
		["kitefen_tail_ribbon_sorting_rail", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.65)],
		["kitefen_sail_patch_mending_frame", 2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.65)],
		["kitefen_wind_current_sketch_easel", -5.3, -1.6, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["kitefen_spool_winder_bench", 5.3, -1.6, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.85)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/silverwind_kitefen_interiors_b15/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "SilverwindKitefenB15_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("silverwind_kitefen_b15_kind", row[0])
		node.set_meta("silverwind_kitefen_b15_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
