extends RefCounted
## Chimecross interiors batch 2 kit
## (art/models/chimecross_interiors_b2,
## docs/CHIMECROSS_INTERIORS_B2_KIT.md) placed inside the four
## frog rooms, three area-specific props each, distinct from the
## chimecross_interiors and wardrobe props already there: the
## Drowsy Lily inn lily tea trolley + quilt drying rail + reedpipe
## music stand, Bramble's storeroom seed-packet spinner + lily-jam
## preserve shelf + brass weighing scale, Puddle's brewhouse
## ferment crocks + kettle tap stand + reed filter press, the
## Mill House grain sieve rack + oat hopper chute + waterwheel
## gear bench.
## Local coords: room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. South props flank the entry (z 3.7) where free; the
## brewery pair and mill sieve rack take mid-room gaps because
## thin-room batch 3 claimed those south walls (rain window
## seat/chorling nest, long table); north props hug
## the north wall (z -3.15..-3.35) in gaps between beds/hearth/
## window seat, counter shelves/crates, vats/herb rack/barrels
## and millstone/sacks, clear of the generic north-wall shelves
## (x +-1.8, z -4.2); the inn quilt rail takes the free east
## wall between hearth and mailbox cubbies. Entry corridor
## (x -1.4..1.4) and entry/rest/inspect/chest/gather/counter
## spots all stay clear. Built from Interiors._room, so props
## stream with their room (room_stream keeps <=2 rooms live):
## 3 draw calls per dressed room, none outdoors. Shared
## vertex-colour material, shadow off, no new lights
## (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"inn": [
		["inn_lily_tea_trolley", -3.4, 3.7, 0.0, 0.85, 0.0, Vector3(1.9, 1, 0.9)],
		["inn_quilt_drying_rail", 5.15, -1.85, -PI / 2.0, 0.85, 0.0, Vector3(1.1, 1, 1.85)],
		["inn_reedpipe_music_stand", 2.0, -3.15, 0.0, 0.85, 0.0, Vector3(1.65, 1, 1.45)],
	],
	"store": [
		["store_seed_packet_spinner", -3.2, 3.7, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.4)],
		["store_lily_jam_preserve_shelf", 3.2, 3.7, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.05)],
		["store_bramble_weighing_scale", 2.7, -3.35, 0.0, 0.85, 0.0, Vector3(1.75, 1, 0.85)],
	],
	"brewery": [
		["brew_lily_ferment_crocks", 3.6, 0.6, 0.0, 0.85, 0.0, Vector3(1.75, 1, 1.25)],
		["brew_kettle_tap_stand", -3.45, 1.2, 0.0, 0.85, 0.0, Vector3(1.65, 1, 1.45)],
		["brew_reed_filter_press", 4.25, -3.35, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.05)],
	],
	"mill": [
		["mill_grain_sieve_rack", 3.4, 1.85, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.1)],
		["mill_oat_hopper_chute", 2.9, 3.7, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.55)],
		["mill_waterwheel_gear_bench", 0.4, -3.25, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.2)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/chimecross_interiors_b2/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "ChimecrossB2_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("chimecross_b2_kind", row[0])
		node.set_meta("chimecross_b2_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
