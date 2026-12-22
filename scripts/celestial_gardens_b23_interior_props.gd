extends RefCounted
## Celestial/gardens interiors batch 23 kit
## (art/models/celestial_gardens_interiors_b23,
## docs/CELESTIAL_GARDENS_INTERIORS_B23_KIT.md) placed
## inside cloudgrove_celestial_harbor (Celestial
## Harbor, sky-owl skyport) and
## cloudgrove_hanging_gardens (Hanging Gardens, sky
## gardens), documented next slice after b22
## aerie/windwright (#765), thinnest tier (4 PLAN GLBs
## each, no b11-b22 6-prop keeper kit), six
## keeper-trade props each, distinct from harbor
## furnish (cargo/planter north pair, dispatch desk,
## benches) and thin PLAN+PLAN2 pairs: harbor blank
## star chart table, mooring cleat stand (blank berth
## tags), signal lantern rack, blank cargo manifest
## shelf, keeper perch stand and docking fender
## stand; gardens blank seed packet cabinet, vine
## training frame, watering can stand, harvest basket
## shelf, pruning tool board and compost-tea barrel.
## Local coords: room is 12x9, x -6..6, z -4.5 north
## wall .. 4.5 entry. Inner-flank columns x -2.6/+2.6
## at z -1.35/0.0/2.15 (rows nudged from b22's
## -1.5/0.0/2.05 so footprints clear the gardens
## north planters and the benches at z 1.4), leaving
## wall/north/south gaps free for the placement lane.
## Clear of dispatch desk, cargo/planters, benches,
## thin PLAN+PLAN2 rows, entry corridor and
## entry/rest/inspect/chest/gather/counter/supply
## spots (smoke-asserted). Built from Interiors._room,
## so props stream with their room and bake into the
## room surface via room-props join (#654): no net new
## draws, none outdoors. Shared vertex-colour material,
## shadow off, no new lights (C04.7/C04.8). 2.5D set
## dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"cloudgrove_celestial_harbor": [
		["celestial_star_chart_table", -2.6, -1.35, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["celestial_mooring_cleat_stand", 2.6, -1.35, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["celestial_signal_lantern_rack", -2.6, 0.0, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["celestial_cargo_manifest_shelf", 2.6, 0.0, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["celestial_keeper_perch_stand", -2.6, 2.15, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["celestial_docking_fender_stand", 2.6, 2.15, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
	"cloudgrove_hanging_gardens": [
		["gardens_seed_packet_cabinet", -2.6, -1.35, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["gardens_vine_training_frame", 2.6, -1.35, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["gardens_watering_can_stand", -2.6, 0.0, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["gardens_harvest_basket_shelf", 2.6, 0.0, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["gardens_pruning_tool_board", -2.6, 2.15, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["gardens_compost_tea_barrel", 2.6, 2.15, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/celestial_gardens_interiors_b23/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CelestialGardensB23_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("celestial_gardens_b23_kind", row[0])
		node.set_meta("celestial_gardens_b23_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
