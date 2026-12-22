extends RefCounted
## Smithy/throne interiors batch 14 kit
## (art/models/smithy_throne_interiors_b14,
## docs/SMITHY_THRONE_INTERIORS_B14_KIT.md) placed inside
## smithy and throne (the remaining 7-PLAN-GLB tier pair
## queued by netmender/reedwatch b13), six keeper-trade
## props each, distinct from existing bespoke and code
## furniture: Tansy's Smithy tuning fork bench, quench
## trough with lilies, hammer and tong rack, bell pattern
## board, apron and glove rail and order tag board (Tansy
## bellsmith); The Skyhall petition scroll table, decree
## seal press, regional gift table, year bead counter,
## regent cloak rail and audience request board (Regent
## Aurel). Local coords: room is 12x9, x -6..6, z -4.5
## north wall .. 4.5 entry. Smithy: inner flanks
## (-2.7,-1.9 / 1.9,-2.3 / +-2.7,1.7), narrow side-gap
## frames (-5.3,-2.6 / 5.3,-2.2). Throne: inner flanks
## (-2.45/2.45,-2.2 / +-2.7,1.7), side-gap frames
## (+-5.3,1.05). Clear of chimecross/cloudgrove bespoke,
## thin PLAN+PLAN2 rows, forge/anvil/table and dais/
## pillars/banners/shelves, entry corridor and entry/
## rest/inspect/chest/gather/counter spots. Built from
## Interiors._room, so props stream with their room and
## bake into the room surface via room-props join (#654):
## no net new draws, none outdoors. Shared vertex-colour
## material, shadow off, no new lights (C04.7/C04.8).
## 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"smithy": [
		["smithy_tuning_fork_bench", -2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["smithy_quench_trough_lilies", 1.9, -2.3, 0.0, 0.6, 0.0, Vector3(1.05, 1, 0.75)],
		["smithy_hammer_tong_rack", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.65)],
		["smithy_bell_pattern_board", 2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["smithy_apron_glove_rail", -5.3, -2.6, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["smithy_order_tag_board", 5.3, -2.2, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
	],
	"throne": [
		["skyhall_petition_scroll_table", -2.45, -2.2, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["skyhall_decree_seal_press", 2.45, -2.2, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["skyhall_regional_gift_table", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.75)],
		["skyhall_year_bead_counter", 2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.65)],
		["skyhall_regent_cloak_rail", -5.3, 1.05, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["skyhall_audience_request_board", 5.3, 1.05, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/smithy_throne_interiors_b14/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "SmithyThroneB14_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("smithy_throne_b14_kind", row[0])
		node.set_meta("smithy_throne_b14_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
