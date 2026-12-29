extends SceneTree
## Actual Controls and world presence process lifecycle, no transport.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DUEL_EXPIRY_FAIL: " + label)
func _offer(world: Node, key: String, deadline: float) -> void:
	world._receive({"type":"duel_challenge","challenge_id":key,"name":"Fixture Peer","expires_at":deadline,"target_taps":3})
func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(640,360)
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	world.duel_enabled = true
	await process_frame
	var now := Time.get_unix_time_from_system()*1000.0
	_offer(world,"live",now+30000.0)
	_check(world.chat_ui.duel_bar.visible,"live offer rendered")
	_check(not world._expire_duel_challenge(),"future deadline does not clear")
	_check(world.pending_duel_challenge == "live","pending identity remains")
	var ui = world.chat_ui
	ui.set_duel_visible(true,"LongFixtureAdventurerHandle")
	for i in range(5): await process_frame
	var bar_rect: Rect2 = ui.duel_bar.get_global_rect()
	_check(root.get_visible_rect().encloses(bar_rect) and bar_rect.size.x<=370,"640x360 long label bounded")
	_check(bar_rect.encloses(ui.duel_buttons[0].get_global_rect()) and bar_rect.encloses(ui.duel_buttons[1].get_global_rect()),"640x360 Accept and Decline reachable")
	_check(ui.quick_control_at(ui.duel_buttons[0].get_global_rect().get_center()),"foreground duel button reserves touch")
	root.size = Vector2i(1113,626)
	for i in range(5): await process_frame
	bar_rect = ui.duel_bar.get_global_rect()
	_check(bar_rect.position.y>=132 and root.get_visible_rect().encloses(bar_rect),"touch scale reflow leaves vitals clear")
	ui.set_ready_visible(true,"Fixture Peer")
	for i in range(5): await process_frame
	_check(not ui.duel_bar.get_global_rect().intersects(ui.ready_bar.get_global_rect()),"scaled ready and duel cards do not overlap")
	ui.set_ready_visible(false)
	root.size = Vector2i(320,240)
	for i in range(5): await process_frame
	bar_rect = ui.duel_bar.get_global_rect()
	_check(root.get_visible_rect().encloses(bar_rect),"320x240 long label remains bounded")
	_check(bar_rect.encloses(ui.duel_buttons[0].get_global_rect()) and bar_rect.encloses(ui.duel_buttons[1].get_global_rect()),"320x240 responses reachable")

	_offer(world,"old",now-100.0)
	await process_frame
	await process_frame
	_check(world.pending_duel_challenge.is_empty() and world.pending_duel_expires_at == 0.0,"expired identity and deadline cleared by process")
	_check(not world.chat_ui.duel_bar.visible,"challenge bar hidden without click")
	_check(world.chat_ui.lines.any(func(line): return line.contains("That duel challenge has expired")),"cozy expiry notice")
	var notices: int = world.chat_ui.lines.size()
	for i in range(3): await process_frame
	_check(world.chat_ui.lines.size() == notices,"one notice only")
	_check(not world._expire_duel_challenge(),"empty id idempotent")
	_offer(world,"fresh",Time.get_unix_time_from_system()*1000.0+30000.0)
	_check(world.pending_duel_challenge=="fresh" and world.chat_ui.duel_bar.visible,"fresh invitation rendered")
	world.chat_ui.duel_buttons[0].pressed.emit()
	_check(world.pending_duel_challenge.is_empty() and not world.chat_ui.duel_bar.visible,"actual button consumes valid offer")
	world._receive({"type":"duel_started","opponent":"Fixture Peer","target_taps":3})
	_check(world.chat_ui.duel_bar.visible and world.chat_ui.duel_buttons[0].text=="Tap!","active duel visible")
	_check(not world._expire_duel_challenge() and world.duel_opponent_name=="Fixture Peer","no expiry of active duel")
	world._receive({"type":"duel_ended","reason":"left","opponent":"Fixture Peer","winner":null,"your_taps":0,"opponent_taps":0})
	_check(not world.chat_ui.duel_bar.visible and world.duel_opponent_name.is_empty(),"active leave clears state")
	_offer(world,"legacy",0.0)
	await process_frame
	_check(world.chat_ui.duel_bar.visible and world.pending_duel_challenge=="legacy","old unknown deadline remains valid")
	world._receive({"type":"duel_left"})
	_check(not world.chat_ui.duel_bar.visible and world.pending_duel_challenge.is_empty(),"withdrawal clears offer")
	world.queue_free()
	await process_frame
	await process_frame
	print("DUEL_EXPIRY_SMOKE: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
