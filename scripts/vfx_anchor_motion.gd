extends Node
## Ambient motion for the placed VFX kit anchors (art/models/vfx,
## docs/VFX_KIT.md): the 12 effect proxies were placed static (#243);
## this driver gives each its authored beat — slow Y spin for the
## spirals/rings/bursts and a gentle base-anchored scale pulse for
## all (pivot is base centre, so the ground ring breathes in place
## and never lifts or slides). The lantern post itself does not spin;
## only its halo would, and the mesh is one piece, so it pulses only.
## Perf (C04.8): no new meshes, materials or lights — transform-only,
## throttled updates, frozen beyond the 58 m landmark visibility cull
## (+6 m margin), slower tick in Lite. Reduced motion resets the
## anchor to its placed pose and stays quiet. Weakly linked to the
## world like cloudfall_flow / cloudgrove_ship_motion.

## Per-kind spin rate (rad/s, sign = direction). 0 = pulse only.
const SPIN := {
	"bell_chime_rings": 0.22,
	"rain_bell_splash": 0.18,
	"frost_peal_burst": 0.15,
	"thunder_toll_arc": -0.20,
	"moss_spore_puff": 0.12,
	"ember_spark_swirl": 0.35,
	"dew_mist_curl": 0.16,
	"leaf_gust_spiral": -0.30,
	"starfall_glimmer": 0.14,
	"root_growth_burst": 0.10,
	"tide_foam_ring": -0.18,
	"lantern_glow_halo": 0.0,
}
const PULSE := 0.035  # +-3.5% scale breathing
const PULSE_RATE := 0.9  # rad/s of pulse phase
const ANIMATE_RANGE := 64.0  # landmark cull 58 m + 6 m margin

var model: Node3D
var source: WeakRef
var kind := ""
var lite_mode := false
var base_yaw := 0.0
var base_scale := 1.0
var phase := 0.0  # deterministic per-anchor offset, set at attach
var clock := 0.0
var elapsed := 0.0
var quiet := false

static func attach(anchor: Node3D, world: Node3D, anchor_kind: String,
		index: int, lite: bool) -> Node:
	var driver := new()
	driver.name = "VfxAnchorMotion"
	driver.model = anchor
	driver.source = weakref(world)
	driver.kind = anchor_kind
	driver.lite_mode = lite
	driver.base_yaw = anchor.rotation.y
	driver.base_scale = anchor.scale.x
	driver.phase = float(index) * 1.7
	anchor.add_child(driver)
	return driver

## Pure pose for tests: [yaw offset, scale factor] at a clock time.
## The lantern post sways instead of spinning (a rotating post reads
## wrong from the authored camera); everything else spins.
static func pose_at(anchor_kind: String, seconds: float,
		phase_offset: float) -> Vector2:
	var spin: float = SPIN.get(anchor_kind, 0.0)
	var yaw := spin * seconds
	if anchor_kind == "lantern_glow_halo":
		yaw = 0.06 * sin(phase_offset + seconds * 0.8)
	return Vector2(yaw,
		1.0 + PULSE * sin(phase_offset + seconds * PULSE_RATE))

func reduced() -> bool:
	var w: Variant = source.get_ref() if source != null else null
	if not is_instance_valid(w):
		return true
	var g: Variant = w.get("game")
	return not is_instance_valid(g) \
		or bool(g.options.get("reduced_motion", false))

func _viewer_far() -> bool:
	var w: Variant = source.get_ref() if source != null else null
	if not is_instance_valid(w):
		return true
	var viewer: Variant = w.get("player")
	if not is_instance_valid(viewer):
		return true
	return model.global_position.distance_squared_to(
		viewer.global_position) > ANIMATE_RANGE * ANIMATE_RANGE

func sync_motion(delta: float, reduced_motion: bool, far: bool) -> void:
	# A duplicated anchor (warm-up) carries this node without its bound model.
	if not is_instance_valid(model):
		return
	if reduced_motion:
		if not quiet:
			model.rotation.y = base_yaw
			model.scale = Vector3.ONE * base_scale
			quiet = true
		elapsed = 0.0
		return
	quiet = false
	if far:
		# Culled anyway; freeze the clock so the anchor resumes
		# mid-beat instead of jumping when the player returns.
		elapsed = 0.0
		return
	clock += delta
	elapsed += delta
	if elapsed < (0.125 if lite_mode else 0.05):
		return
	elapsed = 0.0
	var pose := pose_at(kind, clock, phase)
	model.rotation.y = base_yaw + pose.x
	model.scale = Vector3.ONE * base_scale * pose.y

func _process(delta: float) -> void:
	sync_motion(delta, reduced(), _viewer_far())
