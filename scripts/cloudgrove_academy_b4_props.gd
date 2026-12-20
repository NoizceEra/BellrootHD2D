extends RefCounted
## Cloudgrove academy interiors batch 4 kit
## (art/models/cloudgrove_academy_interiors_b4,
## docs/CLOUDGROVE_ACADEMY_INTERIORS_B4_KIT.md) placed inside
## the three owl academy rooms, four lore-tied props each:
## Grand Academy first-flight slate + scholar perch stand +
## wind-chart rack + correspondence cabinet, Lenswright
## Laboratory lens grinding bench + prism lens shelf + kite
## calibration frame + star lens cradle, Windscript
## Scriptorium drying rack + feather quill cabinet + blank
## folio press + perch copyist desk.
## Local coords: room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. South pair flanks the entry (x +-3.0, z 3.7); north
## props hug the north wall (z -3.2) in the gaps between the
## existing furnishings (academy lectern/benches/orrery/
## cabinet + dissertation desk at (4.7,-0.6) and dissertation
## spot (4.65,0.6), laboratory alchemy/astrolabe/gardens,
## scriptorium scrollracks/desks) and clear of the generic
## north-wall shelves (x +-1.8, z -4.2). Entry corridor
## (x -1.4..1.4) and entry/rest/inspect/chest/gather/counter
## spots all stay clear. Built from Interiors._room, so props
## stream with their room (room_stream keeps <=2 rooms live):
## 4 draw calls per dressed room, none outdoors. Shared
## vertex-colour material, shadow off, no new lights
## (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"cloudgrove_academy": [
		["academy_first_flight_slate", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.1)],
		["academy_scholar_perch_stand", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.15)],
		["academy_wind_chart_rack", -2.2, -3.2, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.15)],
		["academy_correspondence_cabinet", 2.2, -3.2, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.2)],
	],
	"cloudgrove_laboratory": [
		["lab_lens_grinding_bench", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.45)],
		["lab_prism_lens_shelf", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.15)],
		["lab_kite_calibration_frame", -1.9, -3.2, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.3)],
		["lab_star_lens_cradle", 1.9, -3.2, 0.0, 0.85, 0.0, Vector3(1.45, 1, 1.1)],
	],
	"cloudgrove_scriptorium": [
		["script_windscript_drying_rack", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.1)],
		["script_feather_quill_cabinet", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.2)],
		["script_blank_folio_press", -1.35, -3.2, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.45)],
		["script_perch_copyist_desk", 1.35, -3.2, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.45)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/cloudgrove_academy_interiors_b4/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CloudgroveAcademyB4_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("cloudgrove_academy_b4_kind", row[0])
		node.set_meta("cloudgrove_academy_b4_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
