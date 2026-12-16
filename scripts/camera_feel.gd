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
