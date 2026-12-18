extends RefCounted
## Hinterland interiors kit batch 2 (art/models/hinterland_interiors_b2,
## docs/HINTERLAND_INTERIORS_B2_KIT.md) placed inside the Cloudgrove
## trio rooms, four resident-trade props each: Cirrus sail pattern
## frame + kite-silk rack + wind-vane bench + spoolfin perch
## (aether_windhouse), Vesper lens cradle + star chart desk +
## sky-dew still + starpip perch (starweft_lens), Lark upside-down
## map board + camp log stand + driftglass sorter + coppercoil pack
## (nimbus_camp). Local coords: room is 12x9, x -6..6, z -4.5 north
## wall .. 4.5 entry. Compact props take the west/east walls (two
## per side) clear of kind furniture (atelier tables/sail panels,
## observatory lens/barrels, home cot/table). Entry corridor
## (x -1.4..1.4, z 1.3..4.5), entry/rest/inspect/chest/gather
## spots, resident spot (-3.55,2.65) and rootway floor grate
## (3,2.15) all stay clear. Built from Interiors._room, so props
## stream with their room: 4 draw calls per room, none outdoors.
## Shared vertex-colour material, shadow off, no new lights
## (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"aether_windhouse": [
		["aether_sail_pattern_frame", -5.2, -0.2, PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 2.0)],
		["aether_kite_silk_rack", 5.2, -0.2, -PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 2.0)],
		["aether_wind_vane_bench", -5.2, 2.35, PI / 2.0, 1.0, 0.0, Vector3(1.4, 1, 2.0)],
		["aether_spoolfin_perch", 5.2, 2.35, -PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 1.8)],
	],
	"starweft_lens": [
		["starweft_lens_cradle", -5.2, -0.2, PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 1.9)],
		["starweft_star_chart_desk", 5.2, 0.1, -PI / 2.0, 1.0, 0.0, Vector3(1.4, 1, 2.0)],
		["starweft_skydew_still", -5.2, 2.35, PI / 2.0, 1.0, 0.0, Vector3(1.4, 1, 2.0)],
		["starweft_starpip_perch", 5.2, 2.35, -PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 1.9)],
	],
	"nimbus_camp": [
		["nimbus_upside_down_map_board", -5.2, -0.2, PI / 2.0, 1.0, 0.0, Vector3(1.2, 1, 2.0)],
		["nimbus_driftglass_sorter", 5.2, -0.2, -PI / 2.0, 1.0, 0.0, Vector3(1.4, 1, 2.0)],
		["nimbus_camp_log_stand", -5.2, 2.35, PI / 2.0, 1.0, 0.0, Vector3(1.4, 1, 2.0)],
		["nimbus_coppercoil_pack", 5.2, 2.35, -PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 2.0)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/hinterland_interiors_b2/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "HinterlandB2Interior_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("hinterland_b2_interior_kind", row[0])
		node.set_meta("hinterland_b2_interior_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
