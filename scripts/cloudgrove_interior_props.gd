extends RefCounted
## Cloudgrove interiors kit batch 1 (art/models/cloudgrove_interiors,
## docs/CLOUDGROVE_INTERIORS_KIT.md) placed inside the real rooms:
## the Perch Inn gets its perch-rail counter on the east wall and a
## roost bunk SW; Dewdrift Conservatory its suspended nursery trays
## on the north wall; the Cloudbell Bellhouse its fixed bell frame
## east; Kitefen Atelier the kite workbench west and silk rack east;
## Zephyr Observatory the star chart table SW and lens telescope SE;
## Driftglass Archive the route-shard shelf north; Moonweave Reading
## Room its crescent nook north; Silverwind Herbarium the suspended
## root baskets north; the Skyhall its windscript dais on the
## existing north platform. Owl sky/academy identity, distinct from
## Chimecross and Willowmere. Local coords: room is 12x9, x -6..6,
## z -4.5 north wall .. 4.5 entry. Existing kind furnishings (inn
## beds NW + hospitality table, greenhouse beds x +-4.8, bellhouse
## bells/plinth, atelier tables/sails, observatory lens/barrels,
## archive shelves x +-4.5 + globe, hall pillars/platform), entry
## corridor (x -1.4..1.4, z 1.3..4.5), rest/inspect/chest/gather
## spots all stay clear; colliders on large furniture only (nursery
## tray, reading nook, herbarium baskets none, per kit doc). Built
## from Interiors._room, so props stream with their room
## (room_stream keeps <=2 rooms live): 1-2 draw calls per room,
## none outdoors. Shared vertex-colour material, shadow off,
## no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"perch": [
		["perch_inn_counter", 5.2, -0.6, -PI / 2.0, 1.0, 0.0, Vector3(1.6, 1, 2.4)],
		["perch_roost_bunk", -4.6, 2.6, 0.0, 1.0, 0.0, Vector3(2.4, 1, 1.5)],
	],
	"dewdrift": [
		["dewdrift_nursery_tray", 0.0, -3.6, 0.0, 1.0, 0.0, Vector3.ZERO],
	],
	"cloudbell": [
		["cloudbell_bell_frame", 5.0, 1.2, -PI / 2.0, 1.0, 0.0, Vector3(1.3, 1, 2.7)],
	],
	"kitefen": [
		["kitefen_kite_workbench", -5.0, 0.8, PI / 2.0, 1.0, 0.0, Vector3(1.6, 1, 2.4)],
		["kitefen_silk_rack", 5.2, 0.6, -PI / 2.0, 1.0, 0.0, Vector3(1.1, 1, 2.6)],
	],
	"zephyr": [
		["zephyr_star_chart_table", -4.2, 2.4, 0.0, 1.0, 0.0, Vector3(2.4, 1, 2.1)],
		["zephyr_lens_telescope", 4.4, 2.3, -0.4, 1.0, 0.0, Vector3(2.3, 1, 1.6)],
	],
	"driftglass": [
		["driftglass_route_shelf", 0.0, -3.6, 0.0, 1.0, 0.0, Vector3(2.7, 1, 1.1)],
	],
	"moonweave_reading": [
		["moonweave_reading_nook", 0.0, -3.2, 0.0, 1.0, 0.0, Vector3.ZERO],
	],
	"silverwind_herbarium": [
		["silverwind_herbarium_baskets", 0.0, -3.5, 0.0, 1.0, 0.0, Vector3.ZERO],
	],
	"throne": [
		["skyhall_windscript_dais", 0.0, -3.2, 0.0, 0.8, 0.3, Vector3(2.3, 1, 2.1)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/cloudgrove_interiors/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CloudgroveInterior_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("cloudgrove_interior_kind", row[0])
		node.set_meta("cloudgrove_interior_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
