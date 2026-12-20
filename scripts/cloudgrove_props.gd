extends RefCounted
## Blender-built sky-garden props for Cloudgrove (art/cloudgrove_props, tools/build_cloudgrove_props.py).
## Local to Cloudgrove's centre. Island interiors only, clear of the cobbled paths; solid pieces get small colliders.
const Kit := preload("res://scripts/lebellia_environment.gd")
const Sound := preload("res://scripts/prop_sound.gd")
const CENTRE := Vector3(30, 0, -170)
const SIZES := {"planter": Vector3(1.2, 0.6, 0.65), "windmill": Vector3(0.9, 2.0, 0.9)}
const SOUND := {"wind_spinner": "chime", "windmill": "windmill"}
## [id, x, z, yaw, scale]
const LAYOUT := [
	# landing
	["puff_bush", -4.5, 18.5, 0.0, 1.0], ["puff_bush", 4.5, 18.5, 1.0, 1.1], ["planter", -4.3, 16.2, 0.0, 1.0], ["planter", 4.3, 16.2, 0.0, 1.0],
	["cloud_lantern", -5.0, 11.0, 0.0, 1.0], ["cloud_lantern", 5.0, 19.2, 3.14, 1.0],
	# market
	["puff_bush", -12.8, -12.6, 0.4, 1.0], ["puff_bush", 12.8, -12.6, 1.5, 1.1], ["puff_bush", -12.8, 2.6, 2.4, 1.0], ["puff_bush", 12.8, 2.6, 0.9, 1.0],
	["planter", -8.0, 2.8, 0.0, 1.0], ["planter", 8.0, 2.8, 0.0, 1.0], ["planter", -5.2, -12.8, 0.0, 1.0], ["planter", 5.2, -12.8, 0.0, 1.0],
	["wind_spinner", -12.6, -3.0, 0.0, 1.0], ["wind_spinner", 12.6, -3.2, 0.0, 1.0], ["kite_stand", -12.8, -9.0, 0.3, 1.0], ["kite_stand", 12.8, -9.0, -0.3, 1.0],
	["seed_pods", -6.4, 1.6, 0.0, 1.0], ["seed_pods", 6.4, 1.6, 1.0, 1.0],
	# wind garden
	["windmill", 24.0, -11.2, 0.0, 1.0], ["windmill", 32.2, -11.2, 0.0, 1.0],
	["planter", 22.5, 0.4, 0.0, 1.0], ["planter", 25.6, 0.4, 0.0, 1.0], ["planter", 30.6, 0.4, 0.0, 1.0], ["planter", 33.6, 0.4, 0.0, 1.0],
	["seed_pods", 22.2, -9.4, 0.0, 1.0], ["seed_pods", 34.4, -9.4, 1.0, 1.0], ["seed_pods", 28.0, 2.4, 2.0, 1.1], ["seed_pods", 28.0, -12.2, 0.5, 1.0],
	["puff_bush", 21.6, -12.6, 0.0, 1.0], ["puff_bush", 34.6, -12.6, 1.0, 1.1], ["puff_bush", 21.8, 2.4, 2.0, 1.0], ["puff_bush", 34.4, 2.4, 0.5, 1.0],
	["wind_spinner", 27.0, -9.6, 0.0, 1.0], ["wind_spinner", 30.0, -9.6, 0.0, 1.0], ["wind_spinner", 26.5, 1.6, 0.0, 1.0], ["wind_spinner", 31.5, 1.6, 0.0, 1.0],
	["picnic", 28.0, -0.2, 0.3, 1.0], ["bunting", 28.0, -13.0, 0.0, 1.0],
	# palace court
	["puff_bush", -9.0, -22.0, 0.0, 1.0], ["puff_bush", 9.0, -22.0, 1.0, 1.0], ["planter", -6.5, -21.6, 0.0, 1.0], ["planter", 6.5, -21.6, 0.0, 1.0],
	["cloud_lantern", -8.6, -24.6, 0.0, 1.0], ["cloud_lantern", 8.6, -24.6, 3.14, 1.0],
	# Netters' Rest
	["puff_bush", -34.2, -12.4, 0.3, 1.0], ["puff_bush", -22.0, -12.4, 1.0, 1.1], ["puff_bush", -34.2, 2.2, 2.0, 1.0], ["puff_bush", -22.0, 2.2, 0.7, 1.0],
	["wind_spinner", -34.4, -8.6, 0.0, 1.0], ["wind_spinner", -21.8, -8.6, 0.0, 1.0], ["picnic", -29.5, 1.8, 0.4, 1.0], ["seed_pods", -26.0, 2.6, 0.0, 1.0]]
static func decorate(world: Node3D, lite: bool) -> int:
	var made := 0
	var voices := 0
	var group := Node3D.new()
	group.name = "CloudgroveStorybookProps"
	world.add_child(group)
	for i in LAYOUT.size():
		var row: Array = LAYOUT[i]
		if lite and i % 3 == 2 and row[0] in ["puff_bush", "seed_pods"]:
			continue
		var at: Vector3 = CENTRE + Vector3(row[1], 0, row[2])
		var k: float = row[4] * 1.3
		var n := Kit.prop(group, "cloud_" + row[0], at, k, row[3], "cloudgrove_props")
		if n == null:
			continue
		made += 1
		n.remove_meta("capital_environment_id")
		if SIZES.has(row[0]) and world.has_method("_collider"):
			var s: Vector3 = SIZES[row[0]] * k
			world._collider(at + Vector3(0, s.y * 0.5, 0), s)
		if SOUND.has(row[0]) and Sound.attach(n, SOUND[row[0]], voices):
			voices += 1
	return made
