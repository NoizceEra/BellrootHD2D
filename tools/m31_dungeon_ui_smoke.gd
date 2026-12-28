extends SceneTree
const World = preload("res://scripts/world_presence.gd")
func _initialize() -> void:
	call_deferred("_run")
func _check(ok: bool, message: String) -> bool:
	if not ok:
		push_error("M31_UI_FAIL: "+message)
		quit(1)
	return ok
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_dungeon()
	world._attach_progression()
	await process_frame
	var ui: Variant = world.dungeon_ui
	var data := {"type":"dungeon_state","phase":"invite","notice":"Accept","roster":[{"name":"Fern","online":true,"accepted":false}]}
	world._receive(data)
	if not _check(ui.panel.visible and ui.buttons["accept"].visible,"invite"):
		return
	data["phase"]="combat"
	data["hp"]=90
	data["max_hp"]=90
	data["energy"]=60
	data["pulse_ms"]=2200
	data["vitals"]={"hp":75,"shield":0,"downed":false}
	data["abilities"]=[{"id":"guard","name":"Rootguard","cost":20}]
	world._receive(data)
	if not _check(ui.bar.value==90 and ui.buttons["dodge"].visible and ui.buttons["guard"].visible,"combat HUD"):
		return
	# Refresh-gate sentinel: _process must not rebuild the
	# panel every frame (0.1s gate, world_living_view mirror),
	# but apply_state still refreshes immediately. No frame
	# awaits between these calls, so engine _process cannot
	# interleave; apply_state reset refresh_elapsed to 0.
	ui.detail.text="SENTINEL"
	ui.refresh_elapsed=0.0
	ui._process(0.05)
	ui._process(0.04)
	if not _check(ui.detail.text=="SENTINEL","refresh gate holds under 0.1s"):
		return
	ui._process(0.02)
	if not _check(ui.detail.text!="SENTINEL" and ui.detail.text.contains("HP"),"refresh gate fires at 0.1s"):
		return
	ui.detail.text="SENTINEL"
	ui._process(0.05)
	if not _check(ui.detail.text=="SENTINEL","refresh gate resets after firing"):
		return
	ui.detail.text="SENTINEL"
	world._receive(data)
	if not _check(ui.detail.text!="SENTINEL","apply_state refreshes immediately"):
		return
	var sent := [{}]
	ui.requested.connect(func(packet: Dictionary): sent[0]=packet)
	ui.buttons["dodge"].pressed.emit()
	if not _check(sent[0].get("action","")=="dodge","action signal"):
		return
	world._receive({"type":"progression_state","inventory":{"vault_shard":1},"journal":[{"name":"Underroot Vault","complete":true,"steps":[{"name":"Clear vault","progress":1,"goal":1}]}]})
	if not _check(world.progression_ui.journal_label.text.contains("Vault Shards: 1") and world.progression_ui.journal_label.text.contains("Underroot Vault: 1/1"),"quest journal"):
		return
	world._receive({"type":"dungeon_closed"})
	if not _check(not ui.panel.visible,"close"):
		return
	ui.detail.text="SENTINEL"
	ui._process(0.2)
	if not _check(ui.detail.text=="SENTINEL","empty state never refreshes"):
		return
	world.queue_free()
	await process_frame
	print("M31_DUNGEON_UI_SMOKE_PASS")
	quit(0)
