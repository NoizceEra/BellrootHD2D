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
