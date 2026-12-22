extends RefCounted
## Hearth/marsh interiors batch 16 kit
## (art/models/hearth_marsh_interiors_b16,
## docs/HEARTH_MARSH_INTERIORS_B16_KIT.md) placed inside
## lebellia_hearth (The Hearthroot Inn, Lebellia rat/owl
## civic inn, 8 PLAN GLBs) and lodge_marsh (Reedmarsh
## Lodge, marsh lodge, 10 PLAN GLBs -- b15 doc said
## 8-tier, audit corrected), six keeper-trade props each,
## distinct from existing bespoke and code furniture:
## Hearthroot lantern ladder stand, soup tureen warmer,
## boot warming rail, cider barrel cradle, mending basket
## stand and room key board cabinet (blank tags, one room
## let tonight); Reedmarsh plank float gauge (blank water
## marks), stew spice bench, footbridge brace rack with
## bark bundles, rain barrel dipper, cattail candle stand
## and tide chart easel (blank, three water lines). Local
## coords: room is 12x9, x -6..6, z -4.5 north wall ..
## 4.5 entry. Hearth: inner flanks (-2.7,-1.5 clear of
## the three beds / 2.7,-1.9 / -2.7,1.7), SE pocket
## (2.7,2.6 between south bench and road-home board),
## west side gap (-5.3,1.75 between flowers and fern),
## north gap (-0.7,-3.85 between beds and teacup shelf).
## Marsh: inner flanks (+-2.7,-1.9 / -2.7,1.7), SE pocket
## (2.55,2.55 south of the table), east side gap
## (5.3,1.35 between stew hearth and reed sorter), north
## gap (1.7,-3.9 between keeper and root press). Clear of
## beds, hospitality table/patrons, counter/keeper, host,
## thin PLAN+PLAN2 rows, entry corridor and entry/rest/
## inspect/chest/gather/counter spots. Built from
## Interiors._room, so props stream with their room and
## bake into the room surface via room-props join (#654):
## no net new draws, none outdoors. Shared vertex-colour
## material, shadow off, no new lights (C04.7/C04.8).
## 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"lebellia_hearth": [
		["hearth_lantern_ladder_stand", -2.7, -1.5, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["hearth_soup_tureen_warmer", 2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["hearth_boot_warming_rail", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["hearth_cider_barrel_cradle", 2.7, 2.6, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["hearth_mending_basket_stand", -5.3, 1.75, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["hearth_key_board_cabinet", -0.7, -3.85, 0.0, 0.6, 0.0, Vector3(0.8, 1, 0.65)],
	],
	"lodge_marsh": [
		["marsh_plank_float_gauge", -2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["marsh_stew_spice_bench", 2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["marsh_footbridge_brace_rack", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["marsh_rain_barrel_dipper", 2.55, 2.55, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.7)],
		["marsh_cattail_candle_stand", 5.3, 1.35, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["marsh_tide_chart_easel", 1.7, -3.9, 0.0, 0.6, 0.0, Vector3(0.8, 1, 0.65)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/hearth_marsh_interiors_b16/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "HearthMarshB16_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("hearth_marsh_b16_kind", row[0])
		node.set_meta("hearth_marsh_b16_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
