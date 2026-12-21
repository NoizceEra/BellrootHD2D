extends RefCounted
## Driftglass/moonweave interiors batch 12 kit
## (art/models/driftglass_moonweave_interiors_b12,
## docs/DRIFTGLASS_MOONWEAVE_INTERIORS_B12_KIT.md) placed
## inside driftglass and moonweave_reading (both 7-PLAN-GLB
## tier queued by amber/dewdrift b11), six keeper-trade
## props each, distinct from existing bespoke and code
## furniture: Driftglass Archive kinship balance, fragment
## refraction lightbox, gift parcel wrapping bench,
## disputed-year chronology wheel, journey-tag ribbon rack
## and dual-signature comparison frame (Eris/Mira);
## Moonweave Reading Room blue-ink brewing vat, story-bundle
## binding bench, chorling ink wash basin, lamp-trimming
## stand, unreturned-traveller peg rail and margin-bridge
## chart frame (Quill/Tavian). Local coords: room is 12x9,
## x -6..6, z -4.5 north wall .. 4.5 entry. Both rooms:
## inner flanks (+-2.7,-1.75 / +-2.7,1.7) clear of archive
## stacks, globe, rug and spots; narrow side-gap frames
## (+-5.25,0.2) between the archive book stacks.
## Clear of cloudgrove b1+b3 rows, thin PLAN+PLAN2 rows,
## archive stacks/globe/shelves, entry corridor and
## entry/rest/inspect/chest/gather/counter/resident spots.
## Built from Interiors._room, so props stream with their
## room and bake into the room surface via room-props join
## (#654): no net new draws, none outdoors. Shared
## vertex-colour material, shadow off, no new lights
## (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"driftglass": [
		["driftglass_kinship_balance", -2.7, -1.75, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.8)],
		["driftglass_refraction_lightbox", 2.7, -1.75, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["driftglass_gift_parcel_bench", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["driftglass_disputed_year_wheel", 2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.15, 1, 0.9)],
		["driftglass_journey_tag_rack", -5.25, 0.2, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.9)],
		["driftglass_dual_signature_frame", 5.25, 0.2, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.9)],
	],
	"moonweave_reading": [
		["moonweave_blue_ink_vat", -2.7, -1.75, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["moonweave_story_binding_bench", 2.7, -1.75, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["moonweave_chorling_wash_basin", -2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.05, 1, 0.85)],
		["moonweave_lamp_trimming_stand", 2.7, 1.7, 0.0, 0.6, 0.0, Vector3(1.1, 1, 0.8)],
		["moonweave_unreturned_peg_rail", -5.25, 0.2, PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.9)],
		["moonweave_margin_bridge_chart", 5.25, 0.2, -PI / 2.0, 0.6, 0.0, Vector3(0.65, 1, 0.9)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/driftglass_moonweave_interiors_b12/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "DriftglassMoonweaveB12_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("driftglass_moonweave_b12_kind", row[0])
		node.set_meta("driftglass_moonweave_b12_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
