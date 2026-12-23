extends SceneTree
## Wave 41: nearby party members show as minimap dots (leader ringed),
## and fresh solo log lines (quest/loot/rewards) are visible on the
## default adaptive HUD instead of only full/combat/wide/non-touch.
const Minimap = preload("res://scripts/minimap.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PARTY_MINIMAP_FAIL: " + message)
class Presence:
	extends Node
	var peers := {}
	var party_members: Array = []
	var peer_id := "me"
	var party_leader_id := ""
class GameStub:
	extends Node
	var shared_presence: Node
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var map: Variant = Minimap.new()
	map.visible = false # party_dots only; no player stub for _draw
	root.add_child(map)
	var game := GameStub.new()
	root.add_child(game)
	map.game = game
	_check(map.party_dots().is_empty(), "solo/no presence: no dots")
	var presence := Presence.new()
	root.add_child(presence)
	game.shared_presence = presence
	_check(map.party_dots().is_empty(), "empty roster: no dots")
	var alice := Node3D.new()
	alice.position = Vector3(5, 0, -3)
	root.add_child(alice)
	var stranger := Node3D.new()
	root.add_child(stranger)
	presence.peers = {"a": alice, "x": stranger, "me": stranger}
	presence.party_members = [
		{"id": "me", "name": "Me", "online": true},
		{"id": "a", "name": "Alice", "online": true},
		{"id": "b", "name": "Far", "online": true},
		{"id": "c", "name": "Off", "online": false},
	]
	presence.party_leader_id = "a"
	var dots: Array = map.party_dots()
	_check(dots.size() == 1, "only nearby online party member dotted (self/far/offline/stranger excluded)")
	_check(dots.size() == 1 and dots[0].at == Vector3(5, 0, -3), "dot at peer actor position")
	_check(dots.size() == 1 and bool(dots[0].leader), "leader flagged for gold ring")
	presence.party_leader_id = "me"
	_check(not bool(map.party_dots()[0].leader), "non-leader not ringed")
	# Wave 81: minimap zoom steps 18/36/72 (smaller span = zoomed in),
	# persisted as options.minimap_span like the Wave 61 camera zoom.
	_check(Minimap.step_span(36.0, 1) == 18.0, "zoom in: 36 -> 18")
	_check(Minimap.step_span(18.0, 1) == 18.0, "zoom in clamps at 18")
	_check(Minimap.step_span(36.0, -1) == 72.0, "zoom out: 36 -> 72")
	_check(Minimap.step_span(72.0, -1) == 72.0, "zoom out clamps at 72")
	_check(Minimap.step_span(72.0, 1) == 36.0 and Minimap.step_span(18.0, -1) == 36.0, "steps pass through classic 36")
	_check(Minimap.clamp_span(NAN) == 36.0, "NaN span reads as classic 36")
	_check(Minimap.clamp_span(1000.0) == 72.0 and Minimap.clamp_span(1.0) == 18.0, "stored span snaps to nearest step")
	_check(Minimap.clamp_span(36.0) == 36.0, "classic span unchanged")
	var src := FileAccess.get_file_as_string("res://scripts/minimap.gd")
	_check(src.contains("MOUSE_BUTTON_WHEEL_UP") and src.contains("zoom_minimap"), "wheel over minimap zooms it")
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	_check(game_src.contains("\"minimap_span\": 36.0"), "minimap span defaults to classic 36 in options")
	_check(game_src.contains("KEY_BRACKETRIGHT") and game_src.contains("KEY_BRACKETLEFT"), "[ ] keys zoom the minimap")
	_check(game_src.contains("func zoom_minimap"), "zoom_minimap persists + applies the step")
	var save_src := FileAccess.get_file_as_string("res://scripts/save_store.gd")
	_check(save_src.contains("\"minimap_span\""), "save store validates minimap_span as a number")
	_check(src.count("_draw_party_dots()") >= 7, "party dots drawn on all chart branches + default")
	_check(src.contains("limit_length(size.x * 0.40)"), "off-chart member edge-clamped, still points the way")
	_check(src.contains("func _draw_north_marker()"), "north marker helper exists")
	_check(src.count("_draw_north_marker()") >= 7, "north marker drawn on all chart branches + default")
	_check(src.contains("North is always up"), "north-up convention stated where the marker is drawn")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud.contains("fresh_log"), "fresh log lines show on adaptive HUD")
	_check(hud.contains("gold ring: quest"), "map legend explains the quest ring")
	_check(hud.contains("north is up (N)"), "help states north is up")
	_check(hud.contains("[ ] keys, wheel over it"), "help teaches minimap zoom")
	_check(hud.contains("Zoom minimap in") and hud.contains("Zoom minimap out"), "touch +/− minimap zoom buttons exist")
	_check(hud.contains("not immersive and not system_sink.is_valid() and (fresh_log"), "immersive/chat-dock still own their surfaces")
	_check(not FileAccess.file_exists("res://tools/schedule_bellroot_wave1.js"), "spent Buffer scheduler deleted")
	_check(not FileAccess.file_exists("res://tools/schedule_tiktok_teaser.js"), "spent TikTok scheduler deleted")
	# Wave 94: quest tracker bearing (north = -Z, east = +X).
	_check(Minimap.compass(Vector3.ZERO, Vector3(0, 0, -120)) == "120 paces N", "compass north is -Z")
	_check(Minimap.compass(Vector3.ZERO, Vector3(85, 0, -85)) == "120 paces NE", "compass north-east")
	_check(Minimap.compass(Vector3.ZERO, Vector3(120, 0, 0)) == "120 paces E", "compass east is +X")
	_check(Minimap.compass(Vector3.ZERO, Vector3(85, 0, 85)) == "120 paces SE", "compass south-east")
	_check(Minimap.compass(Vector3.ZERO, Vector3(0, 0, 120)) == "120 paces S", "compass south is +Z")
	_check(Minimap.compass(Vector3.ZERO, Vector3(-85, 0, 85)) == "120 paces SW", "compass south-west")
	_check(Minimap.compass(Vector3.ZERO, Vector3(-120, 0, 0)) == "120 paces W", "compass west is -X")
	_check(Minimap.compass(Vector3.ZERO, Vector3(-85, 0, -85)) == "120 paces NW", "compass north-west wraps sector")
	_check(Minimap.compass(Vector3(5, 0, 5), Vector3(5, 0, 5)) == "right here", "objective at feet reads right here, not 0 paces")
	_check(Minimap.compass(Vector3.ZERO, Vector3(1, 0, 0)) == "right here", "under 2 paces reads right here")
	_check(hud.contains("Minimap.compass(p.global_position, q[2])"), "tracker shows paces + bearing")
	_check(hud.contains("paces + compass direction"), "help teaches tracker bearing")
	print("PARTY_MINIMAP_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
