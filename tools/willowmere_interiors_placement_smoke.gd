extends SceneTree
## Willowmere interiors kit placement: all 12 props placed exactly
## once, 2 each across the six Willowmere rooms, footprints
## (manifest size, yaw, scale) inside the 12x9 room and clear of
## entry corridor, rest/inspect/chest spots, reedmarket/sedge
## counter spots and the existing north-band furnishings.
## Rug set and chime curtain carry no collider.
## Run: godot --headless --path . --script res://tools/willowmere_interiors_placement_smoke.gd
const Props := preload("res://scripts/willowmere_interior_props.gd")
const Rooms := preload("res://scripts/interiors.gd")

## Extra stand points (local) that must stay free per room:
## willow_counter() trade spots from interiors.gd.
const SPOTS := {
	"willow_reedmarket": [Vector2(2.8, -1.2)],
	"willow_sedge_kiosk": [Vector2(-3.4, -1.7)],
}
## Existing north-band furnishings [centre, half-size] from
## willowmere_row/quay/sedge_art KIT rows.
const EXISTING := {
	"willow_row_reed": [[Vector2(-4, -2.6), Vector2(0.8, 1.1)], [Vector2(4, -2.8), Vector2(0.74, 0.4)], [Vector2(0, -2.9), Vector2(0.88, 0.51)]],
	"willow_row_heron": [[Vector2(-4, -2.6), Vector2(0.8, 1.1)], [Vector2(4, -2.8), Vector2(0.68, 0.55)], [Vector2(0, -2.9), Vector2(0.88, 0.51)]],
	"willow_quay_hut": [[Vector2(-4, -2.6), Vector2(0.8, 1.1)], [Vector2(4, -2.85), Vector2(0.85, 0.28)], [Vector2(0, -2.9), Vector2(0.88, 0.51)]],
	"willow_sedge_kiosk": [[Vector2(-3.4, -2.6), Vector2(1.28, 0.5)], [Vector2(3.4, -3.2), Vector2(1.07, 0.31)], [Vector2(-3.6, -0.7), Vector2(0.4, 0.4)]],
}

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WILLOWMERE_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open("res://art/models/willowmere_interiors/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	check(Props.PLAN.size() == 6, "plan covers 6 rooms")
	var placed := {}
	for room in Props.PLAN:
		check(Rooms.LIST.has(room), room + " is a real room")
		check(Props.PLAN[room].size() == 2, room + " gets 2 props")
		for row in Props.PLAN[room]:
			_check_row(room, row, sizes, placed)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("willowmere placement smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(room: String, row: Array, sizes: Dictionary, placed: Dictionary) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = room
	var scene := load("res://art/models/willowmere_interiors/%s.glb" % kind) as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var size: Vector2 = sizes.get(kind, Vector2.ZERO) * row[4]
	if absf(sin(row[3])) > 0.5:
		size = Vector2(size.y, size.x)
	var half := size / 2.0
	check(absf(at.x) + half.x <= 6.05, "%s in %s inside x walls" % [kind, room])
	check(at.y - half.y >= -4.55 and at.y + half.y <= 4.55,
		"%s in %s inside z walls" % [kind, room])
	check(not _overlaps(at, half, Vector2(0, 2.9), Vector2(1.4, 1.6)),
		"%s in %s clear of entry corridor" % [kind, room])
	var c := Rooms.centre(room)
	for spot in [Rooms.entry_spot(room), Rooms.rest_spot(room),
			Rooms.inspect_spot(room), Rooms.chest_spot(room)]:
		var local := Vector2(spot.x - c.x, spot.z - c.z)
		check(not _contains(at, half, local),
			"%s in %s clear of spot %s" % [kind, room, str(local)])
	for spot in SPOTS.get(room, []):
		check(not _contains(at, half, spot),
			"%s in %s clear of counter spot %s" % [kind, room, str(spot)])
		check(at.distance_to(spot) > 1.2,
			"%s in %s not crowding counter %s" % [kind, room, str(spot)])
	for item in EXISTING.get(room, []):
		check(not _overlaps(at, half, item[0], item[1]),
			"%s in %s clear of existing furnishing %s" % [kind, room, str(item[0])])
	if kind in ["woven_reed_rug_set", "shell_chime_curtain"]:
		check(row[6] == Vector3.ZERO, kind + " has no collider")

func _overlaps(at: Vector2, half: Vector2, other: Vector2, other_half: Vector2) -> bool:
	return absf(at.x - other.x) < half.x + other_half.x \
		and absf(at.y - other.y) < half.y + other_half.y

func _contains(at: Vector2, half: Vector2, point: Vector2) -> bool:
	return absf(point.x - at.x) <= half.x and absf(point.y - at.y) <= half.y
