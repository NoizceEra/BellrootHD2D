extends RefCounted
## Cloudgrove interiors batch 10 kit
## (art/models/cloudgrove_interiors_b10,
## docs/CLOUDGROVE_INTERIORS_B10_KIT.md) placed inside
## nimbus_camp (last 6-PLAN-GLB room, queued by b9) and
## cloudbell (7-PLAN-GLB next tier), six keeper-trade
## props each, distinct from existing bespoke and code
## furniture: Nimbus Wayfarer's Camp route thread spool
## rack, sky-current kite cradle, waypoint lantern shelf,
## map drying line frame, travelling kettle tripod and
## pack mending bench; Cloudbell Bellhouse clapper felt
## press, bell rope splice bench, handbell polishing
## rack, wind-arrival chime frame, tuning mallet cabinet
## and bell mould sand box. Local coords: room is 12x9,
## x -6..6, z -4.5 north wall .. 4.5 entry. Nimbus:
## north inner-west east of the cot, NE corner, east
## north side-wall, south wall flanks, SW south flank.
## Cloudbell: north inner flanks, north + mid side-walls.
## Clear of hinterland b2/cloudgrove b5/b1/b3/thin rows,
## cot/table/bell posts/tuning plinth, entry corridor
## and entry/rest/inspect/chest/gather/counter/resident
## spots. Built from Interiors._room, so props stream
## with their room: 6 draw calls per dressed room, none
## outdoors. Shared vertex-colour material, shadow off,
## no new lights (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"nimbus_camp": [
		["nimbus_route_thread_spool_rack", -3.4, -3.95, 0.0, 0.6, 0.0, Vector3(1.2, 1, 0.7)],
		["nimbus_sky_current_kite_cradle", 4.9, -3.9, 0.0, 0.65, 0.0, Vector3(1.25, 1, 0.8)],
		["nimbus_waypoint_lantern_shelf", 5.2, -2.3, -PI / 2.0, 0.6, 0.0, Vector3(0.75, 1, 1.1)],
		["nimbus_map_drying_line_frame", -2.9, 3.9, 0.0, 0.7, 0.0, Vector3(1.45, 1, 0.85)],
		["nimbus_travelling_kettle_tripod", 2.9, 3.9, 0.0, 0.7, 0.0, Vector3(1.25, 1, 0.95)],
		["nimbus_pack_mending_bench", -5.2, 3.95, PI / 2.0, 0.55, 0.0, Vector3(0.75, 1, 1.05)],
	],
	"cloudbell": [
		["cloudbell_clapper_felt_press", -2.7, -3.9, 0.0, 0.62, 0.0, Vector3(1.2, 1, 0.75)],
		["cloudbell_bell_rope_splice_bench", 2.7, -3.9, 0.0, 0.62, 0.0, Vector3(1.2, 1, 0.85)],
		["cloudbell_handbell_polishing_rack", -5.2, -2.3, PI / 2.0, 0.6, 0.0, Vector3(0.55, 1, 1.2)],
		["cloudbell_wind_arrival_chime_frame", 5.2, -2.3, -PI / 2.0, 0.6, 0.0, Vector3(0.7, 1, 1.25)],
		["cloudbell_tuning_mallet_cabinet", -5.2, -0.55, PI / 2.0, 0.58, 0.0, Vector3(0.75, 1, 1.05)],
		["cloudbell_bell_mould_sand_box", 5.2, -0.85, -PI / 2.0, 0.55, 0.0, Vector3(0.7, 1, 1.1)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/cloudgrove_interiors_b10/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CloudgroveB10_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("cloudgrove_b10_kind", row[0])
		node.set_meta("cloudgrove_b10_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
