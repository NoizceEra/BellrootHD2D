extends RefCounted
## Chimecross interiors batch 3 kit
## (art/models/chimecross_interiors_b3,
## docs/CHIMECROSS_INTERIORS_B3_KIT.md) placed inside six
## frog rooms, two area-specific props each, distinct from the
## chimecross_interiors, b2 and thin-room props already there:
## Drowsy Lily rain-gauge stand + lily-pad coat tree, Bramble's
## reed basket weaving frame + ribbon spool rack, Tansy's bell
## clapper display rack + lily ash sifter, Puddle's rain-barrel
## dipper stand + cork sorting tray table, Mill House flour-dust
## bellows stand + lily seed winnow fan, Bellkeeper Cottage bell
## rope coil stand + Chorling perch ladder (north wall kept for
## player furnishing; east/west walls only). Local coords: room
## 12x9, x -6..6, z -4.5 north wall .. 4.5 entry. Slim props
## take north gaps (inn between beds/window seat, brewery
## between vats/herb rack, mill between millstone/gear bench);
## side props take free wall bands clear of wardrobes, crates,
## barrels, thin-room and b2 layers; entry corridor
## (x -1.4..1.4, z 1.3..4.5) and entry/rest/inspect/chest/
## gather/counter spots stay clear. Built from Interiors._room,
## so props stream with their room: 2 draw calls per dressed
## room, none outdoors. Shared vertex-colour material, shadow
## off, no new lights (C04.7/C04.8). 2.5D set dressing.
const Scenery := preload("res://scripts/scenery.gd")

## room -> rows of [kind, local_x, local_z, yaw, scale, lift_y,
## collider size (Vector3.ZERO = none)]
const PLAN := {
	"inn": [
		["inn_rain_gauge_stand", -0.6, -3.0, 0.0, 0.85, 0.0, Vector3(1.5, 1, 0.7)],
		["inn_lily_pad_coat_tree", 3.4, 3.7, 0.0, 0.8, 0.0, Vector3(1.35, 1, 1.2)],
	],
	"store": [
		["store_reed_basket_weaving_frame", -5.15, -1.9, PI / 2.0, 0.8, 0.0, Vector3(1.0, 1, 1.7)],
		["store_bramble_ribbon_spool_rack", 5.15, 0.8, -PI / 2.0, 0.85, 0.0, Vector3(0.85, 1, 1.2)],
	],
	"smithy": [
		["smithy_bell_clapper_display_rack", 3.4, -3.35, 0.0, 0.8, 0.0, Vector3(1.7, 1, 1.05)],
		["smithy_lily_ash_sifter", -3.4, 3.7, 0.0, 0.8, 0.0, Vector3(1.5, 1, 1.1)],
	],
	"brewery": [
		["brew_rain_barrel_dipper_stand", 0.2, -3.15, 0.0, 0.85, 0.0, Vector3(1.55, 1, 0.7)],
		["brew_cork_sorting_tray_table", -5.15, -1.9, PI / 2.0, 0.8, 0.0, Vector3(1.15, 1, 1.65)],
	],
	"mill": [
		["mill_flour_dust_bellows_stand", -1.2, -3.35, 0.0, 0.85, 0.0, Vector3(1.2, 1, 0.7)],
		["mill_lily_seed_winnow_fan", -2.05, 3.7, 0.0, 0.85, 0.0, Vector3(1.2, 1, 0.95)],
	],
	"bellkeeper_cottage": [
		["keeper_bell_rope_coil_stand", 5.15, -1.6, -PI / 2.0, 0.8, 0.0, Vector3(1.05, 1, 1.7)],
		["keeper_chorling_perch_ladder", -5.15, 1.3, PI / 2.0, 0.8, 0.0, Vector3(1.15, 1, 1.35)],
	],
}

static func build(world: Node, id: String, c: Vector3) -> void:
	if not PLAN.has(id):
		return
	for row in PLAN[id]:
		var path := "res://art/models/chimecross_interiors_b3/%s.glb" % row[0]
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		if node == null:
			continue
		node.name = "ChimecrossB3_" + row[0]
		node.position = c + Vector3(row[1], row[5], row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * row[4]
		node.set_meta("chimecross_b3_kind", row[0])
		node.set_meta("chimecross_b3_room", id)
		world.add_child(node)
		for mesh in node.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = Scenery.vertex_material(false)
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var block: Vector3 = row[6]
		if block != Vector3.ZERO:
			world._collider(c + Vector3(row[1], 0.5, row[2]), block)
