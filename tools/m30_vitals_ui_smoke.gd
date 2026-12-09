extends SceneTree
const EncounterUI = preload("res://scripts/world_encounter_ui.gd")
const SharedWorld = preload("res://scripts/world_presence.gd")

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error("M30_VITALS_FAIL: " + message)
		quit(1)
	return condition

func _run() -> void:
	var world := SharedWorld.new()
	root.add_child(world)
	world._attach_encounter()
	await process_frame
	var ui: Variant = world.encounter_ui
	var state := {"hp":120,"max_hp":180}
	var packet := {"type":"encounter_resources","energy":60,"max_energy":100,"global_ms":0,"regen_per_second":5,"vitals":{"hp":70,"max_hp":100,"shield":25,"downed":false,"recovery_ms":0},"support":[{"id":"mend","name":"Grove Mend","cost":24},{"id":"revive","name":"Rally Ally","cost":35}],"support_ms":{}}
	world._receive(packet)
	ui.apply_state(state,true,true)
	if not _check(ui.vitals_label.visible and ui.vitals_bar.value == 70 and ui.vitals_label.text.contains("Shield: 25"), "vital display"):
		return
	if not _check(ui.support_buttons["mend"].visible and not ui.support_buttons["mend"].disabled and not ui.support_buttons["guard"].visible, "class support controls"):
		return
	var actions := [""]
	ui.support_requested.connect(func(action: String): actions[0] = action)
	ui.support_buttons["revive"].pressed.emit()
	if not _check(actions[0] == "revive", "support signal"):
		return
	packet["vitals"] = {"hp":0,"max_hp":100,"shield":0,"downed":true,"recovery_ms":20000}
	world._receive(packet)
	ui.apply_state(state,true,true)
	if not _check(ui.strike.disabled and ui.support_buttons["mend"].disabled and ui.vitals_label.text.begins_with("Downed"), "downed gate"):
		return
	packet["vitals"] = {"hp":50,"max_hp":100,"shield":0,"downed":false,"recovery_ms":0}
	world._receive(packet)
	world._receive({"type":"encounter_support_event","action":"revive","source_name":"Moss","target_name":"Fern","amount":50})
	ui.apply_state(state,true,true)
	if not _check(not ui.strike.disabled and ui.hit_label.text.contains("Moss revived Fern"), "revival feedback"):
		return
	world.queue_free()
	await process_frame
	print("M30_VITALS_UI_SMOKE_PASS")
	quit(0)
