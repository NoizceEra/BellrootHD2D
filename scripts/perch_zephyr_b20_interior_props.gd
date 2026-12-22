extends RefCounted
## Perch/zephyr interiors batch 20 kit
## (art/models/perch_zephyr_interiors_b20,
## docs/PERCH_ZEPHYR_INTERIORS_B20_KIT.md) placed inside
## perch (The Perch Inn, Cirro the innkeeper) and zephyr
## (Zephyr Observatory, Aster the sky cartographer),
## Cloudgrove owl rooms with no b10-b19 6-prop kit yet,
## six keeper-trade props each, distinct from b1/b5/b6,
## thin PLAN+PLAN2 and code furniture: Cirro floorboard
## bed roll stand (pillow each, no teasing), chorling
## eaves lamp shelf (blank bill tags never collected),
## guest feather register stand, wind-dried pantry
## shelf, wayfinder map tube stand and wing-drying
## towel rail; Aster blank-year lamp stand (lamp beside
## the blank), drift route pin board, unrecorded-wind
## jar shelf (empty, blank tags), star sighting log
## stand, lens cloth drying rack and drift compass
## calibration bench. Local coords: room is 12x9,
## x -6..6, z -4.5 north wall .. 4.5 entry.
## Inner-flank segments only, leaving wall/north/south
## gaps free for the placement lane: perch inner columns
## x -2.7 (z -1.6/0.1/1.9) and x 2.7 (z -1.75/0.25,
## clear of Cirro and the hospitality table) plus SE
## pocket (3.7,2.3); zephyr inner column x -2.7
## (z -1.6/0.1) and (-2.4,1.35 clear of the chart
## table), east inner (2.7,0.1 clear of the code lens),
## north pocket (1.9,-2.0) and SE pocket (2.1,1.55).
## Clear of beds, hospitality table/patrons, counter,
## roost bunk, code lens/barrels/chart panel, keeper
## spots, thin PLAN+PLAN2 rows, entry corridor and
## entry/rest/inspect/chest/gather/counter spots. Built
## from Interiors._room, so props stream with their room
## and bake into the room surface via room-props join
## (#654): no net new draws, none outdoors. Shared
## vertex-colour material, shadow off, no new lights
## (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"perch": [
		["perch_floorboard_bed_roll_stand", -2.7, -1.6, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["perch_chorling_eaves_lamp_shelf", 2.7, -1.75, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["perch_guest_feather_register_stand", -2.7, 0.1, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["perch_wind_dried_pantry_shelf", 2.7, 0.25, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["perch_wayfinder_map_tube_stand", -2.7, 1.9, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["perch_wing_drying_towel_rail", 3.7, 2.3, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
	],
	"zephyr": [
		["zephyr_blank_year_lamp_stand", -2.7, -1.6, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["zephyr_drift_route_pin_board", 1.9, -2.0, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["zephyr_unrecorded_wind_jar_shelf", -2.7, 0.1, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["zephyr_star_sighting_log_stand", 2.7, 0.1, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["zephyr_lens_cloth_drying_rack", -2.4, 1.35, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["zephyr_drift_compass_calibration_bench", 2.1, 1.55, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/perch_zephyr_interiors_b20/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "PerchZephyrB20_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("perch_zephyr_b20_kind", row[0])
		node.set_meta("perch_zephyr_b20_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
