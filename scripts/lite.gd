extends RefCounted
## Light graphics for phones, whose browsers drop the WebGL context when asked for too much.
## Try it on a desktop with  -- --lite

static func on() -> bool:
	var args := OS.get_cmdline_user_args()
	if "--lite" in args or "--low-spec" in args:
		return true
	if OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile"):
		return true
	# A desktop touchscreen is not a phone: never downgrade desktop WebGL
	# solely for having touch hardware. Mobile export tags/--lite opt in.
	return false

## Every global weather particle system uses the same bounded lite profile.
static func particles(full: int, lite_count: int) -> int:
	return lite_count if on() else full
