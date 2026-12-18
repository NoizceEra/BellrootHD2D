extends RefCounted
## Chimecross interiors kit (art/models/chimecross_interiors,
## docs/CHIMECROSS_INTERIORS_KIT.md) placed inside the real rooms:
## the Drowsy Lily inn dressed as the village common room (hearth
## NE, long table SW under the lantern chandelier, mailbox cubbies
## on the east wall, rain window seat under the centre window),
## Bramble's storeroom counter shelves, Tansy's kettle stove beside
## the forge, Puddle's hanging herb rack over the brew floor, the
## miller's quilt bed in the mill house, and the Bellkeeper
## Cottage home corner (Wren's desk, picture-book stand, Chorling
## cushion nest — an open home offered, never a cage).
## Local coords: room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. Entry corridor (x -1.4..1.4, z 1.3..4.5), rest/inspect
## spots, innkeeper/clerk/apprentice/brewhand/miller NPC discs and
## the cottage player-furnishing slots all stay clear; colliders
## on large furniture only. Built from Interiors._room, so props
## stream with their room (room_stream keeps <=2 rooms live):
## <=5 draw calls in the inn, 1-3 elsewhere, none outdoors.
## Shared vertex-colour material, shadow off, no new lights
## (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"inn": [
		["inn_hearth_fireplace", 4.55, -3.85, 0.0, 0.95, 0.0, Vector3(2.7, 1, 1.1)],
		["rain_window_seat", 0.25, -3.9, 0.0, 1.0, 0.0, Vector3.ZERO],
		["inn_mailbox_cubby_wall", 5.6, 0.2, -PI / 2.0, 1.0, 0.0, Vector3.ZERO],
		["inn_long_table_benches", -3.9, 2.0, 0.0, 1.0, 0.0, Vector3(3.0, 1, 1.9)],
		["inn_lantern_chandelier", -3.9, 2.0, 0.0, 1.0, 1.05, Vector3.ZERO],
	],
	"store": [
		["inn_counter_shelves", -1.9, -3.85, 0.0, 1.0, 0.0, Vector3(2.8, 1, 1.2)],
	],
	"smithy": [
		["kettle_stove", 0.2, -3.85, 0.0, 1.0, 0.0, Vector3(2.0, 1, 1.1)],
	],
	"brewery": [
		["hanging_herb_rack", 1.8, -3.95, 0.0, 1.0, 0.0, Vector3.ZERO],
	],
	"mill": [
		["inn_bed_quilt", 4.4, -0.2, -PI / 2.0, 1.0, 0.0, Vector3(1.9, 1, 2.9)],
	],
	"bellkeeper_cottage": [
		["picture_book_stand", -4.6, 3.4, 0.0, 1.0, 0.0, Vector3.ZERO],
		["chorling_cushion_nest", -2.5, 3.2, 0.0, 1.0, 0.0, Vector3.ZERO],
		["wren_desk_drawer", 3.0, 3.3, 0.0, 1.0, 0.0, Vector3(2.5, 1, 1.4)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/chimecross_interiors/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "ChimecrossInterior_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("chimecross_interior_kind", row[0])
		node.set_meta("chimecross_interior_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
