extends RefCounted
## Lebellia civic interiors batch 4 kit
## (art/models/lebellia_civic_interiors_b4,
## docs/LEBELLIA_CIVIC_INTERIORS_B4_KIT.md) placed inside the
## three capital rooms that had zero bespoke GLBs before (code
## furniture only), four keeper/inspect-text props each:
## Hearthroot Inn guestbook stand + road-home wish board +
## teacup shelf + traveler pack rack, Charter Hall empty-place
## table + invitation board + expedition shelf + dispatch
## cabinet, Rootsong Reading Hall disputed ledger shelf +
## reading lamp desk + scroll cradle + quiet bell stand.
## Local coords: room is 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. South pair flanks the entry (x +-3.0, z 3.7); north
## props hug the north wall clear of beds/fireplace (hearth),
## charter tables/crates (guildhall) and shelves/globe
## (archive); pack rack on the hearth east wall between fern
## and lantern. Entry corridor (x -1.4..1.4), host disc
## (-3.9,2.2), record stand (0,-2.15) and entry/rest/inspect/
## chest/gather/counter spots all stay clear. Built from
## Interiors._room, so props stream with their room (room_stream
## keeps <=2 rooms live): 4 draw calls per dressed room, none
## outdoors. Shared vertex-colour material, shadow off, no new
## lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"lebellia_hearth": [
		["hearth_guestbook_stand", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.25)],
		["hearth_road_home_board", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.1)],
		["hearth_teacup_shelf", 1.6, -3.85, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.15)],
		["hearth_pack_rack", 5.15, 1.2, -PI / 2.0, 0.85, 0.0, Vector3(1.1, 1, 1.8)],
	],
	"lebellia_guildhall": [
		["guild_empty_place_table", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.45)],
		["guild_invitation_board", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.1)],
		["guild_expedition_shelf", -2.4, -3.85, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.15)],
		["guild_dispatch_cabinet", 2.4, -3.85, 0.0, 0.85, 0.0, Vector3(1.85, 1, 1.2)],
	],
	"lebellia_archive": [
		["archive_disputed_ledger_shelf", -3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.15)],
		["archive_reading_lamp_desk", 3.0, 3.7, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.45)],
		["archive_scroll_cradle", -1.5, -3.85, 0.0, 0.85, 0.0, Vector3(1.45, 1, 1.1)],
		["archive_quiet_bell_stand", 1.5, -3.85, 0.0, 0.85, 0.0, Vector3(1.45, 1, 1.05)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/lebellia_civic_interiors_b4/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "LebelliaCivicB4_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("lebellia_civic_b4_kind", row[0])
		node.set_meta("lebellia_civic_b4_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
