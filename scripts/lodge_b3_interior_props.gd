extends RefCounted
## Lodge interiors batch 3 kit (art/models/lodge_interiors_b3,
## docs/LODGE_INTERIORS_B3_KIT.md) placed inside the six lodges,
## two NEW keeper-trade props each on the north-wall flanks:
## Reedmarsh (Sedgewick reedkeeper) reed seed sorting stand +
## lily root press, Amber (Aster vane tender) chime tuning fork
## stand + gust chart rack, Glasswater (Nacre glass brewer)
## bubble annealing stand + shore sand sifter table, Emberdeep
## (Cinderwick kiln keeper) firing cone shelf + ember bank
## trough, Starfall (Vesper star cartographer) astrolabe
## calibration stand + night chart rolling rack, Last Lantern
## (Morrow last lamplighter) lamp oil filling stand + wick
## trimming bench. Local coords: room 12x9, x -6..6, z -4.5
## north .. 4.5 entry. Batch-1 lodge_interiors pair hug
## west/east walls, b2 pair flanks the entry on the south wall,
## thin-room batch5 second instances sit on side walls z 2.85;
## b3 pair takes the north-wall flanks (x +-3.6, z -3.8, scale
## 0.75), clear of bed NW, keeper counter centre-north, keeper
## sprite, lodge_life north details and entry/rest/inspect/
## chest/gather/counter spots (amber gust rack nudged to
## z -3.72 so its back clears Aster's wall vane at z -4.15). Built from Interiors._room,
## room-streamed: 2 draw calls per lodge room, none outdoors.
## Shared vertex-colour material, shadow off, no new lights
## (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"lodge_marsh": [
		["marsh_reed_seed_sorting_stand", -3.6, -3.8, 0.0, 0.75, 0.0, Vector3(1.25, 1, 0.75)],
		["marsh_lily_root_press", 3.6, -3.8, 0.0, 0.75, 0.0, Vector3(1.3, 1, 0.85)],
	],
	"lodge_amber": [
		["amber_chime_tuning_fork_stand", -3.6, -3.8, 0.0, 0.75, 0.0, Vector3(1.2, 1, 0.85)],
		["amber_gust_chart_rack", 3.6, -3.72, 0.0, 0.75, 0.0, Vector3(1.45, 1, 0.8)],
	],
	"lodge_glass": [
		["glass_bubble_annealing_stand", -3.6, -3.8, 0.0, 0.75, 0.0, Vector3(1.3, 1, 0.85)],
		["glass_shore_sand_sifter_table", 3.6, -3.8, 0.0, 0.75, 0.0, Vector3(1.5, 1, 0.9)],
	],
	"lodge_ember": [
		["ember_firing_cone_shelf", -3.6, -3.8, 0.0, 0.75, 0.0, Vector3(1.15, 1, 0.8)],
		["ember_ember_bank_trough", 3.6, -3.8, 0.0, 0.75, 0.0, Vector3(1.35, 1, 0.85)],
	],
	"lodge_star": [
		["star_astrolabe_calibration_stand", -3.6, -3.8, 0.0, 0.75, 0.0, Vector3(1.2, 1, 0.8)],
		["star_night_chart_rolling_rack", 3.6, -3.8, 0.0, 0.75, 0.0, Vector3(1.45, 1, 0.8)],
	],
	"lodge_root": [
		["root_lamp_oil_filling_stand", -3.6, -3.8, 0.0, 0.75, 0.0, Vector3(1.3, 1, 0.85)],
		["root_wick_trimming_bench", 3.6, -3.8, 0.0, 0.75, 0.0, Vector3(1.5, 1, 0.9)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/lodge_interiors_b3/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "LodgeB3_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("lodge_b3_kind", row[0])
		node.set_meta("lodge_b3_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
