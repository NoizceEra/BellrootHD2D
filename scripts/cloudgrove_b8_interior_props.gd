extends RefCounted
## Cloudgrove interiors batch 8 kit
## (art/models/cloudgrove_interiors_b8,
## docs/CLOUDGROVE_INTERIORS_B8_KIT.md) placed inside the
## next thinnest-tier rooms after b7 (6 tier GLB each), six
## keeper-trade props each, distinct from existing bespoke,
## thin-room and code furniture: Grand Academy dissertation
## seal press, first-flight honor board, constellation quiz
## stand, lecture bell stand, inkwell refill station and
## student satchel rack; Windscript Scriptorium ink grinding
## mill, scroll endcap sorter, windscript practice frame,
## gilding leaf press, marginalia lamp stand and bound
## volume cradle rack. Local coords: room is 12x9, x -6..6,
## z -4.5 north wall .. 4.5 entry. Academy north corners
## (+-4.9,-3.9 scale 0.65) + north centre (0,-3.95 scale
## 0.6), west wall z -1.6/2.05/3.3 (east wall blocked by
## dissertation desk/spot + thin ink desk); scriptorium
## north corners (+-4.95,-3.9 scale 0.65), side walls
## z -2.15/3.3. Clear of lectern/benches/orrery/cabinet/
## dissertation desk/b4 south+north/thin side pair,
## scrollracks/desks/b4/thin, entry corridor (x -1.4..1.4)
## and entry/rest/inspect/chest/gather/dissertation spots.
## Built from Interiors._room, so props stream with their
## room (room_stream keeps <=2 rooms live): 6 draw calls per
## dressed room, none outdoors. Shared vertex-colour
## material, shadow off, no new lights (C04.7/C04.8).
## 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"cloudgrove_academy": [
		["academy_dissertation_seal_press", -4.9, -3.9, 0.0, 0.65, 0.0, Vector3(1.2, 1, 0.83)],
		["academy_first_flight_honor_board", 0.0, -3.95, 0.0, 0.6, 0.0, Vector3(1.14, 1, 0.58)],
		["academy_constellation_quiz_stand", 4.9, -3.9, 0.0, 0.65, 0.0, Vector3(1.31, 1, 0.64)],
		["academy_lecture_bell_stand", -5.2, -1.6, PI / 2.0, 0.7, 0.0, Vector3(0.91, 1, 1.37)],
		["academy_inkwell_refill_station", -5.25, 2.05, PI / 2.0, 0.55, 0.0, Vector3(0.61, 1, 0.76)],
		["academy_student_satchel_rack", -5.2, 3.3, PI / 2.0, 0.7, 0.0, Vector3(0.76, 1, 1.2)],
	],
	"cloudgrove_scriptorium": [
		["script_ink_grinding_mill", -4.95, -3.9, 0.0, 0.65, 0.0, Vector3(1.2, 1, 0.85)],
		["script_scroll_endcap_sorter", 4.95, -3.9, 0.0, 0.65, 0.0, Vector3(1.17, 1, 0.7)],
		["script_windscript_practice_frame", -5.2, -2.15, PI / 2.0, 0.7, 0.0, Vector3(0.81, 1, 1.41)],
		["script_gilding_leaf_press", 5.2, -2.15, -PI / 2.0, 0.7, 0.0, Vector3(0.92, 1, 1.33)],
		["script_marginalia_lamp_stand", -5.2, 3.3, PI / 2.0, 0.7, 0.0, Vector3(0.7, 1, 1.12)],
		["script_bound_volume_cradle_rack", 5.2, 3.3, -PI / 2.0, 0.7, 0.0, Vector3(0.68, 1, 1.41)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/cloudgrove_interiors_b8/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CloudgroveB8_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("cloudgrove_b8_kind", row[0])
		node.set_meta("cloudgrove_b8_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
