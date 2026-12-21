extends RefCounted
## Static-caster shadow range (opt wave 45, orchard long pole ~626
## runtime draws vs 400 budget). Census at the orchard spot: 253
## shadow-caster surfaces with AABB near-edge <= 50 m (31 <12 m,
## 67 at 12-24 m, 79 at 24-36 m, 76 at 36-50 m), dominated by
## joined ArrayMesh cells/props (122 surfaces) and MultiMesh patches
## (28); no custom_aabb anywhere. The sun redraws casters into both
## PSSM splits (36 m max, scripts/main.gd), and a caster whose AABB
## intersects a split inflates that split's bounds, pulling background
## geometry into the shadow pass — the wave-44 sprite mechanism, but
## for statics: toggling only the 15 casters whose origin sits >24 m
## away while their AABB near-edge reaches <=24 m (joined cells,
## tall trees, long walls) cut frozen-frame orchard draws 597 -> 525.
## Origin-distance profile for every static Mesh/MultiMesh caster
## (the actor-sprite 24 m profile, Unit.apply_shadow_profile):
## 597 -> 504 draws, prims 472786 -> 413564, frozen screenshot mean
## abs diff 0.024 (saturation flat) — shadows that far out fall
## off-screen (fixed camera shows ground ~20 m north / ~6.5 m south
## of the player; a 6 m caster's shadow reaches ~9 m). Near-edge
## culling only reached 576, ground-slab and MultiMesh-only toggles
## were ~0-3 draws, and shrinking the sun to 28 m visibly changed
## the frame, so origin distance it is.
##
## Registry model: register(root) after a build step (main after game
## setup, region/room stream after their merge + cull sweeps) records
## each static caster's authored cast mode; update(player_pos),
## throttled to 1 m of player movement, restores the authored mode
## inside RANGE and switches it off beyond. Live global_position is
## read each sweep, so a piece that moves is judged where it stands.
## Scripted nodes/ancestors (actors, rigs, movers with behaviour),
## sprites/labels (their own profiles), shadow-off pieces and
## keep_shadow meta are never registered. Freed stream groups are
## pruned on sweep. Lite has no sun shadow, so update is a no-op.

const Lite := preload("res://scripts/lite.gd")

const RANGE := 24.0
const MOVE_GATE := 1.0

var _entries: Dictionary = {}  # instance_id -> [node, authored cast_shadow]
var _last_pos := Vector3.INF
var registered_total := 0


func register(root: Node) -> int:
	var added := 0
	var stack: Array = []
	for child in root.get_children():
		stack.append([child, false])
	while not stack.is_empty():
		var entry: Array = stack.pop_back()
		var node: Node = entry[0]
		var scripted: bool = entry[1] or node.get_script() != null
		for child in node.get_children():
			stack.append([child, scripted])
		if scripted or not (node is MeshInstance3D or node is MultiMeshInstance3D):
			continue
		if register_node(node as GeometryInstance3D):
			added += 1
	return added


## Register one caster built after the bulk sweep (world_stream
## MultiMesh patches stream in as the player moves; their centre
## origin is the profile distance, as in the wave-45 experiment).
func register_node(gi: GeometryInstance3D) -> bool:
	if gi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		return false
	if gi.has_meta("keep_shadow"):
		return false
	var id := gi.get_instance_id()
	if _entries.has(id):
		return false
	_entries[id] = [gi, gi.cast_shadow]
	registered_total += 1
	return true


func size() -> int:
	return _entries.size()


## Force the next update() to sweep regardless of the move gate
## (teleports, stream builds, smokes).
func invalidate() -> void:
	_last_pos = Vector3.INF


func update(player_pos: Vector3) -> int:
	if Lite.on():
		return 0
	if _last_pos.is_finite() \
			and Vector2(player_pos.x - _last_pos.x, player_pos.z - _last_pos.z).length() < MOVE_GATE:
		return 0
	_last_pos = player_pos
	var changed := 0
	var dead: Array = []
	for id in _entries:
		var node: Variant = _entries[id][0]
		if not is_instance_valid(node):
			dead.append(id)
			continue
		var gi := node as GeometryInstance3D
		var dist := Vector2(gi.global_position.x - player_pos.x,
				gi.global_position.z - player_pos.z).length()
		var want: GeometryInstance3D.ShadowCastingSetting = _entries[id][1] \
				if dist <= RANGE else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if gi.cast_shadow != want:
			gi.cast_shadow = want
			changed += 1
	for id in dead:
		_entries.erase(id)
	return changed
