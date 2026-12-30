extends SceneTree
## Nonmodal ready prompt owns only its displayed touch rectangle.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("READY_GEOMETRY_FAIL: " + label)
func _frames() -> void:
	for i in range(5): await process_frame
func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(640,360)
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	world.ready_check_enabled = true
	var ui = world.chat_ui
	await _frames()
	ui.set_ready_visible(true,"LongFixtureAdventurerHandle")
	await _frames()
	var bar: Rect2 = ui.ready_bar.get_global_rect()
	_check(root.get_visible_rect().encloses(bar) and bar.size.x<=370,"640x360 bounded long label")
	_check(bar.position.y>=132,"640x360 vitals band clear")
	_check(bar.encloses(ui.ready_buttons[0].get_global_rect()) and bar.encloses(ui.ready_buttons[1].get_global_rect()),"both answer controls reachable")
	_check(ui.quick_control_at(ui.ready_buttons[0].get_global_rect().get_center()) and ui.quick_control_at(ui.ready_buttons[1].get_global_rect().get_center()),"both answer targets reserve touch")
	_check(not ui.quick_control_at(Vector2(630,130)),"world outside the prompt still interactive")
	root.size = Vector2i(1113,626)
	await _frames()
	bar = ui.ready_bar.get_global_rect()
	_check(root.get_visible_rect().encloses(bar) and bar.position.y>=132,"touch scale reflow leaves vitals clear")
	ui.set_duel_visible(true,"Other long friendly adventurer")
	await _frames()
	_check(not ui.duel_bar.get_global_rect().intersects(ui.ready_bar.get_global_rect()),"reflowed ready and duel do not intersect")
	root.size = Vector2i(320,240)
	await _frames()
	bar = ui.ready_bar.get_global_rect()
	_check(root.get_visible_rect().encloses(bar),"320x240 ready contained")
	_check(bar.encloses(ui.ready_buttons[0].get_global_rect()) and bar.encloses(ui.ready_buttons[1].get_global_rect()),"320x240 both answer controls reachable")
	_check(not ui.duel_bar.get_global_rect().intersects(bar),"320x240 simultaneous prompts are disjoint")
	ui.set_duel_visible(false)
	await _frames()
	bar = ui.ready_bar.get_global_rect()
	_check(root.get_visible_rect().encloses(bar),"ready reflows after duel closes")
	var selected: Array[bool] = []
	ui.ready_chosen.connect(func(ok: bool): selected.append(ok))
	ui.ready_buttons[0].pressed.emit()
	ui.ready_buttons[1].pressed.emit()
	_check(selected==[true,false],"both answer values preserved, once per press")
	_check(ui.ready_bar.visible,"reply does not close before server result")
	var previous_center: Vector2 = ui.ready_buttons[0].get_global_rect().get_center()
	world._receive({"type":"party_ready_result","check_id":"test","all_ready":true,"ready_count":2,"total":2})
	await _frames()
	_check(not ui.ready_bar.visible,"server result closes ready prompt")
	_check(not ui.quick_control_at(previous_center),"closed prompt no longer reserves world point")
	world.queue_free()
	await process_frame
	await process_frame
	print("READY_GEOMETRY_SMOKE: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
