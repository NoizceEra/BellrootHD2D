extends RefCounted
## Citadel/aether interiors batch 28 kit
## (art/models/citadel_aether_interiors_b28,
## docs/CITADEL_AETHER_INTERIORS_B28_KIT.md) placed
## inside cloudgrove_forgotten_citadel (Forgotten
## Citadel, cloudgrove_forgotten -- last Cloudgrove
## art-kit remainder room after b27 festival/skyroot)
## and aether_windhouse (Aetherfern Windhouse,
## hinterland atelier -- thinnest non-Willowmere room
## by keeper-kit audit; willowmere six stays the
## Hermes lane, untouched), six keeper props each,
## distinct from citadel furnish (anchor engine,
## guardian wardens, label) and thin rows (anchor
## rock, driftglass shard cabinet, ledger/seal desks,
## rope-bridge anchor, sky lantern) and aether
## wall/north/south kits (sail pattern, kite silk,
## vane bench, spoolfin perch, gust wheel, spar jig,
## bridle rack, chart easel, dye vat, steam box,
## feather tray, knot post): citadel anchor chain
## winch, blank warden roster stand, driftglass
## sorting tray, rope-bridge splice bench, sky-anchor
## counterweight rack and blank survey seal cabinet;
## aether fern frond press, blank gust log desk, sail
## patch stitching frame, copper vane blade rack,
## seed-pod sorting bench and chime-tube tuning stand.
## Local coords: room is 12x9, x -6..6, z -4.5 north
## wall .. 4.5 entry. Inner-flank columns x -2.6/+2.6,
## z -0.85/0.2/1.9 both rooms, leaving wall/north/
## south gaps free for the placement lane. Clear of
## engine, wardens, thin rows, aether wall kits,
## entry corridor and entry/rest/inspect/chest/
## gather/counter spots (smoke-asserted). Built from
## Interiors._room, so props stream with their room
## and bake into the room surface via room-props join
## (#654): no net new draws, none outdoors. Shared
## vertex-colour material, shadow off, no new lights
## (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"cloudgrove_forgotten_citadel": [
		["citadel_anchor_chain_winch", -2.6, -0.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["citadel_blank_warden_roster_stand", 2.6, -0.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["citadel_driftglass_sorting_tray", -2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["citadel_rope_bridge_splice_bench", 2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["citadel_sky_anchor_counterweight_rack", -2.6, 1.9, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["citadel_blank_survey_seal_cabinet", 2.6, 1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
	"aether_windhouse": [
		["aether_fern_frond_press", -2.6, -0.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["aether_blank_gust_log_desk", 2.6, -0.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["aether_sail_patch_stitching_frame", -2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["aether_copper_vane_blade_rack", 2.6, 0.2, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["aether_seed_pod_sorting_bench", -2.6, 1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["aether_chime_tube_tuning_stand", 2.6, 1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/citadel_aether_interiors_b28/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CitadelAetherB28_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("citadel_aether_b28_kind", row[0])
		node.set_meta("citadel_aether_b28_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
