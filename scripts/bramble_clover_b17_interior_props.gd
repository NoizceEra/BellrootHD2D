extends RefCounted
## Bramble/clover interiors batch 17 kit
## (art/models/bramble_clover_interiors_b17,
## docs/BRAMBLE_CLOVER_INTERIORS_B17_KIT.md) placed inside
## bramble_cabin (Bramblebrook Keeper's Cabin, Alder the
## woodland keeper, 8 PLAN GLBs) and clover_pavilion
## (Cloverbell Seed Pavilion, Pippa the seed gardener,
## 8 PLAN GLBs), first two of the hinterland six 8-tier
## queue from b16 #724, six keeper-trade props each,
## distinct from existing bespoke and code furniture:
## Alder fallen branch rack, wickthread spool bench, seed
## pouch cabinet (blank tags, one pouch out with a
## traveler), keeper cloak stand, acorn lantern stand and
## promise scroll shelf; Pippa thirteenth season calendar
## (blank centre), seed vault drawers (blank labels),
## clover pollinator perch, watering can stand, bark label
## drying rack and seedling shade frame. Local coords:
## room is 12x9, x -6..6, z -4.5 north wall .. 4.5 entry.
## Bramble: inner flanks (-2.7,-1.9 / 2.7,-2.4 clear of
## the table / -2.7,1.7), west side gap (-5.3,-1.35
## between cot and seed tally), east side gap (5.3,1.6
## between tool wall and weighing scale), north gap
## (0.35,-3.9 between kettle stove and boot display).
## Clover: inner flanks (+-2.7,-1.9 / -2.7,1.7), SE
## pocket (2.1,1.55 clear of the rootway grate), east
## side gap (5.3,1.3 between greenhouse beds), north gap
## (0,-3.9 between sorting table and petal planters).
## Clear of cot/table, greenhouse beds, resident spot,
## rootway grate, inspect pedestal, thin PLAN+PLAN2 rows,
## entry corridor and entry/rest/inspect/chest/gather/
## counter spots. Built from Interiors._room, so props
## stream with their room and bake into the room surface
## via room-props join (#654): no net new draws, none
## outdoors. Shared vertex-colour material, shadow off,
## no new lights (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"bramble_cabin": [
		["bramble_fallen_branch_rack", -2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["bramble_wickthread_spool_bench", 2.7, -2.4, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["bramble_seed_pouch_cabinet", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["bramble_keeper_cloak_stand", -5.3, -1.35, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["bramble_acorn_lantern_stand", 5.3, 1.6, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["bramble_promise_scroll_shelf", 0.35, -3.9, 0.0, 0.6, 0.0, Vector3(0.8, 1, 0.65)],
	],
	"clover_pavilion": [
		["clover_thirteenth_season_calendar", -2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["clover_seed_vault_drawers", 2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["clover_pollinator_perch", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["clover_watering_can_stand", 2.1, 1.55, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["clover_bark_label_drying_rack", 5.3, 1.3, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.8)],
		["clover_seedling_shade_frame", 0.0, -3.9, 0.0, 0.6, 0.0, Vector3(0.8, 1, 0.65)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/bramble_clover_interiors_b17/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "BrambleCloverB17_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("bramble_clover_b17_kind", row[0])
		node.set_meta("bramble_clover_b17_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
