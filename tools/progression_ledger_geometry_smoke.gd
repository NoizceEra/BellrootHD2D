extends SceneTree
## Real Godot GUI geometry, ordinary pointer input, scrolling, and timer
## behavior. No reward or persistence claims from these fixture snapshots.
const ProgressUI = preload("res://scripts/world_progression_ui.gd")
var checks := 0
var failures := 0

func _initialize() -> void: call_deferred("_run")
func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("PROGRESSION_GEOMETRY_FAIL ", msg)
func _frames() -> void:
	for _n in range(6): await process_frame
func _snapshot(long_history := false) -> Dictionary:
	var journal: Array = [
		{"name":"Grove Vigil","steps":[{"name":"Sentinel victories","progress":5,"goal":5}]},
		{"name":"The Harmony Toll","steps":[{"name":"Join the bell circle","progress":1,"goal":1}]},
		{"name":"Underroot Vault","steps":[{"name":"Clear the vault","progress":1,"goal":1}]},
		{"name":"Sky Vigil","steps":[{"name":"Warden victories","progress":5,"goal":5}]}]
	if long_history:
		for i in range(20):
			journal.append({"name":"Fixture quest %02d"%i,"steps":[{"name":"First witness","progress":1,"goal":1},{"name":"Second witness","progress":0,"goal":2}]})
	return {"scope":"verified_character","level":30,"xp":94,"coins":1751,"inventory":{"sentinel_leaf":5,"driftglass":4,"vault_shard":10},"loadout":{"weapon":{"name":"Chorus Bow"},"armour":{"name":"Chorus Leathers"},"power_percent":20,"pulse_ward_percent":20,"explicit":true},"quests":{"grove_vigil":5,"sky_warden_vigil":5},"journal":journal,"titles":["Grove Guardian","Sky Warden","Vault Victor"],"collection":{"ready":true,"gear":[1,2],"companions":[1]}}
func _click(view: Viewport, pos: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = pos
	down.global_position = pos
	down.pressed = true
	view.push_input(down)
	await _frames()
	var up := down.duplicate() as InputEventMouseButton
	up.pressed = false
	view.push_input(up)
	await _frames()
func _wheel(view: Viewport, pos: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_WHEEL_DOWN
	event.position = pos
	event.global_position = pos
	event.pressed = true
	view.push_input(event)
	await _frames()
func _run() -> void:
	# Same engine controls regardless of viewport. No scaled image mockups.
	for shape in [Vector2i(1280,720),Vector2i(960,540),Vector2i(720,1280),Vector2i(480,800),Vector2i(360,640),Vector2i(640,360),Vector2i(320,240)]:
		var view := SubViewport.new()
		view.size=shape
		root.add_child(view)
		var ui := ProgressUI.new()
		view.add_child(ui)
		await _frames()
		var bounds := view.get_visible_rect()
		var tag := str(shape)
		var snapshot := _snapshot(true)
		ui.apply_state(snapshot)
		await _frames()
		_check(not ui.panel.visible and not ui.toast_panel.visible,tag+" state alone does not obscure exploration")
		ui.show_reward({"scope":"verified_character","source":"gather_root_patch","earned":{"xp":4,"coins":0,"root_fibre":1}})
		await _frames()
		var toast := ui.toast_panel.get_global_rect()
		_check(not ui.panel.visible and ui.toast_panel.visible,tag+" unpinned reward is notice only")
		_check(bounds.encloses(toast) and toast.size.y<100,tag+" compact toast fits")
		_check(ui.toast_label.text.contains("+1 Root Fibre"),tag+" exact reward content")
		_check(not ui.quick_control_at(toast.get_center()) and ui.toast_panel.mouse_filter==Control.MOUSE_FILTER_IGNORE and ui.toast_label.mouse_filter==Control.MOUSE_FILTER_IGNORE,tag+" passive notice leaves world input available")
		ui.toggle_ledger()
		await _frames()
		var rect := ui.panel.get_global_rect()
		var close_rect := ui.close_button.get_global_rect()
		var scroller := ui.scroll.get_global_rect()
		print("PROGRESSION_GEOMETRY ",shape," ledger ",rect," scroll ",scroller," toast ",toast)
		_check(bounds.encloses(rect),tag+" long history ledger fits viewport")
		_check(rect.encloses(close_rect) and close_rect.size.y>=44,tag+" reachable fixed close target")
		_check(rect.encloses(scroller) and not scroller.intersects(close_rect),tag+" scroll viewport separate from close")
		_check(ui.scope_label.text.contains("SERVER-SAVED") and rect.encloses(ui.scope_label.get_global_rect()),tag+" fixed verified scope")
		_check(ui.close_button.focus_mode==Control.FOCUS_NONE,tag+" Close leaves chat keyboard available")
		_check(ui.quick_control_at(close_rect.get_center()) and ui.quick_control_at(scroller.get_center()),tag+" actual ledger owns only its GUI area")
		_check(not ui.quick_control_at(Vector2(1,1)),tag+" ordinary world point outside stays free")
		_check(ui.journal_label.text.contains("Fixture quest 19") and ui.loadout_label.text.contains("Chorus Bow"),tag+" no journal or owned gear truncation")
		_check(ui.scroll.get_v_scroll_bar().max_value>ui.scroll.get_v_scroll_bar().page,tag+" long history actually scrolls")
		await _wheel(view,scroller.get_center())
		_check(ui.scroll.scroll_vertical>0,tag+" ordinary wheel input scrolls")
		var bar: VScrollBar=ui.scroll.get_v_scroll_bar()
		ui.scroll.scroll_vertical=int(bar.max_value)
		await _frames()
		_check(absf(ui.scroll.scroll_vertical-(bar.max_value-bar.page))<=1.0,tag+" bottom history reachable")
		_check(ui.close_button.get_global_rect().is_equal_approx(close_rect),tag+" close stays stationary while scrolling")
		ui.show_reward({"scope":"verified_character","source":"gather_root_patch","earned":{"xp":4,"coins":0,"root_fibre":1}})
		await _frames()
		_check(ui.panel.visible and not ui.toast_panel.visible and ui.event_label.text.contains("+1 Root Fibre"),tag+" reward while pinned stays in ledger")
		ui.visible=false
		_check(not ui.quick_control_at(close_rect.get_center()),tag+" externally hidden canvas releases input")
		ui.visible=true
		if shape in [Vector2i(1280,720),Vector2i(360,640),Vector2i(640,360)]:
			var resized := Vector2i(360,640) if shape.x==1280 else Vector2i(1280,720)
			view.size=resized
			await _frames()
			_check(view.get_visible_rect().encloses(ui.panel.get_global_rect()),tag+" orientation resize remains in viewport")
			_check(absf(ui.panel.get_global_rect().get_center().x-resized.x/2.0)<=2.0,tag+" orientation resize centered")
		await _click(view,ui.close_button.get_global_rect().get_center())
		_check(not ui.panel.visible and not ui.ledger_pinned and not ui.toast_panel.visible,tag+" ordinary pointer closes once")
		_check(not ui.quick_control_at(close_rect.get_center()),tag+" closed ledger releases input")
		ui.toggle_ledger()
		await _frames()
		_check(ui.scroll.scroll_vertical==0,tag+" reopened ledger starts at top")
		ui.apply_state({"scope":"session","level":1,"xp":0,"coins":0})
		await _frames()
		_check(ui.scope_label.text.contains("SESSION-ONLY") and not ui.scope_label.text.contains("SERVER-SAVED"),tag+" trial never described as persistent")
		ui.toggle_ledger()
		view.queue_free()
		await _frames()

	# Actual timer: the previous expiry must not erase a more recent reward.
	var ui:=ProgressUI.new()
	root.add_child(ui)
	await _frames()
	ui.show_reward({"source":"gather_root_patch","earned":{"root_fibre":1}})
	await create_timer(1.0).timeout
	ui.show_reward({"source":"gather_root_patch","earned":{"root_fibre":2}})
	await create_timer(7.2).timeout
	_check(ui.toast_panel.visible and ui.toast_label.text.contains("+2 Root Fibre"),"older expiry does not clear newer reward")
	await create_timer(1.0).timeout
	_check(not ui.toast_panel.visible and not ui.panel.visible,"latest reward expires without opening ledger")
	ui.toggle_ledger()
	ui.show_reward({"source":"gather_root_patch","earned":{"root_fibre":3}})
	await create_timer(8.2).timeout
	_check(ui.panel.visible and not ui.toast_panel.visible,"pinned ledger remains open after reward timer")
	ui.queue_free()
	await _frames()
	print("PROGRESSION_GEOMETRY_SMOKE: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
