extends RefCounted
## One locked ground footprint drives both the visible tell and damage.
const TELLS := {
	"spokes": ["FIND A GAP", Color("c0d8ff")],
	"wake": ["LEAVE THE WAKE", Color("93e7ca")],
	"jet": ["CROSS THE JET", Color("a5eeff")],
	"rake": ["CLEAR THE STRIP", Color("f6cd83")],
}

static func profiles() -> Dictionary:
	var merged: Dictionary = {}
	for path in ["res://scripts/region_exclusive_surface.gd", "res://scripts/region_exclusive_outer.gd"]:
		if ResourceLoader.exists(path, "GDScript"):
			var source: GDScript = load(path)
			merged.merge(source.get_script_constant_map().get("PROFILES", {}))
	return merged

static func polygons(pattern: String, reach: float, half_width: float) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	match pattern:
		"spokes":
			for i in 3:
				var points := PackedVector2Array([Vector2.ZERO])
				for j in 13:
					var angle := TAU * float(i) / 3.0 + lerpf(-half_width, half_width, float(j) / 12.0)
					points.append(Vector2(sin(angle), cos(angle)) * reach)
				result.append(points)
		"wake":
			result.append(PackedVector2Array([Vector2(-.31, .20), Vector2(.31, .20), Vector2(half_width, reach), Vector2(-half_width, reach)]))
		"jet":
			result.append(PackedVector2Array([Vector2(-half_width * .66, .20), Vector2(half_width * .66, .20), Vector2(half_width, reach), Vector2(-half_width, reach)]))
		"rake":
			result.append(PackedVector2Array([Vector2(-half_width, .18), Vector2(half_width, .18), Vector2(half_width, reach), Vector2(-half_width, reach)]))
	return result

static func hit(shapes: Array[PackedVector2Array], local: Vector2) -> bool:
	for area in shapes:
		if Geometry2D.is_point_in_polygon(local, area):
			return true
	return false
