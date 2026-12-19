extends RefCounted
## Lebellia civic interiors batch 3 kit
## (art/models/lebellia_civic_interiors_b3,
## docs/LEBELLIA_CIVIC_INTERIORS_B3_KIT.md) placed inside the real
## capital civic rooms, two more keeper/inspect-text props each,
## distinct from batch 2: Hall of the Crown blank-line petition
## board + waiting bench (Alderwick), Saffron Exchange
## honest-measure board + saffron sack rack (Cassia), Glassbell
## Foundry three-material bell shelf + cooling rack (Opal),
## Petalglass Conservatory gardener-name tray shelf + misting
## stand (Primrose), House of Many Banners visitor-customs screen
## + banner pole rack (Hazel), Golden Freight Hall maker-name
## basket rack + lamp-glass crate stack (Cinnabar).
## Local coords: room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. Batch-2 pair hug the south-west/east walls; b3 pair
## flanks the entry on the south wall (x +-3.0, z 3.7, yaw 0,
## scale 0.85), authored facing north/-z readable from the fixed
## authored camera. Entry corridor (x -1.4..1.4), host disc
## (-3.9,2.2), b2 props (-5.1,3.15 / 5.1,1.7|3.15), record stand
## (0,-2.15), side furniture and entry/rest/inspect/chest/gather/
## counter spots all stay clear. Built from Interiors._room, so
## props stream with their room (room_stream keeps <=2 rooms
## live): 2 draw calls per dressed room, none outdoors. Shared
## vertex-colour material, shadow off, no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"lebellia_court": [
		["court_blank_line_board", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.1)],
		["court_waiting_bench", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(2.0, 1, 1.25)],
	],
	"lebellia_exchangehall": [
		["exchange_honest_measure_board", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.1)],
		["exchange_saffron_sack_rack", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.15)],
	],
	"lebellia_foundry": [
		["foundry_three_material_shelf", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(2.0, 1, 1.1)],
		["foundry_cooling_rack", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.1)],
	],
	"lebellia_conservatory": [
		["conservatory_gardener_tray_shelf", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.1)],
		["conservatory_misting_stand", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.4)],
	],
	"lebellia_embassyhall": [
		["embassy_customs_screen", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.0)],
		["embassy_banner_pole_rack", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.15)],
	],
	"lebellia_freighthall": [
		["freight_maker_basket_rack", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.15)],
		["freight_lampglass_crate_stack", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(2.0, 1, 1.15)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/lebellia_civic_interiors_b3/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "LebelliaCivicB3_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("lebellia_civic_b3_kind", row[0])
		node.set_meta("lebellia_civic_b3_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
