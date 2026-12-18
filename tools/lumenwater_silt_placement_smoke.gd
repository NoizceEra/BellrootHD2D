extends SceneTree
## Lumenwater Silt kit placement: all 12 props placed exactly once
## in Underroot Lumenwater (local x +-20, z +-13) via story_kit_props
## UNDERROOT_PLANS["underroot_lumenwater"], footprints (manifest
## size, scale) inside the walls and clear of the cross roads
## (|x|<1.9, |z|<1.85), spring, field-note sites, enemy spots,
## ports, sealed exit and the existing basin. Colliders on
## landmarks only (board/shelves/pipe/pool/wheel).
## Run: godot --headless --path . --script res://tools/lumenwater_silt_placement_smoke.gd
const Props := preload("res://scripts/underroot/story_kit_props.gd")

## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(0, -4), 3.4], # Lumenwater Spring + gather site
	[Vector2(0, -10), 3.2], # north port to Refuge
	[Vector2(16, 0), 3.2], # east port to Archive
	[Vector2(-7, 10.7), 3.4], # sealed Willowmere waterway exit
	[Vector2(-8, -6), 3.4], # existing lumenwater basin
	[Vector2(-12, -5), 2.6], # survey post field note
	[Vector2(-5, -8), 2.4], # weathered mark (secret)
	[Vector2(6, -7), 2.4], # silt measure (secret)
	[Vector2(12, -2.5), 2.6], # root span field note
	[Vector2(-12, 5), 2.6], # glowcap bank field note
	[Vector2(-6, 4), 2.6], # waterline field note
	[Vector2(14, 7), 2.6], # stone vista field note
	[Vector2(-15, 9), 2.4], # reed notch (secret)
	[Vector2(5, 9), 2.4], # shell imprint (secret)
	[Vector2(-9, 4), 2.6], # enemy spots
	[Vector2(9, 4), 2.6],
	[Vector2(-14, -3), 2.6],
	[Vector2(14, -4), 2.6],
	[Vector2(2, 8), 2.6],
	[Vector2(-12, 0), 2.6], # root arches over the road
	[Vector2(12, 0), 2.6],
]
const LANDMARKS := ["blank_argument_board", "silt_sample_shelves",
	"root_pipe_valve", "lumen_pool_rim", "underroot_waterwheel_small"]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("LUMENWATER_SILT_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/lumenwater_silt/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	var placed := {}
	var spots := []
	for row in Props.UNDERROOT_PLANS["underroot_lumenwater"]:
		if row[0] != "lumenwater_silt":
			continue
		_check_row(row, sizes, placed)
		spots.append([row[1], Vector2(row[2], row[3])])
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			check(spots[i][1].distance_to(spots[j][1]) >= 3.4,
				"%s clear of %s" % [spots[i][0], spots[j][0]])
	# Dressing actually instantiates: 12 kit nodes under the host.
	var parent := Node3D.new()
	root.add_child(parent)
	Props.dress_underroot(parent, "underroot_lumenwater", false)
	var host := parent.get_node_or_null("UnderrootStoryProps")
	check(host != null, "dress_underroot host built")
	if host != null:
		var kit_nodes := 0
		var colliders := 0
		for child in host.get_children():
			if child is MeshInstance3D and \
					str(child.get_meta("story_kit_kind", "")) in sizes:
				kit_nodes += 1
				check(child.material_override != null,
					str(child.get_meta("story_kit_kind")) + " shared material")
				check(child.cast_shadow == \
					GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
					str(child.get_meta("story_kit_kind")) + " shadow off")
			if child is StaticBody3D:
				colliders += 1
		check(kit_nodes == 12, "12 kit nodes dressed (%d)" % kit_nodes)
		# 5 kit landmarks + existing basin collider.
		check(colliders == 6, "landmark colliders only (%d)" % colliders)
	_finish()

func _finish() -> void:
	print("lumenwater silt placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, placed: Dictionary) -> void:
	var kind: String = row[1]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/lumenwater_silt/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[2], row[3])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[5] / 2.0
	check(at.x - half.x >= -19.2 and at.x + half.x <= 19.2,
		kind + " inside x walls")
	check(at.y - half.y >= -12.2 and at.y + half.y <= 12.2,
		kind + " inside z walls")
	# Clear of both cross roads (footprint-aware).
	check(absf(at.y) - half.y >= 1.85, kind + " clear of east-west road")
	check(absf(at.x) - half.x >= 1.9, kind + " clear of north-south road")
	# South props sit on the dry strip behind the pools (z >= 8.4 edge).
	if at.y > 0.0:
		check(at.y - half.y >= 8.4, kind + " behind south pools")
	check(row[5] >= 1.1 and row[5] <= 1.3, kind + " scale 1.1-1.3")
	check(absf(row[4]) <= 0.2, kind + " yaw keeps front to camera")
	for keep in KEEP_CLEAR:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	if kind in LANDMARKS:
		check(row[6] > 0.0, kind + " landmark collider")
	else:
		check(row[6] == 0.0, kind + " no collider")
