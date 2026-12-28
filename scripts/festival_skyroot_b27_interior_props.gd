extends RefCounted
## Festival/skyroot interiors batch 27 kit
## (art/models/festival_skyroot_interiors_b27,
## docs/FESTIVAL_SKYROOT_INTERIORS_B27_KIT.md) placed
## inside cloudgrove_wind_festival (Festival of the
## Winds, cloudgrove_festival) and
## cloudgrove_skyroot_archive (Skyroot Memory Archive,
## cloudgrove_skyroot), documented next slice after
## b26 grandmaster/aerie (#795), Cloudgrove art-kit
## remainder (then citadel), six keeper props each,
## distinct from festival furnish (chimes/feast/
## dispatch/benches) and skyroot furnish (resonator
## columns, dispatch, survey tablet, gate) and thin
## PLAN/PLAN2/PLAN3 rows (bunting, sash stand, wind
## chime cluster, bell lantern, kite pole, market
## awning / roost shelf, first-flight slate, scholar
## perch, driftglass cabinet, bound-volume cradle,
## correspondence cabinet): festival ribbon spool
## rack, kite-tail bench, feast tray stand, blank
## songsheet stand, perch garland frame and token
## basket table; skyroot root ring stand, blank
## survey cord table, resonator tuning bench, blank
## bark rubbing frame, seed vial cabinet and memory
## thread loom.
## Local coords: room is 12x9, x -6..6, z -4.5 north
## wall .. 4.5 entry. Inner-flank columns x -2.6/+2.6,
## z -0.85/0.2/1.9 skyroot, festival south row nudged
## to z 2.15 (wide token table at z 1.9 would clip the
## festival bench corner at x 4, z 1.4; gather spots
## z 0.8, south thin pair z 3.7-3.95), leaving
## wall/north/south gaps free for the placement lane.
## Clear of chimes, feast, dispatch, benches,
## resonator columns/stations, survey tablet, gate,
## thin PLAN/PLAN2/PLAN3 rows, entry corridor and
## entry/rest/inspect/chest/gather/counter spots
## (smoke-asserted). Built from Interiors._room, so
## props stream with their room and bake into the
## room surface via room-props join (#654): no net
## new draws, none outdoors. Shared vertex-colour
## material, shadow off, no new lights (C04.7/C04.8).
## 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"cloudgrove_wind_festival": [
		["festival_ribbon_spool_rack", -2.6, -0.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["festival_kite_tail_bench", 2.6, -0.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["festival_feast_tray_stand", -2.6, 0.2, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["festival_blank_songsheet_stand", 2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["festival_perch_garland_frame", -2.6, 2.15, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["festival_token_basket_table", 2.6, 2.15, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
	"cloudgrove_skyroot_archive": [
		["skyroot_root_ring_stand", -2.6, -0.85, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["skyroot_blank_survey_cord_table", 2.6, -0.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["skyroot_resonator_tuning_bench", -2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["skyroot_blank_bark_rubbing_frame", 2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["skyroot_seed_vial_cabinet", -2.6, 1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["skyroot_memory_thread_loom", 2.6, 1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/festival_skyroot_interiors_b27/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "FestivalSkyrootB27_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("festival_skyroot_b27_kind", row[0])
		node.set_meta("festival_skyroot_b27_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
