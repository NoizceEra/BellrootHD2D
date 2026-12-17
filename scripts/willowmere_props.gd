extends RefCounted
## Blender-built storybook props for Willowmere (art/willowmere_props, tools/build_willowmere_props.py).
## Placed in the inner edge bands and plaza corners, clear of walkways; only the solid pieces get a small collider.
const Kit := preload("res://scripts/lebellia_environment.gd")
const Sound := preload("res://scripts/prop_sound.gd")
const SOUND := {"mushroom_lamp": "cricket", "shell_chime": "chime"}
const CENTRE := Vector3(-100, 0, -75)
const SIZES := {"skiff": Vector3(2.0, 0.8, 0.9), "net_rack": Vector3(1.9, 1.7, 0.3), "barrels": Vector3(1.5, 0.7, 1.2), "flower_tub": Vector3(1.0, 0.6, 1.0)}
## [id, local x, local z, yaw, scale]
const LAYOUT := [
	["skiff", -16.6, -12.6, 0.0, 1.0], ["skiff", 16.8, 12.4, 3.14, 0.9],
	["net_rack", 17.0, -12.0, 0.0, 1.0], ["net_rack", -17.0, 12.5, 0.0, 0.95],
	["barrels", -17.4, 8.2, 0.4, 1.0], ["barrels", 17.4, 9.6, -0.5, 1.0], ["barrels", 17.0, -4.6, 0.2, 0.9],
	["flower_tub", -3.3, 15.4, 0.0, 1.0], ["flower_tub", 3.3, 15.4, 0.0, 1.0], ["flower_tub", -3.3, -15.4, 0.0, 1.0], ["flower_tub", 3.3, -15.4, 0.0, 1.0],
	["shell_chime", -8.8, 15.6, 0.0, 1.0], ["shell_chime", 9.4, -15.6, 0.0, 1.0], ["shell_chime", -17.2, -2.2, 1.5, 0.9],
	["mushroom_lamp", -16.2, -6.5, 0.0, 1.0], ["mushroom_lamp", 16.2, -7.6, 0.0, 1.1], ["mushroom_lamp", -16.0, 2.0, 0.0, 0.9],
	["mushroom_lamp", 16.0, 3.0, 0.0, 1.0], ["mushroom_lamp", -10.5, -15.8, 0.0, 1.0], ["mushroom_lamp", 11.0, 15.6, 0.0, 1.1],
	["toadstools", -15.8, -9.5, 0.3, 1.0], ["toadstools", 15.6, -1.0, 1.2, 1.0], ["toadstools", -15.6, 10.6, 2.0, 1.1],
	["toadstools", 8.0, 15.7, 0.5, 1.0], ["toadstools", -7.0, -15.7, 2.6, 0.9], ["toadstools", 15.8, 6.4, 0.0, 1.0],
	["reed_clump", -18.0, -4.0, 0.0, 1.0], ["reed_clump", -18.2, 5.6, 1.0, 1.2], ["reed_clump", 18.2, -9.0, 2.0, 1.1], ["reed_clump", 18.0, 6.8, 0.5, 1.0],
	["reed_clump", -6.0, 16.9, 0.0, 1.1], ["reed_clump", 6.0, 16.9, 1.7, 1.0], ["reed_clump", -12.5, -16.8, 0.8, 1.1], ["reed_clump", 13.0, -16.8, 2.2, 1.0],
	["reed_clump", -18.0, 14.0, 0.4, 1.0], ["reed_clump", 18.0, 14.8, 1.3, 1.2], ["reed_clump", -18.1, -13.8, 2.4, 1.0], ["reed_clump", 18.0, -14.6, 0.9, 1.0],
	# arrival landing
	["mushroom_lamp", -3.6, 19.4, 0.0, 1.0], ["mushroom_lamp", 3.6, 19.4, 0.0, 1.0], ["flower_tub", -5.0, 20.6, 0.0, 1.0], ["flower_tub", 5.0, 20.6, 0.0, 1.0],
	["reed_clump", -7.4, 20.8, 0.5, 1.1], ["reed_clump", 7.4, 20.8, 1.6, 1.1], ["shell_chime", 6.2, 19.0, 0.0, 1.0], ["toadstools", -6.4, 19.2, 1.0, 1.0]]
static func decorate(world: Node3D, lite: bool) -> int:
	var made := 0
	var voices := 0
	var group := Node3D.new()
	group.name = "WillowmereStorybookProps"
	world.add_child(group)
	for i in LAYOUT.size():
		var row: Array = LAYOUT[i]
		if lite and i % 3 == 2 and row[0] in ["reed_clump", "toadstools"]:
			continue
		var at: Vector3 = CENTRE + Vector3(row[1], 0, row[2])
		var n := Kit.prop(group, "willow_" + row[0], at, row[4], row[3], "willowmere_props")
		if n == null:
			continue
		made += 1
		n.remove_meta("capital_environment_id")
		if SIZES.has(row[0]) and world.has_method("_collider"):
			var s: Vector3 = SIZES[row[0]] * row[4]
			world._collider(at + Vector3(0, s.y * 0.5, 0), s)
		if SOUND.has(row[0]) and Sound.attach(n, SOUND[row[0]], voices):
			voices += 1
	return made
