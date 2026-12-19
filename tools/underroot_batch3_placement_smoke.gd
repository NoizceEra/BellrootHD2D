extends SceneTree
## Underroot batch 3 kit placement: all 12 props placed exactly once
## across their Chapter IV authored regions (40x26 local, landing
## 40x22) via story_kit_props UNDERROOT_PLANS, footprints (manifest
## size, scale) inside the walls and clear of the cross roads,
## ports, authored sites/spawns and every prior-kit prop
## (>=3.2 m from each other placed row in-region). Colliders on
## landmarks only per docs/UNDERROOT_BATCH3_KIT.md (ear bench,
## chapter cairn; chalk gate + Chorling arch feet only,
## walk-through open, never caged). Shared vertex-colour material, shadow
## off, no lights; cost is draw calls only while a region streams
## (max 2 batch3 props in any one region, C04.7/C04.8).
## Run: godot --headless --path . --script res://tools/underroot_batch3_placement_smoke.gd
const Props := preload("res://scripts/underroot/story_kit_props.gd")

## East-west road half-width per region (vault/refuge/hushbell wider).
const ROAD_Z := {"underroot_vault": 2.75, "underroot_refuge": 2.1,
	"underroot_hushbell": 2.1}
const LANDMARKS := ["lumen_cellar_lantern_steps",
	"lumen_bottle_cellar_crates", "root_cellar_preserve_bins",
	"brass_lumen_cistern", "chapter_light_brass_lantern_stand",
	"root_cellar_tool_peg_rack", "ring_of_ears_cellar_arch",
	"chorling_cellar_swing_perch"]
const PERCH_KIND := "chorling_cellar_swing_perch"
## Authored points per region that must stay clear:
## [point, keep-out radius].
const KEEP_CLEAR := {
	"underroot_landing": [
		[Vector2(16, 0), 3.2], # east port
		[Vector2(-8, -7.8), 3.4], # story Chorling perch
		[Vector2(-8, 7.8), 3.4], # story planter
	],
	"underroot_hushbell": [
		[Vector2(9, -4.2), 3.4], # story hushbell post
		[Vector2(12, 6), 3.4], # story chalk switch
		[Vector2(-8, -8.5), 3.4], # batch2 moss bell chime
	],
	"underroot_refuge": [
		[Vector2(-10, -5), 3.0], # stonemender service
		[Vector2(0, -5), 3.0], # refuge service
		[Vector2(-12, 4.8), 3.0], # warden
		[Vector2(0, 10), 3.2], # south port
		[Vector2(16, 0), 3.2], # east port
		[Vector2(10, -5), 3.6], # archive service
		[Vector2(10, -7.1), 3.0], # archive service point
		[Vector2(7.5, 6.6), 3.4], # story warm lamp set
	],
	"underroot_accord": [
		[Vector2(-8, -3), 3.0], # Marl
		[Vector2(8, -3), 3.0], # Rook
		[Vector2(0, 5.8), 3.4], # authored accord table
		[Vector2(-6.5, 7.5), 3.6], # story silt table
		[Vector2(16, -4.5), 3.6], # story salamander workbench
		[Vector2(-7, 9), 3.2], # trade port
		[Vector2(16, 0), 3.2], # east port
	],
	"underroot_lumenwater": [
		[Vector2(0, -4), 3.4], # spring
		[Vector2(16, 0), 3.2], # east port
		[Vector2(15.5, -9.3), 2.8], # silt jar rack
		[Vector2(12, -2.5), 2.6], # root span field note
		[Vector2(14, -4), 2.6], # enemy spot
		[Vector2(-8, -6), 3.4], # story basin
	],
	"underroot_archive": [
		[Vector2(0, -4), 3.0], # machine site
		[Vector2(0, -6.5), 3.0], # gallery gear
		[Vector2(8, 5), 3.0], # salvage site
		[Vector2(16, 0), 3.2], # east port
		[Vector2(-16, -6), 3.4], # story batch3 shelf
		[Vector2(-12.5, 8.5), 3.4], # story root lift
		[Vector2(-7, 10.7), 3.2], # sealed root lift exit
	],
	"underroot_annex": [
		[Vector2(-16, 0), 3.2], # west port
		[Vector2(-16.5, -4.5), 3.6], # story batch3 shelf
	],
	"underroot_vault": [
		[Vector2(-10, -4), 3.0], # listen site
		[Vector2(0, -4), 3.0], # relay site
		[Vector2(12, 4), 3.0], # custodian site
		[Vector2(-15, -6), 3.2], # rest shelter
		[Vector2(-12, 5), 3.0], # listener spawn
		[Vector2(12, -4), 3.0], # custodian spawn
		[Vector2(0, -8.5), 3.6], # story lantern cluster
		[Vector2(3, 8.5), 3.6], # story warm lamp set
		[Vector2(16, 8), 3.4], # story Chorling perch
		[Vector2(0, 10), 3.2], # south port
	],
}

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("UNDERROOT_BATCH3_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/underroot_batch3/MANIFEST.json", FileAccess.READ)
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
			if row[0] != "underroot_batch3":
				continue
			_check_row(region, row, sizes, placed)
			per_region[region] = int(per_region.get(region, 0)) + 1
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	for region in per_region:
		check(per_region[region] <= 2,
			"%s streams <=2 batch3 props (%d)" % [region, per_region[region]])
	# Dressing actually instantiates per region: batch3 nodes with the
	# shared material + shadow off, colliders matching the plan rows.
	for region in per_region:
		var parent := Node3D.new()
		root.add_child(parent)
		Props.dress_underroot(parent, region, false)
		var host := parent.get_node_or_null("UnderrootStoryProps")
		check(host != null, region + " dress host built")
		if host == null:
			continue
		var batch3_nodes := 0
		var colliders := 0
		for child in host.get_children():
			if child is MeshInstance3D and \
					str(child.get_meta("story_kit_kind", "")) in sizes and \
					_is_batch3(region, str(child.get_meta("story_kit_kind"))):
				batch3_nodes += 1
				check(child.material_override != null,
					region + " " + str(child.get_meta("story_kit_kind")) +
					" shared material")
				check(child.cast_shadow ==
					GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
					region + " " + str(child.get_meta("story_kit_kind")) +
					" shadow off")
			if child is StaticBody3D:
				colliders += 1
		check(batch3_nodes == per_region[region],
			"%s batch3 nodes dressed (%d)" % [region, batch3_nodes])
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

func _is_batch3(region: String, kind: String) -> bool:
	for row in Props.UNDERROOT_PLANS[region]:
		if row[0] == "underroot_batch3" and row[1] == kind:
			return true
	return false

func _finish() -> void:
	print("underroot batch3 placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(region: String, row: Array, sizes: Dictionary,
		placed: Dictionary) -> void:
	var kind: String = row[1]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/underroot_batch3/%s.glb" % kind) \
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
	# Refuge south table stays off the glowcap row (z 8.7).
	if region == "underroot_refuge" and at.y > 0.0:
		check(at.y + half.y <= 8.4, kind + " clear of glowcap row")
	# Annex shelf arch stays off the south shelf row (z 9.2).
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
	if kind == PERCH_KIND:
		# Open and uncaged: arch feet only, open ground around it.
		check(row[6] < 0.0, kind + " open arch, feet colliders only")
	# Spaced from every other placed prop in the region.
	for other in Props.UNDERROOT_PLANS[region]:
		if other[0] == "underroot_batch3" and other[1] == kind:
			continue
		check(at.distance_to(Vector2(other[2], other[3])) >= 3.2,
			"%s spaced from %s/%s" % [kind, other[0], other[1]])
