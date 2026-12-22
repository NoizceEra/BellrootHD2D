extends RefCounted
## Grandmaster/aerie interiors batch 26 kit
## (art/models/grandmaster_aerie_interiors_b26,
## docs/GRANDMASTER_AERIE_INTERIORS_B26_KIT.md) placed
## inside cloudgrove_grandmaster (Grandmaster Sanctum,
## grandmaster_trial) and cloudgrove_royal_aerie
## (Royal Aerie, cloudgrove_royal), documented next
## slice after b25 library/palace (#781), Cloudgrove
## art-kit pair with no b11-b25 6-prop keeper kit,
## six keeper props each, distinct from grandmaster
## furnish (astral sigil/arch/beacons/reliquary, weapon
## row north) and royal furnish (divans, lanterns,
## tapestries, dispatch desk) and thin PLAN/PLAN2/PLAN3
## rows (moonphase dial, wind chart rack, constellation
## quiz, dissertation seal press, lecture bell,
## marginalia lamp / guild banner, scholar perch,
## teacup shelf, guestbook, meeting perch ring,
## chorling perch): grandmaster blank trial rubric
## stand, examination perch, blank art-form rack, blank
## star chart table, wind-trial kite rack and candidate
## robe stand; royal ceremony perch, feather mantle
## stand, blank commends register desk, sky lantern
## stand, egg cradle nest and blank windscript banner
## rack.
## Local coords: room is 12x9, x -6..6, z -4.5 north
## wall .. 4.5 entry. Inner-flank columns x -2.6/+2.6,
## z -0.85/0.2/1.9 grandmaster, -0.75/0.2/1.9 royal
## (royal first row nudged clear of the PLAN3 perch
## ring at z -1.9; gather spots z 0.8, south thin
## pair at z 3.85), leaving wall/north/south gaps free
## for the placement lane. Clear of sigil, arch,
## beacons, reliquary, weapon row, divans, lanterns,
## tapestries, dispatch desk, thin PLAN/PLAN2/PLAN3
## rows, entry corridor and entry/rest/inspect/chest/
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
	"cloudgrove_grandmaster": [
		["grandmaster_trial_rubric_stand", -2.6, -0.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["grandmaster_examination_perch", 2.6, -0.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["grandmaster_art_form_rack", -2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["grandmaster_star_chart_table", 2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["grandmaster_wind_trial_kite_rack", -2.6, 1.9, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["grandmaster_candidate_robe_stand", 2.6, 1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
	"cloudgrove_royal_aerie": [
		["royal_ceremony_perch", -2.6, -0.75, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["royal_feather_mantle_stand", 2.6, -0.75, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["royal_commends_register_desk", -2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["royal_sky_lantern_stand", 2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["royal_egg_cradle_nest", -2.6, 1.9, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["royal_windscript_banner_rack", 2.6, 1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/grandmaster_aerie_interiors_b26/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "GrandmasterAerieB26_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("grandmaster_aerie_b26_kind", row[0])
		node.set_meta("grandmaster_aerie_b26_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
