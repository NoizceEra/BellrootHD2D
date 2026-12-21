extends RefCounted
## Lebellia civic interiors batch 7 kit
## (art/models/lebellia_civic_interiors_b7,
## docs/LEBELLIA_CIVIC_INTERIORS_B7_KIT.md) placed inside the
## b4-trio rooms queued after cloudgrove b8 (4 bespoke b4 props
## each + thin PLAN/PLAN2 pairs), six keeper-trade props each,
## distinct from existing bespoke, thin-room and code furniture:
## Charter Hall charter ribbon bench, road repair model table,
## visitor cloak peg rail, expedition ration crate stack,
## charter amendment slate stand and neighbor bell rope frame;
## Rootsong Reading Hall two-witness binding press, doubt
## margin note board, rootsong listening horn stand, fragile
## page drying rack, owl perch reading ladder and blank shelf
## promise cabinet. Local coords: room is 12x9, x -6..6,
## z -4.5 north wall .. 4.5 entry. Guildhall north/south
## corners (+-4.9,+-3.85) + west wall z -2.7/1.3 (east wall
## already notice board/queue rope/chest/fern); archive north
## row x -5.0/3.35/4.95 z -3.85, side walls z -1.95/-2.3,
## SW corner. Clear of b4 south/north props, thin PLAN/PLAN2
## pairs, record stand (0,-2), host (-3.9,2.2), code tables/
## benches/bookshelves/ferns/lanterns, entry corridor
## (x -1.4..1.4) and entry/rest/inspect/chest/gather/counter
## spots. Built from Interiors._room, so props stream with
## their room (room_stream keeps <=2 rooms live): 6 draw calls
## per dressed room, none outdoors. Shared vertex-colour
## material, shadow off, no new lights (C04.7/C04.8).
## 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"lebellia_guildhall": [
		["guild_charter_ribbon_bench", -4.9, -3.85, 0.0, 0.65, 0.0, Vector3(1.2, 1, 0.85)],
		["guild_road_repair_model_table", 4.9, -3.85, 0.0, 0.65, 0.0, Vector3(1.24, 1, 0.75)],
		["guild_visitor_cloak_peg_rail", -5.2, -2.7, PI / 2.0, 0.65, 0.0, Vector3(0.77, 1, 1.11)],
		["guild_expedition_ration_crate_stack", -5.2, 1.3, PI / 2.0, 0.6, 0.0, Vector3(0.62, 1, 1.07)],
		["guild_charter_amendment_slate_stand", -4.9, 3.85, 0.0, 0.6, 0.0, Vector3(1.21, 1, 0.7)],
		["guild_neighbor_bell_rope_frame", 4.9, 3.85, 0.0, 0.6, 0.0, Vector3(1.18, 1, 0.78)],
	],
	"lebellia_archive": [
		["archive_two_witness_binding_press", -5.0, -3.85, 0.0, 0.6, 0.0, Vector3(1.11, 1, 0.77)],
		["archive_doubt_margin_note_board", 3.35, -3.85, 0.0, 0.6, 0.0, Vector3(1.14, 1, 0.58)],
		["archive_rootsong_listening_horn_stand", 4.95, -3.85, 0.0, 0.55, 0.0, Vector3(1.08, 1, 0.64)],
		["archive_fragile_page_drying_rack", -5.2, -1.95, PI / 2.0, 0.65, 0.0, Vector3(0.65, 1, 1.31)],
		["archive_owl_perch_reading_ladder", 5.2, -2.3, -PI / 2.0, 0.65, 0.0, Vector3(0.65, 1, 1.02)],
		["archive_blank_shelf_promise_cabinet", -4.9, 3.85, 0.0, 0.6, 0.0, Vector3(1.08, 1, 0.64)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/lebellia_civic_interiors_b7/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "LebelliaCivicB7_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("lebellia_civic_b7_kind", row[0])
		node.set_meta("lebellia_civic_b7_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
