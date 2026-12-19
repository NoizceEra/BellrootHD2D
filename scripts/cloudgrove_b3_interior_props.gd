extends RefCounted
## Cloudgrove interiors batch 3 kit
## (art/models/cloudgrove_interiors_b3,
## docs/CLOUDGROVE_INTERIORS_B3_KIT.md) placed inside the six
## thinnest Cloudgrove rooms (audit #252), two area-specific props
## each: Dewdrift Conservatory dew funnel rack + mist pump bench,
## Cloudbell Bellhouse tuning fork rack + rope winch, Skyhall
## council perch arc + sky chart easel, Driftglass Archive shard
## cabinet + ledger sorting desk, Moonweave Reading Room blue ink
## desk + crossing ledger stand (Quill), Silverwind Herbarium herb
## press table + seed journal desk (Serein). Local coords: room is
## 12x9, x -6..6, z -4.5 north wall .. 4.5 entry. Existing bespoke
## GLBs (nursery tray/baskets/route shelf/reading nook north,
## bell frame east, windscript dais north platform), kind
## furnishings (greenhouse beds x +-4.8, archive shelves x +-4.5,
## bellhouse bells/plinth, hall pillars/platform), entry corridor
## (x -1.4..1.4, z 1.3..4.5) and entry/rest/inspect/chest/gather/
## counter spots all stay clear: greenhouse pair flanks the north
## bespoke prop (x +-3.2, z -3.55, scale 0.85, clear of beds),
## archive/hall pairs hug SW/E walls (x +-5.1, z 3.15, scale 0.9),
## bellhouse pair west wall + SE corner clear of the bell frame.
## Built from Interiors._room, so props stream with their room
## (room_stream keeps <=2 rooms live): 2 draw calls per dressed
## room, none outdoors. Shared vertex-colour material, shadow off,
## no new lights (C04.7/C04.8).
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"dewdrift": [
		["dewdrift_dew_funnel_rack", -3.2, -3.55, 0.0, 0.85, 0.0, Vector3(1.9, 1, 1.2)],
		["dewdrift_mist_pump_bench", 3.2, -3.55, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.4)],
	],
	"cloudbell": [
		["cloudbell_tuning_fork_rack", -5.1, 2.9, PI / 2.0, 0.9, 0.0, Vector3(1.3, 1, 2.0)],
		["cloudbell_rope_winch", 5.1, 3.55, -PI / 2.0, 0.85, 0.0, Vector3(1.4, 1, 1.9)],
	],
	"throne": [
		["skyhall_council_perch_arc", -5.1, 3.15, PI / 2.0, 0.9, 0.0, Vector3(1.3, 1, 2.2)],
		["skyhall_sky_chart_easel", 5.1, 3.15, -PI / 2.0, 0.9, 0.0, Vector3(1.3, 1, 1.7)],
	],
	"driftglass": [
		["driftglass_shard_cabinet", -5.1, 3.15, PI / 2.0, 0.9, 0.0, Vector3(1.3, 1, 2.0)],
		["driftglass_ledger_sorting_desk", 5.1, 3.15, -PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 1.9)],
	],
	"moonweave_reading": [
		["moonweave_blue_ink_desk", -5.1, 3.15, PI / 2.0, 0.9, 0.0, Vector3(1.5, 1, 2.0)],
		["moonweave_crossing_ledger_stand", 5.1, 3.15, -PI / 2.0, 0.9, 0.0, Vector3(1.3, 1, 1.6)],
	],
	"silverwind_herbarium": [
		["silverwind_herb_press_table", -3.2, -3.55, 0.0, 0.85, 0.0, Vector3(1.8, 1, 1.4)],
		["silverwind_seed_journal_desk", 3.2, -3.55, 0.0, 0.85, 0.0, Vector3(1.7, 1, 1.4)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/cloudgrove_interiors_b3/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "CloudgroveB3_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("cloudgrove_b3_kind", row[0])
		node.set_meta("cloudgrove_b3_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
