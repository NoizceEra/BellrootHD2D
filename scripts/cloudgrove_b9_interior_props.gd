extends RefCounted
## Cloudgrove interiors batch 9 kit
## (art/models/cloudgrove_interiors_b9,
## docs/CLOUDGROVE_INTERIORS_B9_KIT.md) placed inside the
## next thinnest-tier rooms after lebellia b7 (6 PLAN GLB
## each: hinterland b2 side walls + cloudgrove b5 north
## pair), six keeper-trade props each, distinct from
## existing bespoke and code furniture: Aetherfern
## Windhouse bridle line tension rack, gust ribbon dye vat,
## spar steam box, tail feather sorting tray, anchor knot
## practice post and current-return chart easel; Starweft
## Lens Tower lens polishing turntable, starweft thread
## spool cabinet, eclipse shutter crank stand, dew-point
## hygrometer post, constellation naming slate rack and
## counterweight chain hoist frame. Local coords: room is
## 12x9, x -6..6, z -4.5 north wall .. 4.5 entry. Both
## rooms: north corners (+-4.9,-3.9 scale 0.65), north
## side-wall segments (+-5.2,-2.3), south flanks
## (+-5.2,3.95 scale 0.55). Clear of b2 side props/b5
## north pair, atelier tables/sail panels, observatory
## lens/barrels, entry corridor (x -1.4..1.4) and
## entry/rest/inspect/chest/gather/counter/resident
## (-3.55,2.65)/rootway grate (3,2.15) spots. Built from
## Interiors._room, so props stream with their room
## (room_stream keeps <=2 rooms live): 6 draw calls per
## dressed room, none outdoors. Shared vertex-colour
## material, shadow off, no new lights (C04.7/C04.8).
## 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"aether_windhouse": [
		["aether_bridle_line_tension_rack", -4.9, -3.9, 0.0, 0.65, 0.0, Vector3(1.31, 1, 0.7)],
		["aether_current_return_chart_easel", 4.9, -3.9, 0.0, 0.65, 0.0, Vector3(1.31, 1, 0.76)],
		["aether_gust_ribbon_dye_vat", -5.2, -2.3, PI / 2.0, 0.6, 0.0, Vector3(0.86, 1, 1.07)],
		["aether_spar_steam_box", 5.2, -2.3, -PI / 2.0, 0.6, 0.0, Vector3(0.69, 1, 1.19)],
		["aether_tail_feather_sorting_tray", -5.2, 3.95, PI / 2.0, 0.55, 0.0, Vector3(0.72, 1, 1.02)],
		["aether_anchor_knot_practice_post", 5.2, 3.95, -PI / 2.0, 0.55, 0.0, Vector3(0.73, 1, 0.91)],
	],
	"starweft_lens": [
		["starweft_lens_polishing_turntable", -4.9, -3.9, 0.0, 0.65, 0.0, Vector3(1.2, 1, 0.82)],
		["starweft_thread_spool_cabinet", 4.9, -3.9, 0.0, 0.65, 0.0, Vector3(1.17, 1, 0.7)],
		["starweft_eclipse_shutter_crank_stand", -5.2, -2.3, PI / 2.0, 0.6, 0.0, Vector3(0.7, 1, 1.18)],
		["starweft_dewpoint_hygrometer_post", 5.2, -2.3, -PI / 2.0, 0.65, 0.0, Vector3(0.84, 1, 1.05)],
		["starweft_constellation_naming_slate_rack", -5.2, 3.95, PI / 2.0, 0.55, 0.0, Vector3(0.6, 1, 1.11)],
		["starweft_counterweight_chain_hoist_frame", 5.2, 3.95, -PI / 2.0, 0.55, 0.0, Vector3(0.68, 1, 1.14)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/cloudgrove_interiors_b9/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CloudgroveB9_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("cloudgrove_b9_kind", row[0])
		node.set_meta("cloudgrove_b9_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
