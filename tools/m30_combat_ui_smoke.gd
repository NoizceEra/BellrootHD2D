extends SceneTree
const SharedWorld = preload("res://scripts/world_presence.gd")
const EncounterUI = preload("res://scripts/world_encounter_ui.gd")

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error("M30_FAIL: " + message)
		quit(1)
	return condition

func _run() -> void:
	var ui := EncounterUI.new()
	var world := SharedWorld.new()
	root.add_child(ui)
	root.add_child(world)
	await process_frame
	var state := {"type":"encounter_state","id":"grove_sentinel","hp":112,"max_hp":180,"x":5,"z":4,"contributor_count":2,"phase":"stirring","pulse":{"radius":2.8}}
	ui.apply_resources({"energy":68,"max_energy":100,"global_ms":1100,"regen_per_second":5})
	ui.apply_state(state, true, true)
	if not _check(ui.panel.visible and ui.strike.disabled and ui.resource_label.text.begins_with("Shared energy: 68"), "resource HUD"):
		return
	if not _check(ui.status.text.begins_with("Resonance incoming"), "pulse warning"):
		return
	world._receive(state)
	await process_frame
	if not _check(is_instance_valid(world.encounter_actor) and world.encounter_actor.visible and world.encounter_actor.hp == 112, "shared Sentinel rendered"):
		return
	world._presence({"id":"friend","name":"Moss","class_id":"bow","look":"look:leather0.none.bow1","x":2.0,"z":1.0})
	world._receive({"type":"player_appearance","id":"friend","look":"look:leather0.none.bow2","x":2.0,"z":1.0})
	if not _check(world.peers["friend"].look_id == "look:leather0.none.bow2", "remote equipment update"):
		return
	world._receive({"type":"encounter_state","id":"grove_sentinel","hp":0,"max_hp":180,"x":5,"z":4})
	if not _check(not world.encounter_actor.visible, "defeated Sentinel hidden"):
		return
	world.queue_free()
	ui.queue_free()
	await process_frame
	print("M30_COMBAT_UI_SMOKE_PASS")
	quit(0)
