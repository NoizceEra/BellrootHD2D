extends SceneTree
## Actual Control geometry; no gameplay, server or progression grants.
const ChatUI = preload("res://scripts/world_chat_ui.gd")
var n := 0
var bad := 0
func _initialize() -> void: call_deferred("_run")
func ck(ok: bool, label: String) -> void:
	n += 1
	if not ok: bad += 1
	print("PASS " if ok else "FAIL ", label)
func settle() -> void:
	for i in range(6): await process_frame
func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(640,360)
	var ui := ChatUI.new()
	root.add_child(ui)
	ui.set_ping_visible(true)
	ui.set_phrases({"hello":"Hello!","bye":"Goodbye!","thanks":"Thank you!","sorry":"Sorry!","yes":"Yes","no":"No","help":"Can you help me?","follow":"Follow me!","wait":"Wait for me, please","here":"Over here!","ready":"I'm ready","great":"Great job!","party":"Want to join my party?","fun":"That was fun!"})
	await settle()
	ck(ui.quick_control_at(ui.emote_button.get_global_rect().get_center()),"visible Emote control reserves its own touch")
	ck(ui.quick_control_at(ui.phrase_button.get_global_rect().get_center()),"visible Say control reserves its own touch")
	ck(not ui.quick_control_at(Vector2(100,350)),"ordinary stick position outside row remains available")
	var emitted: Array = []
	ui.emote_chosen.connect(func(word: String): emitted.append(["emote",word]))
	ui.ping_chosen.connect(func(word: String): emitted.append(["ping",word]))
	ui.phrase_chosen.connect(func(word: String): emitted.append(["phrase",word]))
	ui.emote_button.pressed.emit()
	await settle()
	ck(ui.quick_actions_open() and ui.emote_bar.visible and ui.quick_backdrop.visible,"Emote opens exclusive palette")
	ck(not ui.panel.visible,"underlying dock put away")
	var bounds := root.get_visible_rect()
	var frame := ui.emote_bar.get_global_rect()
	ck(bounds.encloses(frame),"640x360 Emote fits")
	ck(frame.encloses(ui.quick_sections[ui.emote_bar].close.get_global_rect()),"Emote fixed Close reachable")
	ui.emote_buttons[0].pressed.emit()
	ck(emitted == [["emote","wave"]] and not ui.quick_actions_open(),"exact selected emote and closes")
	ck(ui.panel.visible and not ui.entry.has_focus(),"dock restored without stealing focus")
	ui.ping_button.pressed.emit()
	await settle()
	ck(ui.quick_actions_open() and ui.ping_bar.visible and not ui.emote_bar.visible,"Ping shares exclusive palette")
	ui.ping_buttons[1].pressed.emit()
	ck(emitted[-1] == ["ping","help"] and not ui.quick_actions_open(),"exact selected party signal")
	ui.phrase_button.pressed.emit()
	await settle()
	var section: Dictionary = ui.quick_sections[ui.phrase_bar]
	ck(ui.phrase_grid.get_child_count() == 14 and ui.quick_actions_open(),"all server-authored safe phrases retained")
	frame = ui.phrase_bar.get_global_rect()
	ck(bounds.encloses(frame) and frame.encloses(section.close.get_global_rect()),"640x360 Say fit and Close reachable")
	ck(section.footer.visible and frame.encloses(section.more.get_global_rect()),"fixed More accessible for long list")
	section.more.pressed.emit()
	await settle()
	ck(section.scroll.scroll_vertical > 0,"touch page advances real scroll container")
	section.previous.pressed.emit()
	await settle()
	ck(section.scroll.scroll_vertical == 0,"Previous returns to first phrase")
	root.size = Vector2i(320,240)
	await settle()
	frame = ui.phrase_bar.get_global_rect()
	ck(root.get_visible_rect().encloses(frame) and frame.encloses(section.close.get_global_rect()),"320x240 Say palette bounded")
	ck(section.grid.columns == 1 and frame.encloses(section.more.get_global_rect()),"narrow single column and paging remain reachable")
	ui.phrase_grid.get_child(0).pressed.emit()
	ck(emitted[-1] == ["phrase","hello"] and not ui.quick_actions_open(),"safe phrase emits exact id only")
	ui.ping_button.pressed.emit()
	ui.set_ping_visible(false)
	ck(not ui.quick_actions_open() and not ui.ping_bar.visible and not ui.quick_backdrop.visible,"losing party capability dismisses stale palette")
	ui.phrase_button.pressed.emit()
	ui.set_phrases({})
	ck(not ui.quick_actions_open() and not ui.phrase_button.visible,"losing phrase capability dismisses stale palette")
	ui.emote_button.pressed.emit()
	var event := InputEventKey.new()
	event.pressed = true
	event.physical_keycode = KEY_ESCAPE
	ui._input(event)
	ck(not ui.quick_actions_open() and ui.panel.visible,"one Escape restores dock")
	ui.free()
	await process_frame
	print("QUICK_ACTION_GEOMETRY: %d checks, %d failures" % [n,bad])
	quit(1 if bad else 0)
