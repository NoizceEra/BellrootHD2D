extends SceneTree
## Wave 71: the big chart could be looked at but not marked — closing
## it lost the spot you meant to walk to. Click/tap the chart to drop
## a pink pin (click it again or right-click to clear); it shows on
## the chart with distance and edge-clamped on the minimap so it
## always points the way. Session-only, no save-schema change; the
## schematic Underroot chart refuses pins.
const Minimap = preload("res://scripts/minimap.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("MAP_PIN_FAIL: " + message)
class GameStub:
	extends Node
	var player: Node3D
	var map_pin := Vector3.INF
	var said: Array = []
	func say(text: String) -> void:
		said.append(text)
func _click(button: MouseButton, at: Vector2) -> InputEventMouseButton:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = true
	ev.position = at
	return ev
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var map: Variant = Minimap.new()
	map.visible = false # mapping + input only; no _draw in the stub
	map.whole = true
	map.size = Vector2(900, 320)
	root.add_child(map)
	var game := GameStub.new()
	root.add_child(game)
	game.player = Node3D.new()
	game.player.position = Vector3(150, 0, 0)
	root.add_child(game.player)
	map.game = game
	# Chart round-trip: world -> chart -> world lands back on the spot.
	var spot := Vector3(60, 0, -20)
	var back: Vector3 = map._from_map(map._to_map(spot))
	_check(back.distance_to(spot) < 0.5, "whole-chart pin round-trips to the clicked spot")
	# Minimap (player-centred span) round-trip too.
	map.whole = false
	map.size = Vector2(174, 174)
	var near := Vector3(158, 0, -6)
	_check(map._from_map(map._to_map(near)).distance_to(near) < 0.5, "minimap span mapping round-trips")
	# Clicks only set pins on the big chart, never the minimap.
	map._gui_input(_click(MOUSE_BUTTON_LEFT, Vector2(87, 87)))
	_check(game.map_pin.x == INF, "minimap click never drops a pin")
	map.whole = true
	map.size = Vector2(900, 320)
	map._gui_input(_click(MOUSE_BUTTON_LEFT, map._to_map(spot)))
	_check(game.map_pin.distance_to(spot) < 0.5, "chart click drops the pin where clicked")
	_check(game.said.size() == 1 and str(game.said[0]).contains("Pin dropped"), "dropping a pin tells the player how to follow/clear it")
	map._gui_input(_click(MOUSE_BUTTON_LEFT, map._to_map(spot)))
	_check(game.map_pin.x == INF, "clicking the pin again clears it")
	map._gui_input(_click(MOUSE_BUTTON_LEFT, map._to_map(spot)))
	map._gui_input(_click(MOUSE_BUTTON_RIGHT, Vector2(10, 10)))
	_check(game.map_pin.x == INF, "right-click anywhere on the chart clears the pin")
	var src := FileAccess.get_file_as_string("res://scripts/minimap.gd")
	_check(src.count("_draw_map_pin()") >= 7, "pin drawn on all chart branches + default")
	_check(src.contains("survey chart is schematic"), "Underroot schematic chart refuses pins plainly")
	_check(src.contains("Your pin · %dm"), "big chart labels the pin with distance")
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	_check(game_src.contains("var map_pin := Vector3.INF"), "session-only pin, INF means none")
	_check(not game_src.contains("flags.map_pin") and not game_src.contains("\"map_pin\""), "pin never enters the save payload")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud.contains("pink pin: yours (click chart to set, right-click to clear)"), "map legend teaches the pin")
	_check(hud.contains("click the chart to drop a pink pin"), "help teaches the pin")
	_check(hud.contains("bigmap.mouse_default_cursor_shape = Control.CURSOR_CROSS"), "chart shows a crosshair so it reads as clickable")
	print("MAP_PIN_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
