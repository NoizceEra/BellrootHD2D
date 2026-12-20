extends RefCounted
## Cloudgrove interiors kit batch 2 (art/models/cloudgrove_interiors_b2,
## docs/CLOUDGROVE_INTERIORS_B2_KIT.md) placed inside the real rooms:
## Windwrights' Guild gets banner stand on the north wall, charter
## table centre with a walk ring, meeting perch ring west, feather
## ledger desk east; Reeve's Cottage becomes the skyway office with
## toll desk centre facing entry, route board west, pigeonhole
## cabinet east, lantern rack by the door SW and the open Chorling
## perch SE (never boxed in); Netmender's Cottage gets net frame
## north-east, mending bench west, rope spool rack SW. Owl skyway
## identity, distinct from batch 1 rooms. Local coords: room 12x9,
## x -6..6, z -4.5 north wall .. 4.5 entry. Existing kind furnishings
## (guild tables/crates, home cot NW + table), entry corridor
## (x -1.4..1.4, z 1.3..4.5), entry/rest/inspect/chest/gather spots
## stay clear; colliders on large furniture only (lantern rack and
## Chorling perch none, per kit doc). Built from Interiors._room, so
## props stream with their room: 3-5 draw calls per room, none
## outdoors. Shared vertex-colour material, shadow off, no new
## lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"guild": [
		["guild_banner_stand", 0.0, -3.8, 0.0, 1.0, 0.0, Vector3(2.3, 1, 1.1)],
		["guild_charter_table", 0.0, 0.2, 0.0, 1.0, 0.0, Vector3(2.6, 1, 2.1)],
		["guild_meeting_perch_ring", -4.3, 0.6, 0.0, 1.0, 0.0, Vector3(2.8, 1, 3.1)],
		["guild_feather_ledger_desk", 5.1, -0.2, -PI / 2.0, 1.0, 0.0, Vector3(1.6, 1, 2.3)],
	],
	"reeve": [
		["reeve_skyway_toll_desk", 0.0, -0.2, 0.0, 1.0, 0.0, Vector3(2.4, 1, 1.6)],
		["reeve_route_board", -5.2, 0.2, PI / 2.0, 1.0, 0.0, Vector3(1.0, 1, 3.0)],
		["reeve_pigeonhole_cabinet", 5.2, -0.4, -PI / 2.0, 1.0, 0.0, Vector3(1.1, 1, 2.8)],
		["reeve_lantern_rack", -3.6, 3.4, 0.0, 1.0, 0.0, Vector3.ZERO],
		["sky_chorling_perch_open", 3.9, 3.1, 0.0, 1.0, 0.0, Vector3.ZERO],
	],
	"netmender": [
		["netmender_net_frame", 2.6, -3.85, 0.0, 1.0, 0.0, Vector3(2.6, 1, 1.1)],
		["netmender_mending_bench", -3.4, -0.6, 0.0, 1.0, 0.0, Vector3(2.4, 1, 1.6)],
		["netmender_rope_spool_rack", -5.2, 2.2, PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 2.5)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/cloudgrove_interiors_b2/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CloudgroveB2Interior_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("cloudgrove_b2_interior_kind", row[0])
		node.set_meta("cloudgrove_b2_interior_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
