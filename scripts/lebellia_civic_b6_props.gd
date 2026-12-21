extends RefCounted
## Lebellia civic interiors batch 6 kit
## (art/models/lebellia_civic_interiors_b6,
## docs/LEBELLIA_CIVIC_INTERIORS_B6_KIT.md) placed inside the
## two capital civic rooms with no bespoke kit yet, six
## keeper-trade props each, distinct from the thin-room pair
## and code furniture: Observatory charter route cord board,
## lens cleaning bench, survey chain reel rack, star-fixing
## slate stand, rumor-checking ledger desk and lower survey
## marker crate (Surveyor Vesper); Posthouse uncharted-letter
## blank shelf, wax seal warming stand, traveler bundle tie
## rack, road-home parcel cradle, returned-letter reading
## desk and dispatch bell rope stand (Postkeeper Lint).
## Local coords: room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. Side-wall props take the north/mid segments
## (x +-5.15, z -3.3/-0.6 observatory, z -2.95/-0.6 posthouse
## nudged south to clear the pigeonholes at x +-4.5, z -3.9,
## yaw +-PI/2, scale 0.75); south entry flanks sit at
## (x +-3.0, z 3.7, yaw 0, scale 0.85). Clear of civic code
## furniture (x +-3.7, z -1.9), north wall panels
## (x +-4.6, z -4.11), thin-room pair (observatory
## (-5.1,3.15)/(5.0,1.7), posthouse (-5.0,3.2)/(5.0,1.7)),
## record stand (0,-2.15), host (-3.9,2.2), entry corridor
## (x -1.4..1.4) and entry/rest/inspect/chest/gather/counter
## spots. Built from Interiors._room, so props stream with
## their room (room_stream keeps <=2 rooms live): 6 draw calls
## per dressed room, none outdoors. Shared vertex-colour
## material, shadow off, no new lights (C04.7/C04.8). 2.5D
## set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"lebellia_observatory": [
		["observatory_charter_route_cord_board", -5.15, -3.3, PI / 2.0, 0.75, 0.0, Vector3(0.72, 1, 1.18)],
		["observatory_lens_cleaning_bench", 5.15, -3.3, -PI / 2.0, 0.75, 0.0, Vector3(0.8, 1, 1.4)],
		["observatory_survey_chain_reel_rack", -5.15, -0.6, PI / 2.0, 0.75, 0.0, Vector3(0.7, 1, 1.1)],
		["observatory_star_fixing_slate_stand", 5.15, -0.6, -PI / 2.0, 0.75, 0.0, Vector3(0.68, 1, 1.3)],
		["observatory_rumor_checking_ledger_desk", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.65, 1, 0.92)],
		["observatory_lower_survey_marker_crate", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.48, 1, 0.85)],
	],
	"lebellia_posthouse": [
		["posthouse_uncharted_letter_blank_shelf", -5.15, -2.95, PI / 2.0, 0.75, 0.0, Vector3(0.7, 1, 1.05)],
		["posthouse_wax_seal_warming_stand", 5.15, -2.95, -PI / 2.0, 0.75, 0.0, Vector3(0.72, 1, 1.12)],
		["posthouse_traveler_bundle_tie_rack", -5.15, -0.6, PI / 2.0, 0.75, 0.0, Vector3(0.72, 1, 1.38)],
		["posthouse_road_home_parcel_cradle", 5.15, -0.6, -PI / 2.0, 0.75, 0.0, Vector3(0.74, 1, 1.18)],
		["posthouse_returned_letter_reading_desk", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.65, 1, 0.92)],
		["posthouse_dispatch_bell_rope_stand", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(0.76, 1, 1.0)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/lebellia_civic_interiors_b6/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "LebelliaCivicB6_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("lebellia_civic_b6_kind", row[0])
		node.set_meta("lebellia_civic_b6_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
