extends RefCounted
## Lapis/sage interiors batch 21 kit
## (art/models/lapis_sage_interiors_b21,
## docs/LAPIS_SAGE_INTERIORS_B21_KIT.md) placed inside
## cloudgrove_lapis_hearth (Lapis Hearth, hearthkeeper)
## and cloudgrove_sage_house (Sage House, storm-curtain
## weaver), Cloudgrove residential pair at the thinnest
## tier (4 PLAN GLBs each, no b11-b20 6-prop keeper
## kit), six keeper-trade props each, distinct from
## residential furnish (bed/stove|loom/table/benches)
## and thin PLAN+PLAN2 pairs: hearthkeeper supper place
## setting stand (a place for the neighbor), storm
## curtain measure board (blank marks), hearth kettle
## trivet stand, neighbor supper basket shelf, window
## latch tool rack and welcome lamp niche stand; weaver
## Kitefen Silk bolt stand, storm curtain patch frame,
## thread spool sorting stand, curtain hem weight
## bench, needle pin cushion stand and finished
## curtain roll shelf. Local coords: room is 12x9,
## x -6..6, z -4.5 north wall .. 4.5 entry.
## Inner-flank columns x -2.6/+2.6 (z -1.5/0.15/1.85)
## only, leaving wall/north/south gaps free for the
## placement lane. Clear of bed, stove/loom, table,
## benches, thin PLAN+PLAN2 rows, entry corridor and
## entry/rest/inspect/chest/gather/counter spots
## (smoke-asserted). Built from Interiors._room, so
## props stream with their room and bake into the room
## surface via room-props join (#654): no net new
## draws, none outdoors. Shared vertex-colour material,
## shadow off, no new lights (C04.7/C04.8). 2.5D set
## dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"cloudgrove_lapis_hearth": [
		["lapis_supper_place_setting_stand", -2.6, -1.5, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["lapis_storm_curtain_measure_board", 2.6, -1.5, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["lapis_hearth_kettle_trivet_stand", -2.6, 0.15, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["lapis_neighbor_supper_basket_shelf", 2.6, 0.15, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["lapis_window_latch_tool_rack", -2.6, 1.85, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["lapis_welcome_lamp_niche_stand", 2.6, 1.85, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
	],
	"cloudgrove_sage_house": [
		["sage_kitefen_silk_bolt_stand", -2.6, -1.5, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["sage_storm_curtain_patch_frame", 2.6, -1.5, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["sage_thread_spool_sorting_stand", -2.6, 0.15, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["sage_curtain_hem_weight_bench", 2.6, 0.15, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["sage_needle_pin_cushion_stand", -2.6, 1.85, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["sage_finished_curtain_roll_shelf", 2.6, 1.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/lapis_sage_interiors_b21/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "LapisSageB21_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("lapis_sage_b21_kind", row[0])
		node.set_meta("lapis_sage_b21_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
