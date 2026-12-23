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
## inside the trapezoid and switches it off beyond. Live global_position is
## read each sweep, so a piece that moves is judged where it stands.
## Scripted nodes/ancestors (actors, rigs, movers with behaviour),
## sprites/labels (their own profiles), shadow-off pieces and
## keep_shadow meta are never registered. Freed stream groups are
## pruned on sweep. Lite has no sun shadow, so update is a no-op.
##
## Lamp shadows (opt wave 46, near-caster surfaces): the six village
## lamps are the only shadow-casting omnis (native-only; web/Lite
## already off), and each redraws every caster surface near it into
## both paraboloid halves whether or not its 6 m lit disc is on
## screen. Frozen-frame A/B at orchard (lamps 14-31 m west, disc
## edges at screen x<=19/640): all six off = draws 500 -> 357,
## prims 412942 -> 401524, screenshot diff inside animation noise
## (mean abs 0.84 vs base-vs-base 1.88); at roots (lamps 34-44 m
## away, discs off-screen) 398 -> 300, prims identical; at village
## all six are near and must stay. A radial gate cannot separate
## these (the two nearest orchard lamps alone cost the full ~143),
## so lamps gate on the fixed camera's ground trapezoid instead:
## view ground spans rel z -21.8 (north) to +6.1 (south) and
## half-width 18.2 m north tapering to 6.7 m south (fov 30,
## CAM_OFFSET). A lamp keeps its shadow while its centre is inside
## that trapezoid grown by ~4 m — its disc is then materially on
## screen — and loses it outside, where at most a disc sliver at
## the screen edge loses lamp shading. The light itself is
## untouched (42-58 m distance fade as before).
##
## Near-lamp casters (opt wave 47, village long pole): at the
## village spot the six lamps are all near, so the trapezoid keeps
## every shadow — and each lamp redraws every caster surface near
## it into both paraboloid halves whenever a caster in range moves
## (NPCs wander the green constantly). Frozen-frame series at
## village (1280x720, streaming snapped, paused): steady 473 draws,
## lamps-off 254, and a full lamp-shadow invalidation spikes two
## frames to 896/967 before the cache settles. Census: 118 visible
## casters, of which MultiMesh patches (tufts/flora/wall joins
## whose AABBs span the whole village, so all six lamps redraw
## them), flat ground/roof slabs, sub-1.2 m props (incl. the lamp
## heads themselves) and billboard sprites contribute almost no
## readable lamp shadow — the sun shadow is the grounding cue and
## stays. Moving those classes to render layer 2 and excluding
## layer 2 from the lamps' shadow_caster_mask cut the invalidation
## spike to 602/639 (MultiMesh/flat/small alone 671/728) with the
## steady frame unchanged at 473 and prims identical; the shipped
## exemption re-measured in a second streaming state spiked
## 465/523 against 653/769 with the mask opened back up, steady
## 323 both ways, prims identical 441314. Houses,
## trees and other large MeshInstance occluders still cast lamp
## shadows. Camera cull mask, every light's cull mask and the
## sun's caster mask are all-layers by default and untouched, so
## exempt casters still draw, light and sun-shadow exactly as
## before; web/Lite lamp shadows are authored off and never
## registered, so the layer move is inert there. Registration
## runs after StaticBatch merges, so no join sweep sees layer 2.
##
## Lamp budget + low occluders (opt wave 48): re-measured frozen at
## village (640x360, same aspect; draw counts are resolution-
## independent), the spike was still 738/767 over a 471 steady
## frame. Two costs remained: every shadow lamp redraws its lit
## receivers each frame in the Compatibility renderer (lamps-off
## steady 213, so ~43 draws per shadow lamp), and the invalidation
## frames redraw the remaining layer-1 casters into both halves.
## Census: 43 layer-1 casters / 48 surfaces within a lamp range,
## dominated by sub-3 m pieces (fences, stalls, joined house-wall
## cells 2.8 m tall) plus ecosystem/actor sprites that were cast-
## OFF at registration and switched on later by the 24 m profile,
## bypassing the wave-47 sprite exemption. Same-run A/B: sprite
## hole alone spike 767 -> 732; exempting every sub-3 m caster
## (only trees/tower-height occluders keep lamp shadows; sun
## shadow and lamp light untouched) + keeping shadows only on
## the three nearest trapezoid-wanted lamps cut the spike to
## 372/374 and steady to 353 as shipped (A/B probe 364/366,
## 349), prims identical, screenshot saturation 54.42 -> 54.27
## (mean +0.74, lamp discs brighten where occlusion is gone).
## Nearest-4 measured 399/401 — no
## margin under the 400 budget — so three it is; the set is
## re-picked on the 1 m move gate as the player walks the green.

## QA 2026-12-21 draw ceilings (orchard/roots/fogwood desktop
## ceilings breached, never raise): static casters move from the
## radial 24 m profile to the camera-trapezoid gate below, and
## actor sprites 24 -> 20 m (unit.gd). Paired --shot at 93ad76d8:
## orchard 367 -> 352 draws / 228245 -> 225751 prims, roots
## 317 -> 311 / 244735 -> 236737, fogwood 293 -> 284 /
## 106032 -> 99600, village 288 -> 287; screenshot mean-abs
## diffs 0.88-2.09, inside animation noise. Lite inert.

const Lite := preload("res://scripts/lite.gd")

# Caster trapezoid, rel player (QA 2026-12-21 draw ceilings):
# radial RANGE kept east/west/south casters whose shadows fall
# off-screen while the visible ground runs ~21 m north. Keep
# casters whose origin sits in the camera ground trapezoid
# grown by shadow reach (sun pitch 34 deg: shadow ~1.5x height
# toward the north-east), cull the rest.
const CASTER_Z_NORTH := -26.0
const CASTER_Z_SOUTH := 10.0
const CASTER_HALF_WIDTH := 16.0
const CASTER_TAPER := 0.41
const MOVE_GATE := 1.0
# Lamp-shadow trapezoid, rel player: z north/south bounds and
# half-width = LAMP_HALF_WIDTH - LAMP_TAPER * rel_z.
const LAMP_Z_NORTH := -25.0
const LAMP_Z_SOUTH := 10.0
const LAMP_HALF_WIDTH := 13.5
const LAMP_TAPER := 0.41
# Near-lamp caster exemption (wave 47, see header): exempt casters
# live on render layer 2 alone; lamp shadow_caster_mask excludes
# it. Layer 2 is otherwise unused (labels use layer 20).
const LAMP_EXEMPT_LAYER := 2
const LAMP_CASTER_MASK := 0xFFFFF ^ LAMP_EXEMPT_LAYER
const LAMP_EXEMPT_HEIGHT := 3.0
# At most this many trapezoid-wanted lamps cast shadows at once
# (nearest to the player; wave 48 header).
const MAX_SHADOW_LAMPS := 3

var _entries: Dictionary = {}  # instance_id -> [node, authored cast_shadow]
var _lamps: Dictionary = {}  # instance_id -> OmniLight3D (authored shadow on)
var _last_pos := Vector3.INF
var registered_total := 0
var exempt_total := 0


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
		# Billboard sprites exempt from lamp shadows whoever owns
		# them (actors keep their cast mode/range profile and sun
		# shadow; only the layer moves). Not registry entries.
		if node is Sprite3D:
			_exempt(node as GeometryInstance3D)
			continue
		if scripted or not (node is MeshInstance3D or node is MultiMeshInstance3D):
			continue
		if register_node(node as GeometryInstance3D):
			added += 1
	return added


## True for caster classes whose lamp shadow is unreadable but
## whose redraw into six omnis is not (wave 47 header). Pure
## apart from reading the node's AABB/scale, for smokes.
static func lamp_exempt(gi: GeometryInstance3D) -> bool:
	if gi is Sprite3D or gi is MultiMeshInstance3D:
		return true
	var size := gi.get_aabb().size
	if gi.is_inside_tree():
		size *= gi.global_transform.basis.get_scale().abs()
	return size.y < LAMP_EXEMPT_HEIGHT


## Move an exempt caster to the lamp-exempt layer. Authored
## shadow-off pieces and pieces already on a non-default layer
## (labels, markers) are never touched — except sprites, whose
## cast mode flips on later under the 24 m actor profile, so
## they must move layers while still cast-off (wave 48 header).
func _exempt(gi: GeometryInstance3D) -> bool:
	if gi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
			and not (gi is Sprite3D):
		return false
	if gi.layers != 1 or gi.has_meta("keep_shadow"):
		return false
	if not lamp_exempt(gi):
		return false
	gi.layers = LAMP_EXEMPT_LAYER
	exempt_total += 1
	return true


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
	_exempt(gi)
	return true


func size() -> int:
	return _entries.size()


## Register a shadow-casting lamp for the trapezoid gate above.
## Lamps authored shadow-off (web/Lite, every non-village light)
## are never registered, so their state is never written.
func register_lamp(light: OmniLight3D) -> bool:
	if not light.shadow_enabled:
		return false
	var id := light.get_instance_id()
	if _lamps.has(id):
		return false
	_lamps[id] = light
	light.shadow_caster_mask = LAMP_CASTER_MASK
	return true


func lamp_count() -> int:
	return _lamps.size()


## True while the lamp's lit disc is materially inside the fixed
## camera's ground trapezoid (see header). Pure, for smokes.
static func lamp_shadow_wanted(rel: Vector3) -> bool:
	if rel.z < LAMP_Z_NORTH or rel.z > LAMP_Z_SOUTH:
		return false
	return absf(rel.x) <= LAMP_HALF_WIDTH - LAMP_TAPER * rel.z


## True while a static caster's shadow can land on visible
## ground (trapezoid above). Pure, for smokes.
static func caster_shadow_wanted(rel: Vector3) -> bool:
	if rel.z < CASTER_Z_NORTH or rel.z > CASTER_Z_SOUTH:
		return false
	return absf(rel.x) <= CASTER_HALF_WIDTH - CASTER_TAPER * rel.z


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
		if not gi.is_inside_tree():
			continue  # streamed out: no global transform to read
		var want: GeometryInstance3D.ShadowCastingSetting = _entries[id][1] \
				if caster_shadow_wanted(gi.global_position - player_pos) \
				else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if gi.cast_shadow != want:
			gi.cast_shadow = want
			changed += 1
	for id in dead:
		_entries.erase(id)
	dead.clear()
	# Trapezoid gate + nearest-lamp budget (waves 46/48): of the
	# lamps whose disc is on screen, only the nearest few cast.
	var wanted: Array = []  # [dist_sq, instance_id, OmniLight3D]
	for id in _lamps:
		var light: Variant = _lamps[id]
		if not is_instance_valid(light):
			dead.append(id)
			continue
		var omni := light as OmniLight3D
		if not omni.is_inside_tree():
			continue
		var rel := omni.global_position - player_pos
		if lamp_shadow_wanted(rel):
			wanted.append([Vector2(rel.x, rel.z).length_squared(), id, omni])
	wanted.sort_custom(func(a: Array, b: Array) -> bool:
		return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	var casting := {}
	for i in mini(MAX_SHADOW_LAMPS, wanted.size()):
		casting[wanted[i][1]] = true
	for id in _lamps:
		if id in dead:
			continue
		var omni := _lamps[id] as OmniLight3D
		var want: bool = casting.has(id)
		if omni.shadow_enabled != want:
			omni.shadow_enabled = want
			changed += 1
	for id in dead:
		_lamps.erase(id)
	return changed
