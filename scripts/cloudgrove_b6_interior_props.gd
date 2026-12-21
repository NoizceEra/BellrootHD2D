extends RefCounted
## Cloudgrove interiors batch 6 kit
## (art/models/cloudgrove_interiors_b6,
## docs/CLOUDGROVE_INTERIORS_B6_KIT.md) placed inside the
## two 6-GLB thinnest-tier sky rooms, six keeper-trade props
## each, distinct from the b1 pair, b5 north pair, thin-room
## pair and code furniture: Perch Inn sway-bed ladder stand,
## breakfast cauldron stand, wind arrival board, luggage
## saddle rack, feather quilt mending bench and chorling lamp
## ladder (Cirro); Zephyr Observatory missing-year blank
## frame, windscript listening horn stand, star drift abacus
## rack, lens frost-cover cradle, chart weight press and
## night-watch perch rail (Aster). Local coords: room is
## 12x9, x -6..6, z -4.5 north wall .. 4.5 entry. Perch west
## wall z -1.3/0.9, east wall z -2.3 (scale 0.65, between owl
## cluster and counter) / 1.55 (scale 0.7), south flanks
## (-2.3,3.75)/(2.9,3.75); zephyr north side walls z -3.3,
## mid side walls z 0.78/0.85 (scale 0.6/0.7, between thin
## pair and chart table/telescope), south flanks
## (-2.2,3.9 scale 0.75)/(2.9,3.75). Clear of beds, counter,
## hospitality table/patrons, roost bunk, Cirro (2.4,-0.6),
## code lens/barrels/chart panel, entry corridor
## (x -1.4..1.4) and entry/rest/inspect/chest/gather/counter
## spots. Built from Interiors._room, so props stream with
## their room (room_stream keeps <=2 rooms live): 6 draw
## calls per dressed room, none outdoors. Shared vertex-
## colour material, shadow off, no new lights (C04.7/C04.8).
## 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"perch": [
		["perch_sway_bed_ladder_stand", -5.15, -1.3, PI / 2.0, 0.75, 0.0, Vector3(0.7, 1, 1.25)],
		["perch_breakfast_cauldron_stand", -5.15, 0.9, PI / 2.0, 0.75, 0.0, Vector3(0.75, 1, 1.1)],
		["perch_wind_arrival_board", 5.15, -2.3, -PI / 2.0, 0.65, 0.0, Vector3(0.62, 1, 0.92)],
		["perch_luggage_saddle_rack", 5.15, 1.55, -PI / 2.0, 0.7, 0.0, Vector3(0.64, 1, 1.2)],
		["perch_feather_quilt_mending_bench", -2.3, 3.75, 0.0, 0.85, 0.0, Vector3(1.66, 1, 0.95)],
		["perch_chorling_lamp_ladder", 2.9, 3.75, 0.0, 0.85, 0.0, Vector3(1.15, 1, 0.84)],
	],
	"zephyr": [
		["zephyr_missing_year_blank_frame", -5.15, -3.3, PI / 2.0, 0.75, 0.0, Vector3(0.7, 1, 1.36)],
		["zephyr_windscript_listening_horn_stand", 5.15, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(0.74, 1, 1.1)],
		["zephyr_star_drift_abacus_rack", -5.15, 0.78, PI / 2.0, 0.6, 0.0, Vector3(0.55, 1, 1.03)],
		["zephyr_lens_frost_cover_cradle", 5.15, 0.85, -PI / 2.0, 0.7, 0.0, Vector3(0.71, 1, 1.09)],
		["zephyr_chart_weight_press", -2.2, 3.9, 0.0, 0.75, 0.0, Vector3(1.47, 1, 0.84)],
		["zephyr_night_watch_perch_rail", 2.9, 3.75, 0.0, 0.85, 0.0, Vector3(1.24, 1, 0.84)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/cloudgrove_interiors_b6/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CloudgroveB6_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("cloudgrove_b6_kind", row[0])
		node.set_meta("cloudgrove_b6_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
