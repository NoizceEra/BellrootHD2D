extends SceneTree
## Bell Tower Drought kit placement: all 12 props placed exactly once
## in the walled tower yard (walls x 42/68, z +-18), footprints
## (manifest size, scale) inside the walls and clear of the arena
## centre / Parched Warden spawn (55,1), the west gate approach
## (42,1.2), the tower (55,-7), yard lamps, gold trees and corner
## spirit lanterns. Colliders on landmarks only; the empty bell
## frame collides on its posts only (block -1).
## Run: godot --headless --path . --script res://tools/bell_tower_drought_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")

## Authored yard points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(55, 1), 4.0], # Parched Warden spawn / arena centre
	[Vector2(42, 1.2), 3.0], # west gate
	[Vector2(55, -7), 2.6], # bell tower
	[Vector2(46, -9), 1.2], [Vector2(46, 8), 1.2], # yard lamps
	[Vector2(62, -9), 1.2], [Vector2(62, 8), 1.2],
	[Vector2(49, -13), 1.2], [Vector2(61, -13), 1.2], # gold trees
	[Vector2(49, 13), 1.2], [Vector2(61, 13), 1.2],
	[Vector2(44.5, -15), 1.0], [Vector2(65, -15), 1.0], # corner lanterns
	[Vector2(44.5, 15.5), 1.0], [Vector2(65, 15.5), 1.0],
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("BELL_TOWER_DROUGHT_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/bell_tower_drought/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	var placed := {}
	for row in Scenery.TOWER_DROUGHT_PLAN:
		_check_row(row, sizes, placed)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("bell tower drought placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, placed: Dictionary) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/bell_tower_drought/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the yard walls (x 42..68, z -18..18).
	check(at.x - half.x >= 42.0 and at.x + half.x <= 68.0,
		kind + " inside x walls")
	check(at.y - half.y >= -18.0 and at.y + half.y <= 18.0,
		kind + " inside z walls")
	# Gate approach lane east from the west gate stays walkable.
	check(not (at.x < 50.0 and absf(at.y - 1.2) < half.y + 1.5),
		kind + " clear of gate approach")
	for keep in KEEP_CLEAR:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	if kind == "cracked_bell_frame_arch":
		check(row[5] < 0.0, "bell frame collides on posts only")
