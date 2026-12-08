extends SceneTree
## M28 renderer smoke: instantiate the real Harmony Bell marker and UI.
const BellUI = preload("res://scripts/world_bell_ui.gd")
const BellMarker = preload("res://scripts/world_bell_marker.gd")
const SharedWorld = preload("res://scripts/world_presence.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var marker := BellMarker.new()
	root.add_child(marker)
	var ui := BellUI.new()
	root.add_child(ui)
	await process_frame
	var state := {"type":"world_interactable_state","id":"chimecross_harmony_bell",
		"name":"Chimecross Harmony Bell","x":2.2,"z":1.8,"phase":"ready",
		"required":2,"participants":[]}
	ui.apply_state(state, true, true, "Moss")
	if not ui.panel.visible or ui.action.disabled:
		push_error("M28 Bell UI did not become available nearby")
		quit(1)
		return
	ui.apply_state({"phase":"gathering","participants":["Moss"],"required":2}, true, true, "Moss")
	if not ui.action.disabled:
		push_error("M28 Bell UI allowed a duplicate ring")
		quit(1)
		return
	marker.celebrate()
	await process_frame
	if marker.celebration <= 0.0:
		push_error("M28 Bell marker did not react")
		quit(1)
		return
	var presence := SharedWorld.new()
	if presence == null:
		push_error("M28 world bridge unavailable")
		quit(1)
		return
	print("M28_BELL_UI_SMOKE_PASS")
	quit(0)
