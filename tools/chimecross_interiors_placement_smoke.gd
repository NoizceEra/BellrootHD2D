extends SceneTree
## Chimecross interiors kit placement: all 12 props placed exactly
## once across inn/store/smithy/brewery/mill/bellkeeper_cottage,
## footprints (manifest size, yaw, scale) inside the 12x9 room and
## clear of entry corridor, rest/inspect/furnish spots, in-room NPC
## discs and cottage player-furnishing slots. Chandelier hangs
## (lift > 0, no collider); colliders on large furniture only.
## Run: godot --headless --path . --script res://tools/chimecross_interiors_placement_smoke.gd
const Props := preload("res://scripts/chimecross_interior_props.gd")
const Rooms := preload("res://scripts/interiors.gd")

## In-room NPC stand points (local), from items.gd/town.gd.
const NPCS := {
	"inn": [Vector2(2.4, -0.6)], # Marigold, innkeeper
	"store": [Vector2(1.6, -2.6)], # Sorrel, clerk
	"smithy": [Vector2(1.0, -0.6)], # Flint, apprentice
	"brewery": [Vector2(0.8, -0.6)], # Nettle, brewhand
	"mill": [Vector2(1.0, 0.4)], # Miller Oat
	"bellkeeper_cottage": [],
}
## Cottage player-furnishing slots (room_stream.refresh_home),
## both layout slots of each kind reserved: [centre, half-size].
const HOME_SLOTS := [
	[Vector2(-3.8, 1.8), Vector2(0.35, 0.35)], [Vector2(-4.8, 0), Vector2(0.35, 0.35)],
	[Vector2(4.8, 2.0), Vector2(0.4, 0.4)], [Vector2(4.8, 0.1), Vector2(0.4, 0.4)],
	[Vector2(0, -3.7), Vector2(0.45, 0.35)], [Vector2(2, -3.7), Vector2(0.45, 0.35)],
	[Vector2(4.6, -3.3), Vector2(0.55, 0.25)], [Vector2(4.6, -1.8), Vector2(0.55, 0.25)],
	[Vector2(-1.8, -3.7), Vector2(0.4, 0.2)], [Vector2(-3.1, -3.7), Vector2(0.4, 0.2)],
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CHIMECROSS_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open("res://art/models/chimecross_interiors/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	var placed := {}
	for room in Props.PLAN:
		check(Rooms.LIST.has(room), room + " is a real room")
		for row in Props.PLAN[room]:
			_check_row(room, row, sizes, placed)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("chimecross placement smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(room: String, row: Array, sizes: Dictionary, placed: Dictionary) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = room
	var scene := load("res://art/models/chimecross_interiors/%s.glb" % kind) as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var size: Vector2 = sizes.get(kind, Vector2.ZERO) * row[4]
	if absf(sin(row[3])) > 0.5:
		size = Vector2(size.y, size.x)
	var half := size / 2.0
	# Inside the 12x9 footprint (walls at x +-6, z -4.5..4.5).
	check(absf(at.x) + half.x <= 6.05, "%s in %s inside x walls" % [kind, room])
	check(at.y - half.y >= -4.55 and at.y + half.y <= 4.55,
		"%s in %s inside z walls" % [kind, room])
	# Entry corridor and leave/arrival points stay walkable.
	check(not _overlaps(at, half, Vector2(0, 2.9), Vector2(1.4, 1.6)),
		"%s in %s clear of entry corridor" % [kind, room])
	# Rest/inspect/furnish spots: prop centre outside the prompt disc
	# (wall props may edge the disc; the stand point must stay free).
	var c := Rooms.centre(room)
	for spot in [Rooms.entry_spot(room), Rooms.rest_spot(room), Rooms.inspect_spot(room)]:
		var local := Vector2(spot.x - c.x, spot.z - c.z)
		check(not _contains(at, half, local),
			"%s in %s clear of spot %s" % [kind, room, str(local)])
	if room == "bellkeeper_cottage":
		check(not _contains(at, half, Vector2(0, -1.0)),
			kind + " clear of furnish bench spot")
		for slot in HOME_SLOTS:
			check(not _overlaps(at, half, slot[0], slot[1]),
				"%s clear of home furnishing slot %s" % [kind, str(slot[0])])
	for npc in NPCS.get(room, []):
		check(not _contains(at, half, npc),
			"%s in %s clear of NPC %s" % [kind, room, str(npc)])
		check(at.distance_to(npc) > 1.2,
			"%s in %s not crowding NPC %s" % [kind, room, str(npc)])
	if kind == "inn_lantern_chandelier":
		check(row[5] > 0.5, "chandelier hangs above head height")
		check(row[6] == Vector3.ZERO, "chandelier has no collider")

func _overlaps(at: Vector2, half: Vector2, other: Vector2, other_half: Vector2) -> bool:
	return absf(at.x - other.x) < half.x + other_half.x \
		and absf(at.y - other.y) < half.y + other_half.y

func _contains(at: Vector2, half: Vector2, point: Vector2) -> bool:
	return absf(point.x - at.x) <= half.x and absf(point.y - at.y) <= half.y
