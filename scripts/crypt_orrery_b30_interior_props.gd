extends RefCounted
## Crypt/orrery interiors batch 30 kit
## (art/models/crypt_orrery_interiors_b30,
## docs/CRYPT_ORRERY_INTERIORS_B30_KIT.md) placed
## inside starweft_crypt (Starweft Echo Vault) and
## starweft_orrery (Starweft Sunken Orrery), linked
## Starweft bark pair, thinnest non-Willowmere rooms
## in the b30 population audit (6 bespoke rows each,
## thin PLAN/PLAN2/PLAN3 pairs only); willowmere
## untouched (Hermes lane). Six props each, distinct
## from thin-room reused props in these rooms (star
## chart desk, lens cradle, skydew still, song
## stones, upside-down map board, driftglass sorter,
## wind-vane bench, camp log stand) and starweft
## b2/b5/b9/b29 kits: crypt echo ring stand, broken
## lens shard rack, driftglass echo tile board, route
## thread spool bench, blank route slate easel and
## starspool nest cradle; orrery missing-star ring
## frame (gap stays blank), three repair hands tool
## bench, kite silk sail rack, orbit bead counting
## frame, sunken gear cradle and blank repair note
## board. Local coords: room is 12x9, x -6..6,
## z -4.5 north wall .. 4.5 entry. Inner-flank
## columns x +-2.6, z -0.7/0.35/1.95 both rooms;
## wall/north/south gaps left free for the placement
## lane. Clear of foe spawns (+-2.6,-1.6), cache
## (0,-3), exits (+-3.7,2.8)/(+-4.65,0), gather
## (+-1.85,1.0), thin south/north/side rows, bark
## pillars/shelves/centrepiece, entry corridor and
## entry/rest/inspect/chest/gather/counter spots
## (smoke-asserted). Built from Interiors._room bark
## branch (returns before the shared hook list), so
## props stream with their room and bake into the
## room surface via room-props join (#654): no net
## new draws, none outdoors. Shared vertex-colour
## material, shadow off, no new lights
## (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"starweft_crypt": [
		["crypt_echo_ring_stand", -2.6, -0.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["crypt_broken_lens_shard_rack", 2.6, -0.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["crypt_driftglass_echo_tile_board", -2.6, 0.35, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["crypt_route_thread_spool_bench", 2.6, 0.35, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.75)],
		["crypt_blank_route_slate_easel", -2.6, 1.95, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["crypt_starspool_nest_cradle", 2.6, 1.95, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.72)],
	],
	"starweft_orrery": [
		["orrery_missing_star_ring_frame", -2.6, -0.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["orrery_repair_hand_tool_bench", 2.6, -0.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.75)],
		["orrery_kite_silk_sail_rack", -2.6, 0.35, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["orrery_orbit_bead_counting_frame", 2.6, 0.35, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["orrery_sunken_gear_cradle", -2.6, 1.95, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.82)],
		["orrery_blank_repair_note_board", 2.6, 1.95, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/crypt_orrery_interiors_b30/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CryptOrreryB30_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("crypt_orrery_b30_kind", row[0])
		node.set_meta("crypt_orrery_b30_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
