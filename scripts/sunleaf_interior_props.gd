extends RefCounted
## Sunleaf satellites kit (art/models/sunleaf_satellites) placed
## inside the real rooms: Sunleaf Tailor gets pattern wall north,
## cutting table centre, dress forms east; Reedwatch House its
## rising-water bells NW, reed screen west, keeper desk east;
## Amber Seedbank seed sorting NW, seed vault NE, germination
## trays centre between the greenhouse beds; and one rootway
## signature each for bramble (seedroot arch NW), sky (gallery
## rail NE) and fen (tide cellar shelf north centre). Each room
## reads as its place and people, no repeated arrangement. Local
## coords: room 12x9, x -6..6, z -4.5 north wall .. 4.5 entry.
## Existing kind furnishings (atelier tables/panels, bellhouse
## bells/plinth, greenhouse beds x +-4.8, hinterland root
## columns/signs), entry corridor (x -1.4..1.4, z 1.3..4.5),
## entry/rest/inspect/chest/gather spots stay clear; colliders on
## the large furniture. Built from Interiors._room, so props
## stream with their room: 1-3 draw calls per room, none outdoors.
## Shared vertex-colour material, shadow off, no new lights
## (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"sunleaf_tailor": [
		["sunleaf_pattern_wall", 0.0, -3.95, 0.0, 1.0, 0.0, Vector3(2.6, 1, 0.9)],
		["sunleaf_cutting_table", 0.0, 0.3, 0.0, 1.0, 0.0, Vector3(2.5, 1, 1.7)],
		["sunleaf_dress_forms", 5.15, 0.9, -PI / 2.0, 1.0, 0.0, Vector3(1.4, 1, 3.3)],
	],
	"reedwatch_house": [
		["reedwatch_water_bells", -3.2, -3.8, 0.0, 1.0, 0.0, Vector3(3.0, 1, 1.2)],
		["reedwatch_reed_screen", -5.25, 0.8, PI / 2.0, 1.0, 0.0, Vector3(1.2, 1, 2.3)],
		["reedwatch_keeper_desk", 4.3, 0.9, -PI / 2.0, 1.0, 0.0, Vector3(1.5, 1, 1.9)],
	],
	"amber_seedbank": [
		["amber_seed_sorting", -3.1, -3.8, 0.0, 1.0, 0.0, Vector3(3.2, 1, 1.2)],
		["amber_seed_vault", 3.0, -3.75, 0.0, 1.0, 0.0, Vector3(2.4, 1, 1.5)],
		["amber_germination_trays", 0.0, 0.2, 0.0, 1.0, 0.0, Vector3(2.8, 1, 1.6)],
	],
	"bramble_rootway": [
		["bramble_seedroot_arch", -2.8, -3.7, 0.0, 1.0, 0.0, Vector3(2.8, 1, 1.4)],
	],
	"sky_rootway": [
		["sky_root_gallery_rail", 2.8, -3.75, 0.0, 1.0, 0.0, Vector3(2.8, 1, 1.5)],
	],
	"fen_rootway": [
		["fen_tide_cellar_shelf", 0.0, -3.75, 0.0, 1.0, 0.0, Vector3(2.8, 1, 1.4)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/sunleaf_satellites/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "SunleafInterior_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("sunleaf_interior_kind", row[0])
		node.set_meta("sunleaf_interior_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
