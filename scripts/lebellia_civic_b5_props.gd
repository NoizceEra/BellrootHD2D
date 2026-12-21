extends RefCounted
## Lebellia civic interiors batch 5 kit
## (art/models/lebellia_civic_interiors_b5,
## docs/LEBELLIA_CIVIC_INTERIORS_B5_KIT.md) placed inside the
## capital civic rooms, two more keeper-trade props each,
## distinct from batch 2 (south side walls), batch 3 (south
## entry flanks), the thin-room north pair and code furniture:
## Hall of the Crown queue token rack + petition sorting table
## (Alderwick), Saffron Exchange saffron sample vial rack +
## safe-road map table (Cassia), Glassbell Foundry bell tuning
## water basin + glass cane bundle rack (Opal), Petalglass
## Conservatory unfamiliar seed cradle + petalglass cloche
## stand (Primrose), House of Many Banners greeting chime rack
## + guest gift shelf (Hazel), Golden Freight Hall route rope
## coil rack + maker-mark stencil cabinet (Cinnabar).
## Local coords: room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. B5 pair takes the north side-wall segments
## (x +-5.15, z -3.3, yaw +-PI/2, scale 0.75), clear of civic
## code furniture (x +-3.6..4.6, z -2.8..0.1), foundry west
## furniture (-3.7,-2.8), thin-room north pair (+-2.9,-3.85),
## record stand (0,-2.15), host (-3.9,2.2), entry corridor
## (x -1.4..1.4) and entry/rest/inspect/chest/gather/counter
## spots. Conservatory garden furniture (+-4.6, z -2.8/-0.9)
## blocks that band, so its low pair sits in the north corners
## (x +-4.95, z -3.95, yaw PI, scale 0.62) clear of the garden
## furniture and under the north wall panels. Built from
## Interiors._room, so props stream with their room
## (room_stream keeps <=2 rooms live): 2 draw calls per dressed
## room, none outdoors. Shared vertex-colour material, shadow
## off, no new lights (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"lebellia_court": [
		["court_queue_token_rack", -5.15, -3.3, PI / 2.0, 0.75, 0.0, Vector3(0.55, 1, 1.1)],
		["court_petition_sorting_table", 5.15, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(0.85, 1, 1.45)],
	],
	"lebellia_exchangehall": [
		["exchange_saffron_sample_vial_rack", -5.15, -3.3, PI / 2.0, 0.75, 0.0, Vector3(0.75, 1, 1.15)],
		["exchange_safe_road_map_table", 5.15, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(0.85, 1, 1.45)],
	],
	"lebellia_foundry": [
		["foundry_bell_tuning_water_basin", -5.15, -3.3, PI / 2.0, 0.75, 0.0, Vector3(0.85, 1, 1.15)],
		["foundry_glass_cane_bundle_rack", 5.15, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(1.05, 1, 1.15)],
	],
	"lebellia_conservatory": [
		["conservatory_unfamiliar_seed_cradle", -4.95, -3.95, PI, 0.62, 0.0, Vector3(1.05, 1, 0.65)],
		["conservatory_petalglass_cloche_stand", 4.95, -3.95, PI, 0.62, 0.0, Vector3(1.0, 1, 0.62)],
	],
	"lebellia_embassyhall": [
		["embassy_greeting_chime_rack", -5.15, -3.3, PI / 2.0, 0.75, 0.0, Vector3(0.72, 1, 1.42)],
		["embassy_guest_gift_shelf", 5.15, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(0.75, 1, 1.05)],
	],
	"lebellia_freighthall": [
		["freight_route_rope_coil_rack", -5.15, -3.3, PI / 2.0, 0.75, 0.0, Vector3(0.75, 1, 1.18)],
		["freight_maker_mark_stencil_cabinet", 5.15, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(0.78, 1, 1.15)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/lebellia_civic_interiors_b5/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "LebelliaCivicB5_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("lebellia_civic_b5_kind", row[0])
		node.set_meta("lebellia_civic_b5_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
