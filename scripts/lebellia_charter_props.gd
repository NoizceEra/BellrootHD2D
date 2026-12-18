extends RefCounted
## Lebellia Charter kit (#83, art/models/lebellia_charter, docs/LEBELLIA_CHARTER_KIT.md)
## placed in the Crown Bastion forecourt, south of the Hall of the Crown
## (local 0,-44; world = local + (420,0,0)). Anchored to the authored story
## spots: Steward Talla (0,-33), petition desk prompt (4.5,-29.5,
## lebellia_petition.gd), hearing lectern prompts (3,-26)/(-3,-26,
## lebellia_hearing.gd) — every prop keeps those prompt points and the
## centre walk (x -5..5) reachable, tall pieces north, colliders on
## landmarks only, scale 1.1-1.2. Streamed with the capital (build_steps),
## shadow off, shared vertex-colour material, no new lights: 12 draw
## calls only while Lebellia is loaded, none in the overworld.
const Env := preload("res://scripts/lebellia_environment.gd")
const CENTER := Vector3(420, 0, 0)

## [kind, local_x, local_z, yaw, scale, collider size (Vector3.ZERO = none)]
const PLAN := [
	# Hearing set, west: bench row facing the lectern, lantern at the aisle end.
	["council_hearing_bench_row", -7.5, -29.5, PI / 2, 1.15, Vector3(1.9, 1, 3.8)],
	["speakers_lectern_bell", 0.0, -24.8, 0.0, 1.15, Vector3(0.9, 1, 0.9)],
	["hearing_room_lantern_stand", -7.5, -24.5, 0.15, 1.15, Vector3(0.7, 1, 0.7)],
	["public_notice_board", -11.0, -29.0, 0.1, 1.15, Vector3(2.4, 1, 1.0)],
	# One-calendar argument flanking the council door approach (door 0,-38.1).
	["one_calendar_wall_board", -3.2, -36.5, 0.0, 1.15, Vector3(2.2, 1, 0.9)],
	["calendar_keeper_peg_counter", 3.2, -36.5, 0.0, 1.15, Vector3(1.9, 1, 1.1)],
	["charter_scroll_case_rack", 7.2, -35.8, -0.1, 1.15, Vector3(2.4, 1, 1.2)],
	["chorling_perch_council_door", -7.2, -35.8, 0.1, 1.15, Vector3(1.6, 1, 1.2)],
	# Petition queue, east: ropes -> desk (prompt stands west of it) -> stamp table.
	["queue_rope_posts_lantern", 6.8, -26.8, 0.0, 1.1, Vector3.ZERO],
	["petition_desk", 6.8, -29.5, -PI / 2, 1.15, Vector3(1.2, 1, 2.2)],
	["clerks_stamp_table", 9.8, -30.8, -0.15, 1.1, Vector3(2.2, 1, 1.6)],
	["waiting_bench_mugs", 10.2, -25.6, 0.1, 1.1, Vector3(3.2, 1, 1.4)],
]

static func build(world: Node) -> void:
	var host := Node3D.new()
	host.name = "LebelliaCharterProps"
	host.set_meta("story_kit_props", true)
	world.add_child(host)
	for row in PLAN:
		var at: Vector3 = CENTER + Vector3(row[1], 0, row[2])
		var node := Env.prop(host, row[0], at, row[4], row[3], "models/lebellia_charter")
		if node == null:
			continue
		node.name = "Charter_" + row[0]
		node.set_meta("story_kit_kind", row[0])
		var block: Vector3 = row[5]
		if block != Vector3.ZERO:
			world._collider(at + Vector3(0, 0.5, 0), block)
