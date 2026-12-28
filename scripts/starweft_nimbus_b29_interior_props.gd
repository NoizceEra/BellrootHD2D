extends RefCounted
## Starweft/nimbus interiors batch 29 kit
## (art/models/starweft_nimbus_interiors_b29,
## docs/STARWEFT_NIMBUS_INTERIORS_B29_KIT.md) placed
## inside starweft_lens (Starweft Lens Tower, Vesper
## sky observer) and nimbus_camp (Nimbus Wayfarer's
## Camp, Lark cartographer), next thinnest
## non-Willowmere pair queued by b28 (#853);
## willowmere untouched (Hermes lane). Six keeper
## props each, distinct from starweft b2/b5/b9 kits
## (lens cradle, star chart desk, skydew still,
## starpip perch, moonphase dial, prism
## spectroscope, lens polishing turntable, thread
## spool cabinet, eclipse shutter crank, dewpoint
## hygrometer, constellation naming slate rack,
## counterweight chain hoist) and nimbus b2/b5/b10
## kits (upside-down map board, driftglass sorter,
## camp log stand, coppercoil pack, altitude
## barometer, waypoint pennant rack, route thread
## spool rack, sky-current kite cradle, waypoint
## lantern shelf, map drying line frame, travelling
## kettle tripod, pack mending bench): starweft
## meridian sighting frame, blank star atlas
## cabinet, lens hood storage rack, brass eyepiece
## case bench, star-thread weaving loom and
## celestial globe cradle stand; nimbus blank
## itinerary board stand, tent canvas patch frame,
## wayfarer cloak airing rack, route cord measuring
## bench, blank waypoint letter box and sun-shadow
## sighting staff rack.
## Local coords: room is 12x9, x -6..6, z -4.5 north
## wall .. 4.5 entry. Inner-flank columns x -2.6/+2.6,
## z -0.85/0.2/1.9 west both rooms; starweft
## east-north narrow atlas rack (2.3,-0.55) clear of
## the observatory lens (3.7,-1.7); nimbus east rows
## z -0.25/1.3/2.9 clear of the home table (2.8,-1.2)
## and sky-rootway grate (3,2.15); wall/north/south
## gaps left free for the placement lane. Clear of
## b2/b5/b9/b10 kits, furnish, resident spot
## (-3.55,2.65), entry corridor and entry/rest/
## inspect/chest/gather/counter spots
## (smoke-asserted). Built from Interiors._room, so
## props stream with their room and bake into the
## room surface via room-props join (#654): no net
## new draws, none outdoors. Shared vertex-colour
## material, shadow off, no new lights
## (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"starweft_lens": [
		["starweft_meridian_sighting_frame", -2.6, -0.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["starweft_blank_star_atlas_cabinet", 2.3, -0.55, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["starweft_lens_hood_storage_rack", -2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["starweft_brass_eyepiece_case_bench", 2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["starweft_star_thread_weaving_loom", -2.6, 1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["starweft_celestial_globe_cradle_stand", 2.6, 1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
	"nimbus_camp": [
		["nimbus_blank_itinerary_board_stand", -2.6, -0.85, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["nimbus_tent_canvas_patch_frame", 2.6, -0.25, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["nimbus_wayfarer_cloak_airing_rack", -2.6, 0.2, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["nimbus_route_cord_measuring_bench", 2.6, 1.3, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["nimbus_blank_waypoint_letter_box", -2.6, 1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["nimbus_sun_shadow_sighting_staff_rack", 2.6, 2.9, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/starweft_nimbus_interiors_b29/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "StarweftNimbusB29_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("starweft_nimbus_b29_kind", row[0])
		node.set_meta("starweft_nimbus_b29_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
