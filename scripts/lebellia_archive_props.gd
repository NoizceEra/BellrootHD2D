extends RefCounted
## Lebellia Archive kit (art/models/lebellia_archive,
## docs/LEBELLIA_ARCHIVE_KIT.md) placed in the Rootsong Archive
## courtyard (local coords; world = local + (420,0,0)), the open-air
## reading hall between Rootsong Library / Ledgerbindery (north,
## z=-45) and Ink & Quill House / Witness Archive (south, z=-27).
## Anchored to the authored story spots: Archivist Luma (-38,-36),
## ledger-leaf prompt (-42,-35, lebellia_ledger.gd), Rook
## (-46,-31, lebellia_rook.gd) — every prop keeps those points and
## the courtyard cross (x -43..-33, z -41..-31) walkable, tall
## pieces north against the library fronts, low pieces south,
## colliders on landmarks only, scale 1.1-1.15. Streamed with the
## capital (build_steps), shadow off, shared vertex-colour
## material, no new lights: 12 draw calls only while Lebellia is
## loaded, none in the overworld (C04.7/C04.8).
const Env := preload("res://scripts/lebellia_environment.gd")
const CENTER := Vector3(420, 0, 0)

## [kind, local_x, local_z, yaw, scale, collider size (Vector3.ZERO = none)]
const PLAN := [
	# North wall of the reading hall: disagreement shelves against
	# the Rootsong Library front, ladder at their east end; the
	# post kit's ledger shelf (-38,-41.5) keeps the centre gap.
	["archive_ledger_shelf", -45.6, -40.2, 0.0, 1.15, Vector3(3.0, 1, 1.2)],
	["rolling_ladder", -42.4, -40.0, 0.1, 1.1, Vector3.ZERO],
	# Ledgerbindery front: map tubes west, the twelve ward
	# pigeonholes east, door at (-28,-41) kept clear.
	["map_tube_rack", -34.6, -40.2, 0.0, 1.1, Vector3(2.4, 1, 1.3)],
	["ward_record_pigeonholes", -30.6, -40.2, 0.0, 1.15, Vector3(2.8, 1, 1.5)],
	["chorling_perch_archive_window", -24.8, -40.2, -0.1, 1.1, Vector3(1.8, 1, 1.8)],
	# Focal pair east of Luma: the sealed ledger-leaf case facing
	# her across the courtyard, reading lantern beside it; the
	# plain brass core stand flanks west, clear of the ledger
	# prompt point (-42,-35).
	["ledger_leaf_display_case", -34.8, -36.0, -PI / 2, 1.15, Vector3(1.6, 1, 2.0)],
	["quiet_reading_lantern_stand", -34.8, -33.0, 0.1, 1.1, Vector3(0.7, 1, 0.7)],
	["brass_archive_core_stand", -41.4, -38.6, 0.1, 1.1, Vector3(1.8, 1, 1.8)],
	# Luma's workspace south-west of her spot, desk facing the
	# display case, ink table at its south end.
	["luma_reading_desk_lamp", -40.8, -33.4, -PI / 2, 1.1, Vector3(2.0, 1, 2.6)],
	["ink_quill_side_table", -40.8, -30.4, 0.0, 1.1, Vector3.ZERO],
	# Quiet south-west corner: reading bench, and the step stool
	# Rook re-shelves from, east of his spot (-46,-31).
	["reading_bench_cushions", -47.5, -32.6, 0.0, 1.1, Vector3(3.4, 1, 2.0)],
	["archive_step_stool", -43.8, -32.2, 0.15, 1.1, Vector3.ZERO],
]

static func build(world: Node) -> void:
	var host := Node3D.new()
	host.name = "LebelliaArchiveProps"
	host.set_meta("story_kit_props", true)
	world.add_child(host)
	for row in PLAN:
		var at: Vector3 = CENTER + Vector3(row[1], 0, row[2])
		var node := Env.prop(host, row[0], at, row[4], row[3], "models/lebellia_archive")
		if node == null:
			continue
		node.name = "Archive_" + row[0]
		node.set_meta("story_kit_kind", row[0])
		var block: Vector3 = row[5]
		if block != Vector3.ZERO:
			world._collider(at + Vector3(0, 0.5, 0), block)
