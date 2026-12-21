extends RefCounted
## Willowmere interiors batch 3 kit
## (art/models/willowmere_interiors_b3,
## docs/WILLOWMERE_INTERIORS_B3_KIT.md) placed inside the six
## Willowmere rooms, two area-specific props each, distinct from
## the willowmere_interiors and willowmere_interiors_b2 pairs
## already there: Reedmarket Rest shell-polish bench + marsh-map
## scroll rack, Willow Archive tide-chart drafting table +
## shell-ink grinding stand, Reedsmith Cottage reed dye vat
## stand + shell-button press, Heron House reed fishing creel
## stand + feather-quill writing desk, Quay Keeper's Hut
## lantern-oil barrel rack + sailcloth mending frame, Sedgewater
## Seed Kiosk seed-label press + marsh-water sampling stand.
## Local coords: room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. The b1/b2 pairs, kind furnishings (inn beds/table,
## archive shelves x +-4.5 + globe, row/quay north bed-loom/
## hearth/oars tables, sedge counter/shelf/stool, swamp crate/
## barrel/jars, north-wall shelves x +-1.8 z -4.2) already claim
## the side and south walls, so eleven props take the free
## north-wall band (z -3.05..-3.2, scale 0.85) in the gaps
## between beds, shelves and north tables; the sedge sampling
## stand takes the free mid-east floor. Entry corridor
## (x -1.4..1.4, z 1.3..4.5) and entry/rest/inspect/chest/
## gather/counter spots (incl. reedmarket (2.8,-1.2) and sedge
## (-3.4,-1.7)) all stay clear. Built from Interiors._room, so
## props stream with their room (room_stream keeps <=2 rooms
## live): 2 draw calls per dressed room, none outdoors. Shared
## vertex-colour material, shadow off, no new lights
## (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"willow_reedmarket": [
		["reedmarket_shell_polish_bench", 0.2, -3.15, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.25)],
		["reedmarket_marsh_map_scroll_rack", 3.35, -3.2, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.15)],
	],
	"willow_archive": [
		["archive_tide_chart_drafting_table", -2.6, -3.1, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.45)],
		["archive_shell_ink_grinding_stand", 0.55, -3.15, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.2)],
	],
	"willow_row_reed": [
		["reedsmith_reed_dye_vat_stand", -2.0, -3.15, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.25)],
		["reedsmith_shell_button_press", 2.1, -3.15, 0.0, 0.85, 0.0, Vector3(1.75, 1, 1.15)],
	],
	"willow_row_heron": [
		["heron_reed_fishing_creel_stand", -2.05, -3.15, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.2)],
		["heron_feather_quill_writing_desk", 2.05, -3.1, 0.0, 0.85, 0.0, Vector3(1.75, 1, 1.45)],
	],
	"willow_quay_hut": [
		["quay_lantern_oil_barrel_rack", -2.0, -3.15, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.15)],
		["quay_sailcloth_mending_frame", 2.1, -3.15, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.2)],
	],
	"willow_sedge_kiosk": [
		["sedge_seed_label_press", 0.0, -3.05, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.5)],
		["sedge_marsh_water_sampling_stand", 3.6, 1.4, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.05)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/willowmere_interiors_b3/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "WillowmereB3_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("willowmere_b3_kind", row[0])
		node.set_meta("willowmere_b3_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
