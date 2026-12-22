extends SceneTree
## Wave 61: camera zoom (wheel/pinch/+−) — pure range math in
## scripts/camera_feel.gd; game/main/hud wiring checked by source.
const Feel = preload("res://scripts/camera_feel.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CAMERA_ZOOM_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	_check(Feel.ZOOM_DEFAULT == 1.0, "default is the tuned fixed camera")
	_check(Feel.ZOOM_MAX <= 1.12, "zoom-out cap keeps north edge inside shadow/lamp gates")
	_check(Feel.clamp_zoom(1.0) == 1.0, "in-range scale passes through")
	_check(Feel.clamp_zoom(0.01) == Feel.ZOOM_MIN, "too close clamps to min")
	_check(Feel.clamp_zoom(99.0) == Feel.ZOOM_MAX, "too far clamps to max")
	_check(Feel.clamp_zoom(NAN) == Feel.ZOOM_DEFAULT, "NaN save value falls back to default")
	_check(Feel.clamp_zoom(INF) == Feel.ZOOM_DEFAULT, "inf save value falls back to default")
	_check(Feel.step_zoom(1.0, 1) < 1.0, "wheel up zooms in")
	_check(Feel.step_zoom(1.0, -1) > 1.0, "wheel down zooms out")
	_check(Feel.step_zoom(1.0, 0) == 1.0, "no direction, no change")
	_check(Feel.step_zoom(Feel.ZOOM_MIN, 1) == Feel.ZOOM_MIN, "zoom-in stops at min")
	_check(Feel.step_zoom(Feel.ZOOM_MAX, -1) == Feel.ZOOM_MAX, "zoom-out stops at max")
	var s := 1.0
	for i in 40:
		s = Feel.step_zoom(s, 1)
	_check(s == Feel.ZOOM_MIN, "repeated zoom-in lands exactly on min, never past")
	s = 1.0
	for i in 40:
		s = Feel.step_zoom(s, -1)
	_check(s == Feel.ZOOM_MAX, "repeated zoom-out lands exactly on max, never past")
	_check(Feel.magnify_zoom(1.0, 2.0) == Feel.ZOOM_MIN, "pinch apart zooms in, clamped")
	_check(Feel.magnify_zoom(1.0, 0.5) == Feel.ZOOM_MAX, "pinch together zooms out, clamped")
	_check(Feel.magnify_zoom(1.0, 0.0) == 1.0, "zero pinch factor is ignored")
	_check(Feel.magnify_zoom(0.8, NAN) == 0.8, "NaN pinch factor is ignored")
	var game := FileAccess.get_file_as_string("res://scripts/game.gd")
	_check(game.contains("MOUSE_BUTTON_WHEEL_UP"), "wheel up wired in game input")
	_check(game.contains("MOUSE_BUTTON_WHEEL_DOWN"), "wheel down wired in game input")
	_check(game.contains("InputEventMagnifyGesture"), "pinch/magnify wired in game input")
	_check(game.contains("options.cam_zoom = CameraFeel.magnify_zoom"), "zoom persists in options/save")
	_check(game.contains("clamp_zoom(float(options.get(\"cam_zoom\""), "saved zoom clamped on load")
	_check(game.contains("if input_locked():"), "zoom blocked behind menus/dialog")
	var store := FileAccess.get_file_as_string("res://scripts/save_store.gd")
	_check(store.contains("\"cam_zoom\""), "save store validates cam_zoom as numeric")
	var main := FileAccess.get_file_as_string("res://scripts/main.gd")
	_check(main.contains("CAM_OFFSET * cam_zoom"), "follow camera flies the zoomed offset")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud.contains("Mouse wheel / pinch"), "help controls teach zoom")
	print("CAMERA_ZOOM_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
