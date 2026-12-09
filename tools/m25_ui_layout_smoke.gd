extends SceneTree
## M25 portable title/menu layout diagnostic at desktop and compact sizes.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_warning("M25_LAYOUT requires a graphical window; headless reports a synthetic 64x64 viewport")
		quit(2)
		return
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
		# The window is physical pixels; HUD controls use the logical design canvas.
		var logical:Vector2=hud.root.get_viewport_rect().size
		if logical.x<=0 or DisplayServer.window_get_size().x!=width:
			push_error("M25_LAYOUT: requested window size not applied")
			quit(1)
			return
		var card_px: float = card.size.x * float(width) / logical.x
		if width == 390 and card_px < 245.0:
			push_error("M25_LAYOUT_FAIL: narrow-screen title too small: " + str(card_px))
			quit(1)
			return
		if width == 390:
			hud.show_select()
			await process_frame
			await process_frame
			var cards_scroll: ScrollContainer = hud.calling_scroll
			var rect:Rect2=cards_scroll.get_global_rect()
			var bar:=cards_scroll.get_h_scroll_bar()
			print("M25_CALLINGS_DEBUG physical=",root.size," logical=",logical," scroll=",rect," max=",bar.max_value," page=",bar.page)
			if rect.position.x<-.5 or rect.end.x>logical.x+.5 or bar.max_value<=bar.page:
				push_error("M25_LAYOUT_FAIL: calling scroller exceeds logical canvas or lacks scrollable content")
				quit(1)
				return
			cards_scroll.scroll_horizontal=roundi(bar.max_value-bar.page)
			await process_frame
			if cards_scroll.scroll_horizontal<=0 or absf(cards_scroll.scroll_horizontal-(bar.max_value-bar.page))>2.0:
				push_error("M25_LAYOUT_FAIL: final calling cannot be reached")
				quit(1)
				return
			print("M25_MOBILE_CALLINGS_PASS: view ",cards_scroll.size," content ",bar.max_value," scroll=",cards_scroll.scroll_horizontal)
		print("M25_LAYOUT width=", width, " window=", DisplayServer.window_get_size(),
			" viewport=", root.size, " root=", hud.root.size,
			" scale=", get_root().content_scale_factor,
			" center_size=", center.size, " center_anchors=", [center.anchor_left,center.anchor_right],
			" card_size=", card.size, " card_position=", card.global_position,
			" card_scale=", card.scale)
	quit(0)
