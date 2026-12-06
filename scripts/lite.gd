extends RefCounted
## Light graphics for phones, whose browsers drop the WebGL context when asked for too much.
## Try it on a desktop with  -- --lite

static func on() -> bool:
	return OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile") or "--lite" in OS.get_cmdline_user_args()
