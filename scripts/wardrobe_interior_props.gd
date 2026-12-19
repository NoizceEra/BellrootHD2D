extends RefCounted
## Wardrobe kit (art/models/wardrobe, docs/WARDROBE_KIT.md) placed
## inside the real Chimecross dressing rooms, two garment props
## each, room-specific: Sunleaf Tailor gets the bell-trim cloak
## rack + festival sash stand on its west wall (dress forms already
## east), the Drowsy Lily inn a rain-cape stand by the beds and a
## boot display by the entry-side east wall, Bramble's storeroom a
## hat stand + scarf carousel as shop dressing, Bellkeeper Cottage
## the open Chorling cloak perch (never caged) + glove tree, Puddle's
## brewhouse an apron rail + mitten basket for the brewhands, and
## the Mill House a belt-coil table + shawl frame. Local coords:
## room is 12x9, x -6..6, z -4.5 north wall .. 4.5 entry. Existing
## furnishings (tailor pattern wall/cutting table/dress forms/
## atelier tables, inn beds/hearth/long table/mailbox, store
## counter/crates/shelves, cottage cot/desk/nest, brewery vats/
## barrels, mill stone/sacks/quilt bed), entry corridor
## (x -1.4..1.4, z 1.3..4.5), entry/rest/inspect/chest/gather/
## counter spots and keeper NPC discs all stay clear; props hug
## the west/east walls at scale 0.85-0.9. Built from
## Interiors._room, so props stream with their room (room_stream
## keeps <=2 rooms live): 2 draw calls per dressed room, none
## outdoors. Shared vertex-colour material, shadow off, no new
## lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"sunleaf_tailor": [
		["cloak_rack_bell_trim", -5.1, 0.3, PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.8)],
		["festival_sash_stand", -5.15, 2.55, PI / 2.0, 0.85, 0.0, Vector3(1.4, 1, 1.7)],
	],
	"inn": [
		["rain_cape_stand", -5.1, -0.6, PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.8)],
		["boot_pair_display", 5.1, 2.9, -PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.8)],
	],
	"store": [
		["hat_stand_wide_brim", -5.1, 0.6, PI / 2.0, 0.9, 0.0, Vector3(1.4, 1, 1.7)],
		["scarf_carousel", 5.1, -0.7, -PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.7)],
	],
	"bellkeeper_cottage": [
		["chorling_cloak_perch", -5.1, 0.7, PI / 2.0, 0.9, 0.0, Vector3(1.4, 1, 1.6)],
		["glove_tree", 5.1, 0.9, -PI / 2.0, 0.9, 0.0, Vector3(1.4, 1, 1.6)],
	],
	"brewery": [
		["apron_rail", -5.1, 0.4, PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.8)],
		["mitten_basket", -5.1, 2.9, PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.7)],
	],
	"mill": [
		["belt_coil_display", -5.1, 0.9, PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.8)],
		["shawl_frame", 5.1, 2.9, -PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.8)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/wardrobe/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "WardrobeInterior_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("wardrobe_interior_kind", row[0])
		node.set_meta("wardrobe_interior_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
