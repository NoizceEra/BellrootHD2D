extends RefCounted
## Library/palace interiors batch 25 kit
## (art/models/library_palace_interiors_b25,
## docs/LIBRARY_PALACE_INTERIORS_B25_KIT.md) placed
## inside cloudgrove_forbidden_library (Forbidden
## Library, eternal_library) and
## cloudgrove_eternal_palace (Palace of the Eternal
## Scholars, eternal_trial), documented next slice
## after b24 convocation/proving (#778), thinnest tier
## (4 PLAN GLBs each, no b11-b24 6-prop keeper kit),
## six keeper props each, distinct from library
## furnish (archive stacks x +-3.7 z -3.0/0.1, lens
## north centre) and palace furnish (floor sigil,
## arch, beacons, reliquary, lens) and thin
## PLAN+PLAN2 pairs (blank folio press, seal stamp
## desk, windscript drying rack, feather quill
## cabinet / blank folio press, prism lens shelf,
## first-flight honor board, bound volume cradle
## rack): library chained blank folio cradle, seal
## chain stand, blank index card cabinet, reading
## perch, lens polishing bench and redacted scroll
## shelf; palace blank final accord lectern, scholar
## perch throne, guardian brazier stand, blank relic
## tablet shelf, star crown stand and accord seal
## press.
## Local coords: room is 12x9, x -6..6, z -4.5 north
## wall .. 4.5 entry. Inner-flank columns x -2.6/+2.6;
## library z -1.45/1.45/2.55 (rows nudged from b24 so
## footprints clear the archive stacks at z 0.1),
## palace z -1.35/0.0/2.15 as b24 proving (clear of
## floor sigil and guardian spawn at z -0.8), leaving
## wall/north/south gaps free for the placement lane.
## Clear of archive stacks, lens, sigil, arch,
## beacons, reliquary, thin PLAN+PLAN2 rows, entry
## corridor and entry/rest/inspect/chest/gather/
## counter spots (smoke-asserted). Built from
## Interiors._room, so props stream with their room
## and bake into the room surface via room-props join
## (#654): no net new draws, none outdoors. Shared
## vertex-colour material, shadow off, no new lights
## (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"cloudgrove_forbidden_library": [
		["library_chained_folio_cradle", -2.6, -1.45, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["library_seal_chain_stand", 2.6, -1.45, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["library_index_card_cabinet", -2.6, 1.45, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["library_reading_perch", 2.6, 1.45, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["library_lens_polishing_bench", -2.6, 2.55, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["library_redacted_scroll_shelf", 2.6, 2.55, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
	"cloudgrove_eternal_palace": [
		["palace_accord_lectern", -2.6, -1.35, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["palace_scholar_perch_throne", 2.6, -1.35, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["palace_guardian_brazier_stand", -2.6, 0.0, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["palace_relic_tablet_shelf", 2.6, 0.0, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["palace_star_crown_stand", -2.6, 2.15, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["palace_accord_seal_press", 2.6, 2.15, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/library_palace_interiors_b25/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "LibraryPalaceB25_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("library_palace_b25_kind", row[0])
		node.set_meta("library_palace_b25_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
