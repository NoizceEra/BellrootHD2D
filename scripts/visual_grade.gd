extends RefCounted
## Cosmetic regional grade layered onto existing fixed weather.
## Deliberately omits fog and sun controls so storm/rain identity stays intact.
const GRADES := {
    "Reedmarsh": Vector2(1.08, 1.04),
    "Amber Fields": Vector2(1.13, 1.06),
    "Glasswater Shore": Vector2(0.99, 1.04),
    "Emberdeep": Vector2(1.12, 1.08),
    "Starfall Heights": Vector2(1.09, 1.06),
    "The Silent Root": Vector2(0.90, 1.07),
    "Willowmere": Vector2(1.06, 1.09),
}
const NEUTRAL := Vector2(1.10, 1.06)

static func target(zone: String, lite: bool) -> Vector2:
    if lite:
        return Vector2.ONE
    return GRADES.get(zone, NEUTRAL)

static func apply(env: Environment, zone: String, lite: bool, delta: float) -> void:
    if env == null:
        return
    var grade := target(zone, lite)
    var smoothing := 1.0 - exp(-maxf(delta, 0.0) * 2.0)
    env.adjustment_saturation = lerpf(env.adjustment_saturation, grade.x, smoothing)
    env.adjustment_contrast = lerpf(env.adjustment_contrast, grade.y, smoothing)
