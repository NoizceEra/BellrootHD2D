extends RefCounted
## Aerie/windwright interiors batch 22 kit
## (art/models/aerie_windwright_interiors_b22,
## docs/AERIE_WINDWRIGHT_INTERIORS_B22_KIT.md) placed
## inside cloudgrove_aerie_commons (Aerie Commons,
## communal sky-owl gathering/perch commons) and
## cloudgrove_windwright_exchange (Windwright
## Exchange, windwrights' trade), Cloudgrove civic
## pair, documented next slice after b21 lapis/sage
## (#757), thinnest tier (4 PLAN GLBs each, no b11-b21
## 6-prop keeper kit), six keeper-trade props each,
## distinct from civic furnish (dispatch desk,
## benches/stalls) and thin PLAN+PLAN2 pairs: commons
## shared perch roster stand (blank tags), communal
## kettle/tea stand, message kite drop basket, guest
## perch cushion shelf, commons notice easel (blank
## notices) and lost-feather return tray; windwright
## sailcloth bolt stand, wind-vane calibration bench
## (blank marks), rigging knot sample board, bridge
## crew tool stand, blank charter scroll shelf and
## brass wind gauge cradle (blank dial). Local coords:
## room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. Inner-flank columns x -2.6/+2.6 at
## z -1.5/0.0/2.05 (rows nudged from b21's
## -1.5/0.15/1.85 so footprints clear the civic
## benches at z 0.8/1.3), leaving wall/north/south
## gaps free for the placement lane. Clear of dispatch
## desk, benches, stalls, thin PLAN+PLAN2 rows, entry
## corridor and entry/rest/inspect/chest/gather/
## counter/supply spots (smoke-asserted). Built from
## Interiors._room, so props stream with their room
## and bake into the room surface via room-props join
## (#654): no net new draws, none outdoors. Shared
## vertex-colour material, shadow off, no new lights
## (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"cloudgrove_aerie_commons": [
		["aerie_perch_roster_stand", -2.6, -1.5, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["aerie_commons_notice_easel", 2.6, -1.5, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["aerie_communal_kettle_tea_stand", -2.6, 0.0, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["aerie_guest_perch_cushion_shelf", 2.6, 0.0, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["aerie_message_kite_drop_basket", -2.6, 2.05, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["aerie_lost_feather_return_tray", 2.6, 2.05, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
	],
	"cloudgrove_windwright_exchange": [
		["windwright_sailcloth_bolt_stand", -2.6, -1.5, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["windwright_rigging_knot_sample_board", 2.6, -1.5, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["windwright_vane_calibration_bench", -2.6, 0.0, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["windwright_charter_scroll_shelf", 2.6, 0.0, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["windwright_bridge_crew_tool_stand", -2.6, 2.05, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["windwright_wind_gauge_cradle", 2.6, 2.05, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/aerie_windwright_interiors_b22/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "AerieWindwrightB22_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("aerie_windwright_b22_kind", row[0])
		node.set_meta("aerie_windwright_b22_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
