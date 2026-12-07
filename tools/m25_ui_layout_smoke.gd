extends SceneTree
## M25 portable title/menu layout diagnostic at desktop and compact sizes.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var hud: Node = main.game.hud
	var center: CenterContainer
	for child in hud.title_screen.get_children():
		if child is CenterContainer:
			center = child
			break
	if center == null:
		push_error("M25_LAYOUT: title center missing")
		quit(1)
		return
	var v: VBoxContainer = center.get_child(0)
	var card: Control = v.get_child(0)
	for width in [1280, 640, 390]:
		DisplayServer.window_set_size(Vector2i(width, 844 if width == 390 else 720))
		await process_frame
		await process_frame
		var card_px: float = card.size.x * float(width) / float(root.size.x)
		if width == 390 and card_px < 245.0:
			push_error("M25_LAYOUT_FAIL: narrow-screen title too small: " + str(card_px))
			quit(1)
			return
		if width == 390:
			hud.show_select()
			await process_frame
			await process_frame
			var cards_scroll: ScrollContainer = hud.calling_scroll
			print("M25_CALLINGS_DEBUG root=", root.size, " scroll=", cards_scroll.size, " min=", cards_scroll.custom_minimum_size, " max=", cards_scroll.get_h_scroll_bar().max_value, " page=", cards_scroll.get_h_scroll_bar().page)
			if cards_scroll.size.x > root.size.x or cards_scroll.get_h_scroll_bar().max_value <= cards_scroll.size.x:
				push_error("M25_LAYOUT_FAIL: calling cards cannot scroll in portrait")
				quit(1)
				return
			print("M25_MOBILE_CALLINGS_PASS: view ", cards_scroll.size, " content ", cards_scroll.get_h_scroll_bar().max_value)
		print("M25_LAYOUT width=", width, " window=", DisplayServer.window_get_size(),
			" viewport=", root.size, " root=", hud.root.size,
			" scale=", get_root().content_scale_factor,
			" center_size=", center.size, " center_anchors=", [center.anchor_left,center.anchor_right],
			" card_size=", card.size, " card_position=", card.global_position,
			" card_scale=", card.scale)
	quit(0)
