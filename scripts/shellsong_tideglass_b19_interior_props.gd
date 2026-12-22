extends RefCounted
## Shellsong/tideglass interiors batch 19 kit
## (art/models/shellsong_tideglass_interiors_b19,
## docs/SHELLSONG_TIDEGLASS_INTERIORS_B19_KIT.md) placed
## inside shellsong_vault (Shellsong Shellhouse, Tallow
## the shell archivist, 8 PLAN GLBs) and tideglass_lodge
## (Tideglass Stilt Retreat, Mallow the marsh host,
## 8 PLAN GLBs), last two of the hinterland four queued
## by b18 #737, six keeper-trade props each, distinct
## from existing bespoke and code furniture: Tallow
## journey tablet sorter (rows, not years), same-crossing
## pair (neither corrected), amber listening stand,
## undated tablet cradle (empty tag hook), thimblecrab
## ink desk and flood-line reed gauge (second line
## beneath the oldest); Mallow both-sides guest ledger
## desk, passage drawing bench (guest drawing kept),
## mist tea trolley, stilt tide staff rack, guest slipper
## bench and mooring lantern stand. Local coords: room
## is 12x9, x -6..6, z -4.5 north wall .. 4.5 entry.
## Inner-flank segments only, leaving placement b27
## wall/north/south gaps free in the same rooms:
## shellsong inner columns x -2.7 (z -1.9/-0.1/1.7) and
## x 2.7 (z -1.75/0.1) plus SE pocket (2.1,1.55);
## tideglass inner flanks (-2.45,-1.9 / 2.7,-2.6 clear
## of the table / -2.7,1.7 / -2.7,-0.1 / 3.3,-0.1) plus
## SE pocket (2.1,1.55). Clear of archive shelves/globe,
## cot/table, resident spot, rootway grate, inspect
## pedestal, thin PLAN+PLAN2 rows, entry corridor and
## entry/rest/inspect/chest/gather/counter spots. Built
## from Interiors._room, so props stream with their room
## and bake into the room surface via room-props join
## (#654): no net new draws, none outdoors. Shared
## vertex-colour material, shadow off, no new lights
## (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"shellsong_vault": [
		["shellsong_journey_tablet_sorter", -2.7, -1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["shellsong_same_crossing_pair", 2.7, -1.75, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["shellsong_amber_listening_stand", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["shellsong_undated_tablet_cradle", 2.1, 1.55, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["shellsong_thimblecrab_ink_desk", -2.7, -0.1, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["shellsong_flood_line_reed_gauge", 2.7, 0.1, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
	],
	"tideglass_lodge": [
		["tideglass_both_sides_ledger_desk", -2.45, -1.9, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["tideglass_passage_drawing_bench", 2.7, -2.6, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["tideglass_mist_tea_trolley", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.7)],
		["tideglass_stilt_tide_staff_rack", 2.1, 1.55, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["tideglass_guest_slipper_bench", -2.7, -0.1, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
		["tideglass_mooring_lantern_stand", 3.3, -0.1, 0.0, 0.6, 0.0, Vector3(0.9, 1, 0.65)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/shellsong_tideglass_interiors_b19/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "ShellsongTideglassB19_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("shellsong_tideglass_b19_kind", row[0])
		node.set_meta("shellsong_tideglass_b19_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
