extends SceneTree
const EncounterUI = preload("res://scripts/world_encounter_ui.gd")
const ProgressUI = preload("res://scripts/world_progression_ui.gd")

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error("M30_LOADOUT_FAIL: " + message)
		quit(1)
	return condition

func _run() -> void:
	var encounter := EncounterUI.new()
	var progress := ProgressUI.new()
	root.add_child(encounter)
	root.add_child(progress)
	await process_frame
	var kit := {"weapon":{"name":"Chorus Bow"},"armour":{"name":"Chorus Leathers"},"power_percent":20,"pulse_ward_percent":20,"next_unlock":null}
	encounter.apply_loadout(kit)
	progress.apply_state({"loadout":kit,"scope":"verified_character","inventory":{"sentinel_leaf":5}})
	if not _check(encounter.kit_label.text.contains("+20% power") and progress.loadout_label.text.contains("Chorus Bow") and progress.loadout_label.text.contains("Full Chorus kit unlocked"), "gear labels"):
		return
	var skills := [{"slot":0,"name":"Ricochet Shot","cost":8},{"slot":1,"name":"Volley","cost":26},{"slot":2,"name":"Piercing Gale","cost":32}]
	encounter.apply_resources({"energy":30,"max_energy":100,"global_ms":0,"regen_per_second":5,"slot_ms":[0,0,6000,0],"skills":skills})
	encounter.apply_state({"hp":180,"max_hp":180},true,true)
	if not _check(encounter.skill_buttons[1].visible and not encounter.skill_buttons[1].disabled and encounter.skill_buttons[2].disabled and not encounter.skill_buttons[3].visible, "skill costs, cooldown and visibility"):
		return
	var emitted := [-1]
	encounter.skill_requested.connect(func(slot: int): emitted[0] = slot)
	encounter.skill_buttons[1].pressed.emit()
	if not _check(emitted[0] == 1, "correct slot signal"):
		return
	encounter.apply_resources({"energy":10,"max_energy":100,"global_ms":1100,"regen_per_second":5,"slot_ms":[0,0,0,0],"skills":skills})
	encounter.apply_state({"hp":180,"max_hp":180},true,true)
	if not _check(encounter.strike.disabled and encounter.skill_buttons[1].disabled, "global recovery gates"):
		return
	encounter.queue_free()
	progress.queue_free()
	await process_frame
	print("M30_LOADOUT_UI_SMOKE_PASS")
	quit(0)
