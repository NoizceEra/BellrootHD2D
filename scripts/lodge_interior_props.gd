extends RefCounted
## Six-lodges interiors kit (art/models/lodge_interiors,
## docs/LODGE_INTERIORS_KIT.md) placed inside the real lodge rooms,
## two keeper-trade props each: Reedmarsh plank rack + stew hearth,
## Amber vane workbench + chime rack, Glasswater brewing stand +
## vial cabinet, Emberdeep kiln toolrack + tonic crates, Starfall
## chart desk + wind orrery, Last Lantern lantern wall + shard lamp
## bench. Local coords: room is 12x9, x -6..6, z -4.5 north wall
## .. 4.5 entry. Existing furnishings (bed NW, keeper counter
## centre-north, hospitality table SE, rug centre), entry corridor
## (x -1.4..1.4, z 1.3..4.5), rest/inspect/chest/gather/counter
## spots all stay clear; props sit on the west/east walls with
## per-lodge offsets. Built from Interiors._room, so props stream
## with their room (room_stream keeps <=2 rooms live): 2 draw calls
## per lodge room, none outdoors. Shared vertex-colour material,
## shadow off, no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"lodge_marsh": [
		["marsh_plank_rack", -5.15, 0.9, PI / 2.0, 1.0, 0.0, Vector3(1.2, 1, 2.6)],
		["marsh_stew_hearth", 5.05, -0.4, -PI / 2.0, 1.0, 0.0, Vector3(1.7, 1, 2.3)],
	],
	"lodge_amber": [
		["amber_vane_workbench", 5.05, 0.15, -PI / 2.0, 1.0, 0.0, Vector3(1.7, 1, 2.5)],
		["amber_chime_rack", -5.15, 1.35, PI / 2.0, 1.0, 0.0, Vector3(1.4, 1, 2.7)],
	],
	"lodge_glass": [
		["glass_brewing_stand", -5.15, 0.25, PI / 2.0, 1.0, 0.0, Vector3(1.4, 1, 2.8)],
		["glass_vial_cabinet", 5.15, -1.0, -PI / 2.0, 1.0, 0.0, Vector3(1.5, 1, 2.2)],
	],
	"lodge_ember": [
		["ember_kiln_toolrack", 5.15, -0.9, -PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 2.6)],
		["ember_tonic_crates", -5.1, 0.9, PI / 2.0, 1.0, 0.0, Vector3(1.5, 1, 2.7)],
	],
	"lodge_star": [
		["star_chart_desk", -5.05, 1.3, PI / 2.0, 1.0, 0.0, Vector3(1.7, 1, 2.3)],
		["star_wind_orrery", 5.1, 0.1, -PI / 2.0, 1.0, 0.0, Vector3(1.6, 1, 2.3)],
	],
	"lodge_root": [
		["root_lantern_wall", 5.15, 0.3, -PI / 2.0, 1.0, 0.0, Vector3(1.4, 1, 2.7)],
		["root_shard_lamp_bench", -5.05, 0.4, PI / 2.0, 1.0, 0.0, Vector3(1.7, 1, 2.3)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/lodge_interiors/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "LodgeInterior_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("lodge_interior_kind", row[0])
		node.set_meta("lodge_interior_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
