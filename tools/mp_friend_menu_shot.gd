extends SceneTree
## One-off shot: player menu with Add Friend row (MP invite target_id).
const ChatUI = preload("res://scripts/world_chat_ui.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.13, 0.2, 0.16)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var label := Label.new()
	label.text = "Fern  (picked peer)"
	label.position = Vector2(430, 120)
	label.add_theme_font_size_override("font_size", 28)
	root.add_child(label)
	var ui: Variant = ChatUI.new()
	root.add_child(ui)
	await process_frame
	ui.show_player_menu("Fern", Vector2(430, 170), {"muted": false, "blocked": false, "social": true})
	await process_frame
	await process_frame
	var img := root.get_texture().get_image()
	img.save_png("/tmp/mp-friend-menu.png")
	print("MP_FRIEND_MENU_SHOT saved")
	quit(0)
