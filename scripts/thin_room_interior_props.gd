extends RefCounted
## Thin-room interior enrichment (placement 2026-12-18): the four
## thinnest non-Cloudgrove rooms from the interior audit (1 bespoke
## GLB each) get +2 second-instance area props apiece, no new kit,
## no new bytes. Tansy's smithy reads as a bellsmith's workshop
## (bell mould rack east, polishing bench west, forge/kettle/
## anvil untouched); each rootway is dressed by its two endpoint
## trades, so the passage joins its places: bramble seed tally
## (Alder) + oldroot calendar ring (Sedge), sky upside-down map
## board (Lark) + sail pattern frame (Cirrus), fen tide-thread
## rack (Nerin) + guestbook stand (Mallow's flood accounts).
## Local coords: room 12x9, x -6..6, z -4.5 north wall .. 4.5
## entry. Entry corridor (x -1.4..1.4, z 1.3..4.5), entry/rest/
## inspect/chest/gather spots, root exits/columns/mat, forge/
## anvil/table and Flint's disc stay clear; side/north walls only
## so the authored 2.5D camera line stays open. Built from
## Interiors._room, so props stream with their room: +2 draw
## calls per room, none outdoors. Shared vertex-colour material,
## shadow off, no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kit, kind, local_x, local_z, yaw, scale,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"smithy": [
		["lebellia_civic_interiors_b2", "foundry_bell_mould_rack", 5.15, 0.9, -PI / 2.0, 0.9, Vector3(1.2, 1, 2.0)],
		["lebellia_civic_interiors_b2", "foundry_polishing_bench", -4.95, 1.6, PI / 2.0, 0.9, Vector3(1.5, 1, 2.1)],
	],
	"bramble_rootway": [
		["hinterland_interiors", "bramble_seed_tally_board", 2.9, -3.8, 0.0, 0.9, Vector3(2.3, 1, 1.1)],
		["hinterland_interiors", "oldroot_calendar_ring", -5.15, -1.3, PI / 2.0, 0.9, Vector3(1.3, 1, 2.3)],
	],
	"sky_rootway": [
		["hinterland_interiors_b2", "nimbus_upside_down_map_board", -2.9, -3.85, 0.0, 0.95, Vector3(1.9, 1, 1.1)],
		["hinterland_interiors_b2", "aether_sail_pattern_frame", 5.15, -1.3, -PI / 2.0, 0.95, Vector3(1.2, 1, 1.9)],
	],
	"fen_rootway": [
		["hinterland_interiors", "moonreed_tide_thread_rack", -5.1, -1.3, PI / 2.0, 0.9, Vector3(1.3, 1, 2.1)],
		["hinterland_interiors", "tideglass_guestbook_stand", 5.1, 0.9, -PI / 2.0, 0.9, Vector3(1.5, 1, 2.0)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/%s/%s.glb" % [row[0], row[1]]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "ThinRoomInterior_" + row[1]
		node.position = c + Vector3(row[2], 0.0, row[3])
		node.rotation.y = row[4]
		node.scale = Vector3.ONE * row[5]
		node.set_meta("thin_room_interior_kind", row[1])
		node.set_meta("thin_room_interior_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[2], 0.5, row[3]), block)
