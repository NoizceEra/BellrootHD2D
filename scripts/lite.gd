extends RefCounted
## Light graphics for phones, whose browsers drop the WebGL context when asked for too much.
## Try it on a desktop with  -- --lite

static var cached: int = -1

static func on() -> bool:
	if cached>=0:
		return cached==1
	var args := OS.get_cmdline_user_args()
	if "--lite" in args or "--low-spec" in args:
		cached=1
		return true
	if OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile"):
		cached=1
		return true
	if OS.has_feature("web"):
		var constrained: Variant=JavaScriptBridge.eval("(matchMedia('(pointer: coarse)').matches && navigator.maxTouchPoints > 0) || (typeof navigator.deviceMemory === 'number' && navigator.deviceMemory <= 4) || (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1) ? 1 : 0")
		# The bridge hands numbers back as int or float; comparing those to a bool is a runtime error.
		if constrained!=null and int(constrained)==1:
			cached=1
			return true
	# A desktop touchscreen is not a phone: never downgrade desktop WebGL
	# solely for having touch hardware. Mobile export tags/--lite opt in.
	cached=0
	return false

## Every global weather particle system uses the same bounded lite profile.
static func particles(full: int, lite_count: int) -> int:
	return lite_count if on() else full


## More conservative capital rendering on browser Performance profile.
## Native QA can exercise the same path without pretending it is a phone.
static func capital_compact()->bool:
	return on() and (OS.has_feature("web") or "--qa-mobile-capital" in OS.get_cmdline_user_args())

## Draw range for one built piece, after the authored ranges. It is one distance with no
## hysteresis margin: Godot shows a hidden piece only inside end - margin but keeps a shown one
## to end + margin, so what stood on screen depended on where the camera had been before. After
## Continue on a phone that left out house walls, the plaza paving and the bell.
static func clamp_range(g: GeometryInstance3D) -> void:
	var lite := on()
	var box := g.global_transform * g.get_aabb()
	var unjoined_cap := 46.0 if lite else 54.0
	var low_cap := 32.0 if lite else 36.0
	var cap := unjoined_cap
	if g.has_meta("join_spread"):
		# Joined cells range-test near their centroid; take off up to 12 m of member spread.
		cap = minf((46.0 if lite else 58.0) - minf(float(g.get_meta("join_spread")), 12.0), unjoined_cap)
	elif box.end.y <= 3.0 and (box.end.y <= 1.5 or Vector2(box.size.x, box.size.z).length() < 24.0):
		# Low dressing. A village-wide batch of house walls is as low but is not dressing:
		# its middle can be far off while its near end stands beside the player.
		cap = low_cap
	if g.visibility_range_end > 0.0:
		cap = minf(cap, g.visibility_range_end + g.visibility_range_end_margin)
	g.visibility_range_end = cap
	g.visibility_range_end_margin = 0.0
