extends RefCounted
## Willowmere interiors batch 2 kit
## (art/models/willowmere_interiors_b2,
## docs/WILLOWMERE_INTERIORS_B2_KIT.md) placed inside the six
## Willowmere rooms, the next thinnest interior set at 2 bespoke
## GLBs each after cloudgrove b3 (#257) + smithy/rootways (#259),
## two area-specific props each: Reedmarket Rest peat-tea urn stand
## + open Chorling perch, Willow Archive flood-mark pole + shell
## tablet press, Reedsmith Cottage lantern braid rack + reed bundle
## sorter, Heron House egg warming basket stand + marsh herb drying
## rack, Quay Keeper's Hut mooring rope coil stand + tide bell
## frame, Sedgewater Seed Kiosk seed winnowing tray stand + sprout
## nursery rack. Local coords: room is 12x9, x -6..6, z -4.5 north
## wall .. 4.5 entry. Existing bespoke GLBs (willowmere_interiors
## pair per room), kind furnishings (inn beds/table, archive
## shelves x +-4.5, row/quay north bed-loom/hearth/oars tables,
## sedge counter/shelf/stool), entry corridor (x -1.4..1.4,
## z 1.3..4.5) and entry/rest/inspect/chest/gather/counter spots
## (incl. reedmarket (2.8,-1.2) and sedge (-3.4,-1.7)) all stay
## clear: reedmarket pair hugs SW/SE walls, archive/heron pairs
## flank the entry on the south wall, row_reed/quay pairs hug the
## side walls, sedge pair takes the west wall + south-west wall.
## Built from Interiors._room, so props stream with their room
## (room_stream keeps <=2 rooms live): 2 draw calls per dressed
## room, none outdoors. Shared vertex-colour material, shadow off,
## no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"willow_reedmarket": [
		["reedmarket_peat_tea_urn_stand", -5.1, 3.15, PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 2.0)],
		["reedmarket_open_chorling_perch", 5.1, 3.15, -PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 2.0)],
	],
	"willow_archive": [
		["archive_flood_mark_pole", -3.3, 3.55, 0.0, 0.9, 0.0, Vector3(1.8, 1, 1.3)],
		["archive_shell_tablet_press", 3.3, 3.55, 0.0, 0.9, 0.0, Vector3(1.9, 1, 1.5)],
	],
	"willow_row_reed": [
		["reedsmith_lantern_braid_rack", -5.15, 0.6, PI / 2.0, 0.9, 0.0, Vector3(1.2, 1, 2.0)],
		["reedsmith_reed_bundle_sorter", 5.15, 0.6, -PI / 2.0, 0.9, 0.0, Vector3(1.4, 1, 1.9)],
	],
	"willow_row_heron": [
		["heron_egg_warming_basket_stand", -3.6, 3.55, 0.0, 0.9, 0.0, Vector3(1.8, 1, 1.3)],
		["heron_marsh_herb_drying_rack", 3.6, 3.55, 0.0, 0.9, 0.0, Vector3(2.0, 1, 1.2)],
	],
	"willow_quay_hut": [
		["quay_mooring_rope_coil_stand", -5.15, 0.7, PI / 2.0, 0.9, 0.0, Vector3(1.3, 1, 1.8)],
		["quay_tide_bell_frame", 5.15, 0.7, -PI / 2.0, 0.9, 0.0, Vector3(1.3, 1, 1.9)],
	],
	"willow_sedge_kiosk": [
		["sedge_seed_winnowing_tray_stand", -5.15, 1.6, PI / 2.0, 0.9, 0.0, Vector3(1.7, 1, 1.9)],
		["sedge_sprout_nursery_rack", -3.4, 3.55, 0.0, 0.9, 0.0, Vector3(2.0, 1, 1.2)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/willowmere_interiors_b2/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "WillowmereB2_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("willowmere_b2_kind", row[0])
		node.set_meta("willowmere_b2_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
