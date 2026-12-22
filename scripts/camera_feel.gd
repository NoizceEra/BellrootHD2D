extends RefCounted
## Smooth screen shake: noise sampled over time, scaled by trauma squared.

const AMPLITUDE := 1.1
## Noise cells crossed per second: fast enough to read as impact, slow enough not to buzz.
const RATE := 6.0

static var _noise: FastNoiseLite

static func offset(time: float, trauma: float) -> Vector2:
	if trauma <= 0.0:
		return Vector2.ZERO
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		_noise.fractal_type = FastNoiseLite.FRACTAL_NONE
		_noise.frequency = 1.0
	var at := time * RATE
	return Vector2(_noise.get_noise_2d(at, 17.3), _noise.get_noise_2d(61.7, at)) * trauma * trauma * AMPLITUDE

## Camera zoom scale (Wave 61): wheel/pinch/+− did nothing — main.gd flew a
## fixed CAM_OFFSET at fov 30. Zoom-in biased on purpose: culling was tuned
## for the fixed frustum (ground rel z -21.8..+6.1, shadow-caster trapezoid
## z -26..+10, lamp gate -25). ZOOM_MAX 1.12 puts the north edge at ~-24.4,
## still inside both gates; 1.25 would poke past them. Zooming in only
## shows less, so ZOOM_MIN is a close-up that keeps the camera above the
## low south walls it must see over. Pure/static: game.gd feeds input,
## main.gd eases the live scale toward options.cam_zoom.
const ZOOM_MIN := 0.62
const ZOOM_MAX := 1.12
const ZOOM_DEFAULT := 1.0
## One wheel notch / +/- press. Multiplicative so steps feel even.
const ZOOM_STEP := 1.1

## Any stored/input value -> a usable scale. NaN/garbage reads as default
## (a corrupt save must never strand the camera inside the ground).
static func clamp_zoom(value: float) -> float:
	if is_nan(value) or is_inf(value):
		return ZOOM_DEFAULT
	return clampf(value, ZOOM_MIN, ZOOM_MAX)

## dir > 0 zooms in (scale shrinks toward the frog), dir < 0 zooms out.
static func step_zoom(current: float, dir: int) -> float:
	if dir == 0:
		return clamp_zoom(current)
	return clamp_zoom(clampf(current, ZOOM_MIN, ZOOM_MAX) / pow(ZOOM_STEP, float(dir)))

## Pinch/magnify factor (>1 fingers apart = zoom in) applied to current.
static func magnify_zoom(current: float, factor: float) -> float:
	if is_nan(factor) or is_inf(factor) or factor <= 0.0:
		return clamp_zoom(current)
	return clamp_zoom(clampf(current, ZOOM_MIN, ZOOM_MAX) / factor)
