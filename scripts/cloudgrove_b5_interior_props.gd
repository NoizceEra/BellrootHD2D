extends RefCounted
## Cloudgrove interiors batch 5 kit
## (art/models/cloudgrove_interiors_b5,
## docs/CLOUDGROVE_INTERIORS_B5_KIT.md) placed inside six
## owl/sky rooms, two area-specific props each, distinct from
## the hinterland_b2, cloudgrove and thin-room props already
## there: Aetherfern Windhouse gust-threading wheel + spar
## bending jig (Cirrus sailwright), Starweft Lens Tower
## moonphase dial stand + prism spectroscope bench (Vesper
## sky observer), Nimbus Wayfarer's Camp altitude barometer
## post + waypoint pennant rack (Lark cartographer), Perch
## Inn traveler cloak peg rail + night-sky tea trolley,
## Kitefen Atelier wind-knot tying frame + pigment paint-pot
## shelf, Zephyr Observatory orbital orrery table + meteor
## sample cabinet. Local coords: room is 12x9, x -6..6,
## z -4.5 north wall .. 4.5 entry. Existing side/south props
## and kind furnishings (atelier tables x +-3.9 z -1.8,
## observatory lens (3.7,-1.7) + barrels x -3.7/-2.2 z -2.8,
## home cot/table, inn beds x -4.9/-3.4/-1.9 + owl cluster
## (4.9,-3.6), north-wall shelves x +-1.8 z -4.2) leave the
## north-wall band free, so all twelve props take it
## (z -3.1, scale 0.85) in the gaps each room leaves. Entry
## corridor (x -1.4..1.4, z 1.3..4.5) and entry/rest/
## inspect/chest/gather/counter spots, resident spot
## (-3.55,2.65) and rootway grate (3,2.15) all stay clear.
## Built from Interiors._room, so props stream with their
## room (room_stream keeps <=2 rooms live): 2 draw calls per
## dressed room, none outdoors. Shared vertex-colour
## material, shadow off, no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"aether_windhouse": [
		["aether_gust_threading_wheel", -1.9, -3.1, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.25)],
		["aether_spar_bending_jig", 1.9, -3.1, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.25)],
	],
	"starweft_lens": [
		["starweft_moonphase_dial_stand", -0.45, -3.1, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.25)],
		["starweft_prism_spectroscope_bench", 1.65, -3.1, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.25)],
	],
	"nimbus_camp": [
		["nimbus_altitude_barometer_post", -1.9, -3.1, 0.0, 0.85, 0.0, Vector3(1.5, 1, 1.15)],
		["nimbus_waypoint_pennant_rack", 2.1, -3.1, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.15)],
	],
	"perch": [
		["perch_traveler_cloak_peg_rail", 0.3, -3.1, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.05)],
		["perch_night_sky_tea_trolley", 2.6, -3.1, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.35)],
	],
	"kitefen": [
		["kitefen_wind_knot_tying_frame", -1.9, -3.1, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.1)],
		["kitefen_pigment_paint_pot_shelf", 1.9, -3.1, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.1)],
	],
	"zephyr": [
		["zephyr_orbital_orrery_table", -0.45, -3.1, 0.0, 0.85, 0.0, Vector3(1.6, 1, 1.55)],
		["zephyr_meteor_sample_cabinet", 1.65, -3.1, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.15)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/cloudgrove_interiors_b5/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CloudgroveB5_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("cloudgrove_b5_kind", row[0])
		node.set_meta("cloudgrove_b5_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
