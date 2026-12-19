extends SceneTree
## Hollow Hand kit placement: all 12 props placed exactly once
## across their Chapter IV authored regions (40x26 local) via
## story_kit_props UNDERROOT_PLANS, footprints (manifest size,
## scale) inside the walls and clear of the cross roads, ports,
## authored houses/sites/NPCs and the story/brass kits' props.
## Colliders on landmarks only per docs/HOLLOW_HAND_KIT.md
## (dark switch machine, hand hollow panel, lever row, cable
## spool). Shared vertex-colour material, shadow off, no lights;
## cost is draw calls only while a region streams (max 3 hollow
## props in any one region, C04.7/C04.8). Chorling perch open.
## Run: godot --headless --path . --script res://tools/hollow_hand_placement_smoke.gd
const Props := preload("res://scripts/underroot/story_kit_props.gd")

## East-west road half-width per region (vault/refuge/hushbell wider).
const ROAD_Z := {"underroot_vault": 2.75, "underroot_refuge": 2.1,
	"underroot_hushbell": 2.1}
const LANDMARKS := ["dark_switch_machine", "hand_hollow_wall_panel",
	"switch_lever_row", "coiled_cable_spool"]
## Authored points per region that must stay clear:
## [point, keep-out radius].
const KEEP_CLEAR := {
	"underroot_refuge": [
		[Vector2(16, 0), 3.2], [Vector2(-16, 0), 3.2],
		[Vector2(0, 10), 3.2], # ports
		[Vector2(-16, -5), 3.0], # stonemender Bram
		[Vector2(-10, -5), 3.4], [Vector2(0, -5), 3.4],
		[Vector2(10, -5), 3.4], # service houses
		[Vector2(7.5, 6.6), 3.4], # story warm lamp set
		[Vector2(-8.2, 6.8), 3.4], # brass warm-lamp table
		[Vector2(15, -6.5), 3.4], # brass machine bench
		[Vector2(12, 4.8), 3.0], # gardener Jun (night spot)
	],
	"underroot_hushbell": [
		[Vector2(16, 0), 3.2], [Vector2(-16, 0), 3.2], # ports
		[Vector2(-10, -2.9), 3.0], [Vector2(9, -2.9), 3.0],
		[Vector2(0, 5.2), 3.0], # keepers
		[Vector2(-14, -7.2), 3.6], [Vector2(13.9, -7.2), 3.6], # end houses
		[Vector2(9, -4.2), 3.4], # story lantern post
		[Vector2(12, 6), 3.4], # story chalk-hand switch
		[Vector2(0, 6), 3.4], # remembrance bell
	],
	"underroot_accord": [
		[Vector2(-8, -3), 3.0], [Vector2(8, -3), 3.0], # Marl / Rook
		[Vector2(0, 5.8), 3.4], # authored accord table
		[Vector2(-6.5, 7.5), 3.6], # story silt table
		[Vector2(16, -4.5), 3.6], # story salamander workbench
		[Vector2(-14.5, 5.5), 3.4], # brass planter
		[Vector2(13, 7.5), 3.4], # brass Chorling perch
		[Vector2(-10, -7.8), 3.8], [Vector2(10, -7.8), 3.8], # houses
		[Vector2(-7, 9), 3.2], [Vector2(16, 0), 3.2], # ports
	],
	"underroot_archive": [
		[Vector2(0, -4), 3.0], [Vector2(0, -6.5), 3.0], # machine/gear
		[Vector2(8, 5), 3.0], # salvage site
		[Vector2(16, 0), 3.2], [Vector2(-16, 0), 3.2], # ports
		[Vector2(-16, -6), 3.4], # story brass shelf
		[Vector2(-12.5, 8.5), 3.4], # story root lift
		[Vector2(-7, 10.7), 3.2], # sealed root lift exit
		[Vector2(15.5, -5.5), 3.4], # brass core cradle
		[Vector2(-9, -4.6), 3.4], # brass chalk panel
		[Vector2(14.5, 6), 3.4], # brass valve wheel
	],
	"underroot_annex": [
		[Vector2(-16, 0), 3.2], [Vector2(16, 0), 3.2], # ports
		[Vector2(-16.5, -4.5), 3.6], # story brass shelf
		[Vector2(-16, 6.5), 3.6], # brass shelf arch
		[Vector2(8, -3.7), 3.2], # index desk
		[Vector2(0, 0), 3.4], # central lens
	],
	"underroot_vault": [
		[Vector2(-10, -4), 3.0], [Vector2(0, -4), 3.0], # listen/relay
		[Vector2(12, 4), 3.0], [Vector2(12, -4), 3.0], # custodian
		[Vector2(-15, -6), 3.2], # rest shelter
		[Vector2(-12, 5), 3.0], # listener spawn
		[Vector2(0, -8.5), 3.6], # story lantern cluster
		[Vector2(3, 8.5), 3.6], # story warm lamp set
		[Vector2(16, 8), 3.4], # story Chorling perch
		[Vector2(-12, 8.5), 3.6], # brass lantern row
		[Vector2(12, -8.5), 3.4], # brass promise plinth
		[Vector2(0, 10), 3.2], # south port
	],
}

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("HOLLOW_HAND_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/hollow_hand/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	var placed := {}
	var per_region := {}
	for region in Props.UNDERROOT_PLANS:
		# Kind names unique within a region (node-name collision).
		var kinds := {}
		for row in Props.UNDERROOT_PLANS[region]:
			check(not kinds.has(row[1]),
				"%s kind %s unique in region" % [region, row[1]])
			kinds[row[1]] = true
			if row[0] != "hollow_hand":
				continue
			_check_row(region, row, sizes, placed)
			per_region[region] = int(per_region.get(region, 0)) + 1
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	for region in per_region:
		check(per_region[region] <= 3,
			"%s streams <=3 hollow props (%d)" % [region, per_region[region]])
	# Dressing actually instantiates per region: hollow nodes with the
	# shared material + shadow off, colliders matching the plan rows.
	for region in per_region:
		var parent := Node3D.new()
		root.add_child(parent)
		Props.dress_underroot(parent, region, false)
		var host := parent.get_node_or_null("UnderrootStoryProps")
		check(host != null, region + " dress host built")
		if host == null:
			continue
		var hollow_nodes := 0
		var colliders := 0
		for child in host.get_children():
			if child is MeshInstance3D and \
					str(child.get_meta("story_kit_kind", "")) in sizes and \
					_is_brass(region, str(child.get_meta("story_kit_kind"))):
				hollow_nodes += 1
				check(child.material_override != null,
					region + " " + str(child.get_meta("story_kit_kind")) +
					" shared material")
				check(child.cast_shadow ==
					GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
					region + " " + str(child.get_meta("story_kit_kind")) +
					" shadow off")
			if child is StaticBody3D:
				colliders += 1
		check(hollow_nodes == per_region[region],
			"%s hollow nodes dressed (%d)" % [region, hollow_nodes])
		var want := 0
		for row in Props.UNDERROOT_PLANS[region]:
			if row[6] < 0.0:
				want += 2
			elif row[6] > 0.0:
				want += 1
		check(colliders == want,
			"%s colliders match plan (%d/%d)" % [region, colliders, want])
		parent.queue_free()
	_finish()

func _is_brass(region: String, kind: String) -> bool:
	for row in Props.UNDERROOT_PLANS[region]:
		if row[0] == "hollow_hand" and row[1] == kind:
			return true
	return false

func _finish() -> void:
	print("hollow hand placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(region: String, row: Array, sizes: Dictionary,
		placed: Dictionary) -> void:
	var kind: String = row[1]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/hollow_hand/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[2], row[3])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[5] / 2.0
	var z_wall := 10.2 if region == "underroot_landing" else 12.2
	check(at.x - half.x >= -19.2 and at.x + half.x <= 19.2,
		kind + " inside x walls")
	check(at.y - half.y >= -z_wall and at.y + half.y <= z_wall,
		kind + " inside z walls")
	# Clear of both cross roads (footprint-aware).
	check(absf(at.y) - half.y >= float(ROAD_Z.get(region, 1.85)),
		kind + " clear of east-west road")
	check(absf(at.x) - half.x >= 1.9, kind + " clear of north-south road")
	# Refuge south prop stays off the glowcap row (z 8.7).
	if region == "underroot_refuge" and at.y > 0.0:
		check(at.y + half.y <= 8.4, kind + " clear of glowcap row")
	# Annex spool stays off the south shelf row (z 9.2).
	if region == "underroot_annex":
		check(at.y + half.y <= 8.8, kind + " clear of south shelf row")
	check(row[5] >= 1.1 and row[5] <= 1.3, kind + " scale 1.1-1.3")
	check(absf(row[4]) <= 0.2, kind + " yaw keeps front to camera")
	for keep in KEEP_CLEAR.get(region, []):
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s %s" % [kind, region, str(point)])
	if kind in LANDMARKS:
		check(row[6] != 0.0, kind + " landmark collider")
	else:
		check(row[6] == 0.0, kind + " no collider")
