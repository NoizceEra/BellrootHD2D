extends RefCounted
## Lodge interiors batch 2 kit (art/models/lodge_interiors_b2,
## docs/LODGE_INTERIORS_B2_KIT.md) placed inside the six lodges,
## thinnest interior set at 2 bespoke GLBs each after willowmere
## b2 (#271), two keeper/guest-trade props each: Reedmarsh wader
## drying rack + lily tea cart, Amber resin lamp stand + travel
## cloak stand, Glasswater stillwater filter stand + mist vial
## warmer, Emberdeep coal scupper stand + ash-glaze shelf,
## Starfall meteor shard case + open Chorling night-watch perch,
## Last Lantern guest lantern shelf + root-heart quilt rack.
## Local coords: room 12x9, x -6..6, z -4.5 north .. 4.5 entry.
## Batch-1 lodge_interiors pair hug west/east walls, bed NW,
## keeper counter centre-north, hospitality table SE (2.6,1.2);
## b2 pair flanks the entry on the south wall (x +-3.5, z 3.55,
## scale 0.9), entry corridor (x -1.4..1.4, z 1.3..4.5) and
## entry/rest/inspect/chest/gather/counter spots stay clear.
## Built from Interiors._room, room-streamed: 2 draw calls per
## lodge room, none outdoors. Shared vertex-colour material,
## shadow off, no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"lodge_marsh": [
		["marsh_wader_drying_rack", -3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.2)],
		["marsh_lily_tea_cart", 3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.1)],
	],
	"lodge_amber": [
		["amber_resin_lamp_stand", -3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.6, 1, 1.3)],
		["amber_travel_cloak_stand", 3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.3)],
	],
	"lodge_glass": [
		["glass_stillwater_filter_stand", -3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.3)],
		["glass_mist_vial_warmer", 3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.8, 1, 1.5)],
	],
	"lodge_ember": [
		["ember_coal_scupper_stand", -3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.6)],
		["ember_ash_glaze_shelf", 3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.2)],
	],
	"lodge_star": [
		["star_meteor_shard_case", -3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.8, 1, 1.5)],
		["star_night_watch_perch", 3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.4)],
	],
	"lodge_root": [
		["root_guest_lantern_shelf", -3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.2)],
		["root_rootheart_quilt_rack", 3.5, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.2)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/lodge_interiors_b2/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "LodgeB2_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("lodge_b2_kind", row[0])
		node.set_meta("lodge_b2_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
