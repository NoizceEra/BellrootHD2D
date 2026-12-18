extends RefCounted
## Northwatch kit (art/models/northwatch, docs/NORTHWATCH_KIT.md)
## placed on the Northwatch lower road (local coords; world =
## local + (420,0,0)): the north ring road (z=-52) and Northwatch
## Terrace strip (z -64..-54) below the Observatory (-27,-60).
## Anchored to the authored story spots: lower-road gate prompt
## (-31,-52, lebellia_northwatch.gd), Observatory door (-27,-55.6),
## lift prompt (-25,-57), Hushbell shelf (-33,-63), two-schools
## (-12,-55), Scout Mica (0,-59) — every prop keeps those points,
## the ring road centre line and the x=-19 avenue walkable; the
## gate arch straddles the gate spot as a walk-through (colliders
## on its posts only). Lanterns answer west to east down the road:
## pair stand (south verge) -> gate arch -> milestone foot lantern
## -> beacon post against the north wall (clear of the
## ambient scout patrol 9..14,-55 and Scout Mica). Rest stop (shelter, cloak rail,
## supply crates) on the terrace west end clear of the chart table
## (-40,-59.5) and cairn (-36,-62.5); lookout on the east rise.
## Tall pieces north, colliders on landmarks only, scale 1.1-1.2.
## Streamed with the capital (build_steps), shadow off, shared
## vertex-colour material, no new lights: 12 draw calls only while
## Lebellia is loaded, none in the overworld (C04.7/C04.8).
const Env := preload("res://scripts/lebellia_environment.gd")
const CENTER := Vector3(420, 0, 0)

## [kind, local_x, local_z, yaw, scale, collider size (Vector3.ZERO = none)]
const PLAN := [
	# The opening: open gate arch on the ring road's north edge
	# just north of the gate spot, passage north to the Observatory; boundary stones west on the
	# terrace verge, Chorling perch east of the door approach.
	["lower_road_gate_arch", -31.0, -54.6, 0.0, 1.2, Vector3.ZERO],
	["boundary_stone_pair_ribbon", -36.0, -55.4, 0.0, 1.15, Vector3(3.2, 1, 1.4)],
	["chorling_perch_gate_post", -23.5, -55.2, -0.1, 1.15, Vector3(1.8, 1, 1.8)],
	# Lanterns answering down the road, alternating verges.
	["watch_post_lantern_pair_stand", -38.0, -49.2, 0.0, 1.15, Vector3(1.6, 1, 1.4)],
	["road_milestone_blank_waymarks", -5.0, -55.4, 0.1, 1.15, Vector3(1.4, 1, 1.2)],
	["answering_lantern_beacon_post", 4.0, -63.8, 0.0, 1.2, Vector3(1.8, 1, 1.8)],
	# Toll-free signpost at the bend south of the West Council
	# Tower, off the ring road and clear of the x=-19 avenue.
	["toll_free_passage_signpost", -11.0, -49.2, -0.1, 1.15, Vector3(1.4, 1, 1.2)],
	# Road-mender's pitch west of the gate approach.
	["road_mender_tool_rack", -40.5, -55.6, 0.1, 1.15, Vector3(2.4, 1, 1.5)],
	# Rest stop on the terrace west end: shelter and cloak rail
	# against the north wall line, supply crates facing the road.
	["watch_shelter_bench_roof", -44.5, -61.5, 0.0, 1.15, Vector3(3.2, 1, 1.8)],
	["cloak_peg_rail", -40.8, -62.0, 0.0, 1.1, Vector3(2.6, 1, 1.3)],
	["supply_crate_stack_mugs", -44.5, -58.3, 0.15, 1.15, Vector3(2.4, 1, 1.6)],
	# Lookout on the east rise, overlooking the terrace and road.
	["lookout_step_platform_rail", 39.0, -61.0, -0.2, 1.15, Vector3(2.6, 1, 2.0)],
]

static func build(world: Node) -> void:
	var host := Node3D.new()
	host.name = "LebelliaNorthwatchProps"
	host.set_meta("story_kit_props", true)
	world.add_child(host)
	for row in PLAN:
		var at: Vector3 = CENTER + Vector3(row[1], 0, row[2])
		var node := Env.prop(host, row[0], at, row[4], row[3], "models/northwatch")
		if node == null:
			continue
		node.name = "Northwatch_" + row[0]
		node.set_meta("story_kit_kind", row[0])
		var block: Vector3 = row[5]
		if block != Vector3.ZERO:
			world._collider(at + Vector3(0, 0.5, 0), block)
		elif row[0] == "lower_road_gate_arch":
			# Walk-through opening; colliders on the two posts
			# only (half-width 2.13m at scale 1.2, yaw 0).
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 2.2, 0.5, 0), Vector3(1.0, 1, 1.8))
