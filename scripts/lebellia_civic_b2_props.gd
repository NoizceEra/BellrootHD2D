extends RefCounted
## Lebellia civic interiors batch 2 kit
## (art/models/lebellia_civic_interiors_b2,
## docs/LEBELLIA_CIVIC_INTERIORS_B2_KIT.md) placed inside the real
## capital civic rooms, two keeper-trade props each: Hall of the
## Crown petition lectern + council seal press (Alderwick), Saffron
## Exchange balance scales + weight stand (Cassia), Glassbell
## Foundry bell mould rack + polishing bench (Opal), Petalglass
## Conservatory seed tray tower + watering stand (Primrose), House
## of Many Banners banner loom + blank phrase-tile desk (Hazel),
## Golden Freight Hall seal stamp table + caravan tag board
## (Cinnabar). Local coords: room is 12x9, x -6..6, z -4.5 north
## wall .. 4.5 entry. Existing civic furnishings (record stand
## (0,-2.15), side furniture x +-3.6/3.7/4.6 z -2.8..0.1, wall
## panels/banners north), host disc (-3.9,2.2), entry corridor
## (x -1.4..1.4, z 1.3..4.5) and entry/rest/inspect/chest/gather/
## counter spots all stay clear; props hug the south-west wall
## segment (x -5.1, z 3.15, clear of the host) and the east wall
## (x 5.1, z 1.7 or 3.15) at scale 0.9. Built from Interiors._room,
## so props stream with their room (room_stream keeps <=2 rooms
## live): 2 draw calls per dressed room, none outdoors. Shared
## vertex-colour material, shadow off, no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"lebellia_court": [
		["court_petition_lectern", -5.1, 3.15, PI / 2.0, 0.9, 0.0, Vector3(1.3, 1, 1.6)],
		["court_seal_press", 5.1, 1.7, -PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.8)],
	],
	"lebellia_exchangehall": [
		["exchange_saffron_scales", -5.1, 3.15, PI / 2.0, 0.9, 0.0, Vector3(1.3, 1, 2.1)],
		["exchange_weight_stand", 5.1, 3.15, -PI / 2.0, 0.9, 0.0, Vector3(1.3, 1, 1.9)],
	],
	"lebellia_foundry": [
		["foundry_bell_mould_rack", -5.1, 3.15, PI / 2.0, 0.9, 0.0, Vector3(1.2, 1, 2.0)],
		["foundry_polishing_bench", 5.1, 1.7, -PI / 2.0, 0.9, 0.0, Vector3(1.6, 1, 2.1)],
	],
	"lebellia_conservatory": [
		["conservatory_seed_tray_tower", -5.1, 3.15, PI / 2.0, 0.9, 0.0, Vector3(1.2, 1, 1.9)],
		["conservatory_watering_stand", 5.1, 3.15, -PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.9)],
	],
	"lebellia_embassyhall": [
		["embassy_banner_loom", -5.1, 3.15, PI / 2.0, 0.9, 0.0, Vector3(1.4, 1, 2.0)],
		["embassy_phrase_tile_desk", 5.1, 1.7, -PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.8)],
	],
	"lebellia_freighthall": [
		["freight_seal_stamp_table", -5.1, 3.15, PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 2.1)],
		["freight_caravan_tag_board", 5.1, 3.15, -PI / 2.0, 0.9, 0.0, Vector3(1.3, 1, 2.0)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/lebellia_civic_interiors_b2/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "LebelliaCivicB2_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("lebellia_civic_b2_kind", row[0])
		node.set_meta("lebellia_civic_b2_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
