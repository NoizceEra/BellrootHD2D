extends RefCounted
## Convocation/proving interiors batch 24 kit
## (art/models/convocation_proving_interiors_b24,
## docs/CONVOCATION_PROVING_INTERIORS_B24_KIT.md) placed
## inside cloudgrove_convocation (Hall of the Five
## Orders, academy_orders) and cloudgrove_proving
## (Astral Proving Grounds, astral_proving), documented
## next slice after b23 celestial/gardens (#772),
## thinnest tier (4 PLAN GLBs each, no b11-b23 6-prop
## keeper kit), six keeper props each, distinct from
## convocation furnish (scrollracks + scriptorium north,
## order banners mid-room at x +-3.2 z 0.2) and proving
## furnish (floor sigil, arch, beacons, reliquary) and
## thin PLAN+PLAN2 pairs (festival sash stand, guild
## banner stand, council perch arc, tie-free banner
## post / moonphase dial, orrery, spectroscope, lens
## shelf): convocation blank order roster lectern,
## five-seat order perch, blank motion tablet shelf,
## order sash press, speaking perch and blank charter
## scroll cabinet; proving blank trial slate stand,
## sigil ring stand, star-lane marker posts, blank
## score tablet shelf, trial start bell stand and
## candidate perch rail.
## Local coords: room is 12x9, x -6..6, z -4.5 north
## wall .. 4.5 entry. Inner-flank columns x -2.6/+2.6;
## convocation z -1.5/-0.6/2.15 (rows nudged from b23's
## -1.35/0.0/2.15 so footprints clear the order banners
## at z 0.2), proving z -1.35/0.0/2.15 as b23, leaving
## wall/north/south gaps free for the placement lane.
## Clear of scrollracks, scriptorium, banners, sigil,
## arch, beacons, reliquary, thin PLAN+PLAN2 rows, entry
## corridor and entry/rest/inspect/chest/gather/counter
## spots (smoke-asserted). Built from Interiors._room,
## so props stream with their room and bake into the
## room surface via room-props join (#654): no net new
## draws, none outdoors. Shared vertex-colour material,
## shadow off, no new lights (C04.7/C04.8). 2.5D set
## dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"cloudgrove_convocation": [
		["convocation_roster_lectern", -2.6, -1.5, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["convocation_five_seat_perch", 2.6, -1.5, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["convocation_motion_tablet_shelf", -2.6, -0.6, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["convocation_sash_press", 2.6, -0.6, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["convocation_speaking_perch", -2.6, 2.15, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["convocation_charter_scroll_cabinet", 2.6, 2.15, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
	"cloudgrove_proving": [
		["proving_trial_slate_stand", -2.6, -1.35, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["proving_sigil_ring_stand", 2.6, -1.35, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["proving_star_lane_markers", -2.6, 0.0, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["proving_score_tablet_shelf", 2.6, 0.0, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["proving_start_bell_stand", -2.6, 2.15, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["proving_candidate_perch_rail", 2.6, 2.15, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/convocation_proving_interiors_b24/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "ConvocationProvingB24_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("convocation_proving_b24_kind", row[0])
		node.set_meta("convocation_proving_b24_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
