extends SceneTree
## Verify that the hosted-world connection flags work with both Godot CLI
## argument routes. This test never opens a WebSocket or touches saves.
func _initialize() -> void:
	var presence = load("res://scripts/world_presence.gd").new()
	var found = presence._arg("world-url")
	presence.free()
	if found != "wss://example.invalid/world":
		printerr("WORLD_ARGS_FAIL: expected world URL, found '%s'" % found)
		quit(1)
	else:
		print("WORLD_ARGS_PASS: ", found)
		quit(0)
