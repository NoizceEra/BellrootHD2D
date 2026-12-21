extends RefCounted
## Netmender/reedwatch interiors batch 13 kit
## (art/models/netmender_reedwatch_interiors_b13,
## docs/NETMENDER_REEDWATCH_INTERIORS_B13_KIT.md) placed
## inside netmender and reedwatch_house (both 7-PLAN-GLB
## tier queued by amber/dewdrift b11 and driftglass/
## moonweave b12), six keeper-trade props each, distinct
## from existing bespoke and code furniture: Netmender's
## Cottage cloud-catch sorting trays, chorling nap
## hammock, still-deciding throw-back chute, float and
## sinker cabinet, knot practice board and straw-hat peg
## rail (Tassel); Reedwatch House fourth bell cradle,
## runner path board, runner gear stand, shallows splash
## basin, reed-rattle listener and traveller home board
## (Pondlet/Rill). Local coords: room is 12x9, x -6..6,
## z -4.5 north wall .. 4.5 entry. Netmender: inner
## flanks (-2.7,-1.9 / 2.7,-2.15 / +-2.7,1.7), narrow
## side-gap frames (-5.3,-1.45 / 5.3,-0.75). Reedwatch:
## inner flanks (-2.45/2.45,-2.2 / +-2.7,1.7), side-gap
## frames (-5.3,-0.75 / 5.3,-1.9). Clear of cloudgrove
## b2/sunleaf rows, thin PLAN+PLAN2 rows, cot/table/bell
## posts/plinth/shelves, entry corridor and entry/rest/
## inspect/chest/gather/counter/resident spots. Built
## from Interiors._room, so props stream with their room
## and bake into the room surface via room-props join
## (#654): no net new draws, none outdoors. Shared
## vertex-colour material, shadow off, no new lights
## (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"netmender": [
		["netmender_cloudcatch_sorting_trays", -2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["netmender_chorling_nap_hammock", 2.7, -2.15, 0.0, 0.6, 0.0, Vector3(1.05, 1, 0.75)],
		["netmender_throwback_chute", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["netmender_float_sinker_cabinet", 2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.05, 1, 0.7)],
		["netmender_knot_practice_board", -5.3, -1.45, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["netmender_strawhat_peg_rail", 5.3, -0.75, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
	],
	"reedwatch_house": [
		["reedwatch_fourth_bell_cradle", -2.45, -2.2, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["reedwatch_runner_path_board", 2.45, -2.2, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["reedwatch_runner_gear_stand", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.65)],
		["reedwatch_shallows_splash_basin", 2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.0, 1, 0.85)],
		["reedwatch_reed_rattle_listener", -5.3, -0.75, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["reedwatch_traveller_home_board", 5.3, -1.9, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/netmender_reedwatch_interiors_b13/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "NetmenderReedwatchB13_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("netmender_reedwatch_b13_kind", row[0])
		node.set_meta("netmender_reedwatch_b13_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
