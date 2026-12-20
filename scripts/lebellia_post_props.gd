extends RefCounted
## Lebellia post-tunnel kit (#64, art/models/lebellia_post,
## docs/LEBELLIA_POST_KIT.md) placed across the authored capital
## districts (local coords; world = local + (420,0,0)). Anchored to
## the story spots: rat-post prompt (-17,40, lebellia_rat_post.gd),
## Wayfarer Posthouse door (-13,48.9), arrival walk (0,45->33),
## Archivist Luma (-38,-36), charter forecourt east flank, South
## Commons reading green, Caravan Exchange staging gap, Hearth
## Quarter perch. Roads kept clear (avenues x=+-19, cross z=+-18,
## ring x=+-57/z=+-52), centre walk x -5..5 open, tall pieces
## north, colliders on landmarks only, scale 1.0-1.15. Streamed
## with the capital (build_steps), shadow off, shared vertex-colour
## material, no new lights: 11 draw calls only while Lebellia is
## loaded, none in the overworld (C04.7/C04.8).
const Env := preload("res://scripts/lebellia_environment.gd")
const CENTER := Vector3(420, 0, 0)

## [kind, local_x, local_z, yaw, scale, collider size (Vector3.ZERO = none)]
const PLAN := [
	# Posthouse / rat-post cluster, north-west of the building: the
	# sorting table and sender-less rack Wicket works at, prompt
	# point (-17,40) and its southern approach kept reachable.
	["post_sorting_table", -14.5, 36.8, 0.0, 1.15, Vector3(2.6, 1, 2.6)],
	["senderless_letter_rack", -10.6, 36.8, 0.0, 1.15, Vector3(2.4, 1, 1.2)],
	# Mail sacks on the posthouse east flank, centre walk clear.
	["mail_sack_cluster", -6.5, 47.0, 0.15, 1.1, Vector3(2.2, 1, 2.2)],
	# Wayfarer Gate dressing spanning the arrival walk north of
	# Pip (0,33): walk-through, no collider, bunting overhead.
	["wayfarer_gate_dressing", 0.0, 29.0, 0.0, 1.15, Vector3.ZERO],
	# Twelve-wards signpost at the x=19 / z=18 ward crossroads,
	# south-west corner, off both road surfaces.
	["twelve_wards_signpost", 14.8, 22.0, -0.1, 1.15, Vector3(0.8, 1, 0.8)],
	# Council benches flanking the charter forecourt east, clear
	# of the petition queue and the x=19 avenue.
	["council_bench_cluster", 14.0, -29.0, 0.0, 1.15, Vector3(3.4, 1, 2.2)],
	# Archive ledger shelf (missing-ledger gap) north of Luma,
	# in the cross corridor between the archive buildings.
	["archive_ledger_shelf", -38.0, -41.5, 0.0, 1.15, Vector3(2.6, 1, 1.4)],
	# Charter stones with public reading lectern on the South
	# Commons green, west of Host Fern (0,59).
	["charter_stone_pair", -10.0, 59.0, 0.1, 1.15, Vector3(2.8, 1, 2.8)],
	# Tunnel lantern left burning at the South Commons tunnel
	# mouth, south of the ring road, west of the centre walk.
	["tunnel_lantern_post", -6.0, 55.5, 0.0, 1.15, Vector3(0.7, 1, 0.7)],
	# Parcel scale counter in the Caravan Exchange staging gap
	# between ring road (x 55..59) and the exchange hall (x 62.5),
	# facing the road.
	["parcel_scale_counter", 60.5, 0.0, PI / 2, 1.0, Vector3(1.4, 1, 2.6)],
	# Open Chorling tunnel-lamp perch in the Hearth Quarter,
	# north of Tamer Aster (38,36) — a home offered, never a cage.
	["chorling_tunnel_lamp_perch", 38.0, 30.5, -0.1, 1.15, Vector3(1.6, 1, 1.6)],
]

static func build(world: Node) -> void:
	var host := Node3D.new()
	host.name = "LebelliaPostProps"
	host.set_meta("story_kit_props", true)
	world.add_child(host)
	for row in PLAN:
		var at: Vector3 = CENTER + Vector3(row[1], 0, row[2])
		var node := Env.prop(host, row[0], at, row[4], row[3], "models/lebellia_post")
		if node == null:
			continue
		node.name = "Post_" + row[0]
		node.set_meta("story_kit_kind", row[0])
		var block: Vector3 = row[5]
		if block != Vector3.ZERO:
			world._collider(at + Vector3(0, 0.5, 0), block)
