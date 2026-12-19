extends SceneTree
## Rootside Refuge kit placement: all 12 props placed exactly once
## in the Rootside Refuge region (underroot_refuge, 40x26 local)
## via story_kit_props UNDERROOT_PLANS, footprints (manifest size,
## scale, yaw-swapped on the side walls) inside the walls and
## clear of the east-west road, ports, service blocks/points, NPC
## spots and the story/brass/hollow props already there. Colliders
## on the south landmark pieces only. Shared vertex-colour
## material, shadow off, no lights; cost is 12 draw calls only
## while the Refuge streams (C04.7/C04.8). Inside audit stays
## 83/83: the Refuge is a streamed region, not an interiors room.
## Run: godot --headless --path . --script res://tools/rootside_refuge_placement_smoke.gd
const Props := preload("res://scripts/underroot/story_kit_props.gd")

const LANDMARKS := ["refuge_long_table", "refuge_soup_hearth",
	"preserve_share_choice_table", "refuge_notice_pegboard_blank"]
## Authored points that must stay outside every footprint (+0.3 m):
## ports, services + service points, NPC day/night spots, return
## point, and the story/brass/hollow props already placed.
const KEEP_CLEAR := [
	Vector2(-16, 0), Vector2(16, 0), Vector2(0, -10), Vector2(0, 10),
	Vector2(-10, -5), Vector2(0, -5), Vector2(10, -5),
	Vector2(-10, -7.1), Vector2(10, -7.1),
	Vector2(-10, -3.3), Vector2(-8, -3.3), Vector2(0, -3.3),
	Vector2(2, -3.3), Vector2(10, -3.3), Vector2(8, -3.3),
	Vector2(-12, 4.8), Vector2(9, 4.8), Vector2(-5, 5.5),
	Vector2(3, 5.5), Vector2(-16, -5), Vector2(3, 8.5),
	Vector2(7.5, 6.6), Vector2(-8.2, 6.8), Vector2(15, -6.5),
	Vector2(-15.5, -9.3), Vector2(-5, -7.5), Vector2(15.8, 7.0),
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ROOTSIDE_REFUGE_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/rootside_refuge/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	var placed := {}
	var rects := {}
	var kinds := {}
	for row in Props.UNDERROOT_PLANS["underroot_refuge"]:
		check(not kinds.has(row[1]),
			"refuge kind %s unique in region" % row[1])
		kinds[row[1]] = true
		if row[0] != "rootside_refuge":
			continue
		_check_row(row, sizes, placed, rects)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	# No two footprints overlap.
	var names := rects.keys()
	for i in names.size():
		for j in range(i + 1, names.size()):
			check(not rects[names[i]].intersects(rects[names[j]]),
				"%s clear of %s" % [names[i], names[j]])
	# Dressing actually instantiates: rootside nodes with the
	# shared material + shadow off, colliders matching the plan.
	var parent := Node3D.new()
	root.add_child(parent)
	Props.dress_underroot(parent, "underroot_refuge", false)
	var host := parent.get_node_or_null("UnderrootStoryProps")
	check(host != null, "refuge dress host built")
	if host != null:
		var nodes := 0
		var colliders := 0
		for child in host.get_children():
			if child is MeshInstance3D and \
					str(child.get_meta("story_kit_kind", "")) in sizes:
				nodes += 1
				check(child.material_override != null,
					str(child.get_meta("story_kit_kind")) +
					" shared material")
				check(child.cast_shadow ==
					GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
					str(child.get_meta("story_kit_kind")) +
					" shadow off")
				check(child.visibility_range_end == 58.0,
					str(child.get_meta("story_kit_kind")) +
					" 58m cull")
			if child is StaticBody3D:
				colliders += 1
		check(nodes == 12, "refuge rootside nodes dressed (%d)" % nodes)
		var want := 0
		for row in Props.UNDERROOT_PLANS["underroot_refuge"]:
			if row[6] < 0.0:
				want += 2
			elif row[6] > 0.0:
				want += 1
		check(colliders == want,
			"refuge colliders match plan (%d/%d)" % [colliders, want])
		parent.queue_free()
	_finish()

func _finish() -> void:
	print("rootside refuge placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary,
		placed: Dictionary, rects: Dictionary) -> void:
	var kind: String = row[1]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/rootside_refuge/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[2], row[3])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[5] / 2.0
	if absf(sin(row[4])) > 0.5:
		half = Vector2(half.y, half.x)
	rects[kind] = Rect2(at - half, half * 2.0)
	check(at.x - half.x >= -19.2 and at.x + half.x <= 19.2,
		kind + " inside x walls")
	check(at.y - half.y >= -12.6 and at.y + half.y <= 12.6,
		kind + " inside z walls")
	# Clear of the east-west road (z +-2.1, footprint-aware).
	check(absf(at.y) - half.y >= 2.1,
		kind + " clear of east-west road")
	check(row[5] >= 1.1 and row[5] <= 1.3, kind + " scale 1.1-1.3")
	# Yaw 0 on north/south rows, +-pi/2 on the side walls.
	check(absf(row[4]) <= 0.2 or absf(absf(row[4]) - PI / 2.0) <= 0.2,
		kind + " yaw front to camera or side wall")
	for point in KEEP_CLEAR:
		check(not rects[kind].grow(0.3).has_point(point),
			"%s clear of %s" % [kind, str(point)])
	if kind in LANDMARKS:
		check(row[6] > 0.0, kind + " landmark collider")
	else:
		check(row[6] == 0.0, kind + " no collider")
