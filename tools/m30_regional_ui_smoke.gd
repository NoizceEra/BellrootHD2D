extends SceneTree
const SharedWorld = preload("res://scripts/world_presence.gd")

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> bool:
	if not ok:
		push_error("M30_REGIONAL_FAIL: " + message)
		quit(1)
	return ok

func _run() -> void:
	var world := SharedWorld.new()
	root.add_child(world)
	world._attach_encounter()
	world._attach_progression()
	await process_frame
	var state := {"type":"encounter_state","id":"sky_warden","name":"Sky Warden","art":"wisp","x":30.0,"z":-197.0,"hp":240,"max_hp":240,"ai":{"mode":"patrol"}}
	world._receive(state)
	var ui: Variant = world.encounter_ui
	ui.apply_state(state,true,true)
	if not _check(world.encounter_actor.label_name == "Sky Warden" and world.encounter_actor.hp == 240 and ui.title_label.text.contains("SKY WARDEN"),"regional render and heading"):
		return
	state["x"] = 31.0
	world._receive(state)
	if not _check(is_equal_approx(world.encounter_actor.target_position.x,31.0),"authoritative movement snapshot"):
		return
	world._receive({"type":"progression_state","scope":"verified_character","inventory":{"driftglass":2},"quests":{"sky_warden_vigil":2}})
	var progress: Variant = world.progression_ui
	progress.toggle_ledger()
	if not _check(progress.panel.visible and progress.sky_inventory.text.contains("Driftglass: 2"),"persistent inventory panel"):
		return
	progress.toggle_ledger()
	if not _check(not progress.panel.visible,"ledger toggle"):
		return
	world.queue_free()
	await process_frame
	print("M30_REGIONAL_UI_SMOKE_PASS")
	quit(0)
