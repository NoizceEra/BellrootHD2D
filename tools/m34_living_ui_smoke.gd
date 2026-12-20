extends SceneTree
const World := preload("res://scripts/world_presence.gd")
func _initialize() -> void:
	call_deferred("_run")
func _check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("M34_UI_FAIL: "+message)
		quit(1)
	return ok
func _run() -> void:
	var world:=World.new()
	root.add_child(world)
	world._attach_living()
	world._attach_dungeon()
	await process_frame
	var living: Variant=world.living_view
	var dungeon: Variant=world.dungeon_ui
	var sent: Array=[]
	living.requested.connect(func(packet: Dictionary):sent.append(packet))
	dungeon.requested.connect(func(packet: Dictionary):sent.append(packet))
	world._receive({"type":"living_state","name":"Reedmarsh","event":"Lanterns of the Marsh","phase":"active","goal":2,"contributions":1,"remaining_ms":45000,"sites":[{"id":"reed_fibre","name":"Marsh Fibre","x":136,"z":-38,"item":"root_fibre","claimed":false}],"route":{"target":"chimecross","x":136,"z":-38}})
	living.set_player(Vector3(136,0,-38))
	living._refresh()
	if not _check(living.panel.visible and not living.gather.disabled and living.sites.size()==1,"regional site HUD"): return
	living.gather.pressed.emit()
	if not _check(sent[-1].type=="living_gather","gather signal"):return
	world._receive({"type":"living_encounter_state","enemy_id":"marsh_snail","name":"Lanternsnail","art":"lanternsnail","x":137,"z":-38,"hp":70,"max_hp":70,"pulse":{"radius":2.8}})
	living._refresh()
	if not _check(living.actors.size()==1 and living.pulse_markers.size()==1 and not living.strike.disabled,"creature and telegraph"):return
	living.data["field_guide"]={"period":"night","weather":"mist","guide":"Reedkeeper Fen","nearby":true,"creatures":[{"name":"Lanternsnail","hp":70,"pattern":"bastion","material":"root_fibre"}]}
	world._receive({"type":"living_encounter_resources","enemy_id":"marsh_snail","energy":100,"max_energy":120,"regen_per_second":8,"vitals":{"hp":100},"tactic":{"name":"Rootbreak","cost":26,"remaining_ms":0}})
	living._refresh()
	if not _check(living.tactic.visible and not living.tactic.disabled and living.guide_label.visible,"tactical and guide controls"):return
	living.tactic.pressed.emit()
	if not _check(sent[-1].action=="tactic" and sent[-1].target_id=="marsh_snail","tactical action signal"):return
	living.lore_button.pressed.emit()
	if not _check(sent[-1].type=="living_guide" and sent[-1].topic=="lore","guide action signal"):return
	world._receive({"type":"living_guide","name":"Reedkeeper Fen","text":"Listen to the reeds."})
	if not _check(living.guide_dialog.dialog_text=="Listen to the reeds.","guide dialogue"):return
	living.guide_dialog.hide()
	living.bestiary_button.pressed.emit()
	if not _check(living.guide_dialog.dialog_text.contains("Lanternsnail"),"bestiary display"):return
	living.guide_dialog.hide()
	living.toggle_panel()
	living.apply_world(living.data)
	if not _check(not living.panel.visible and living.field_toggle.visible,"user toggle survives server refresh and remains reachable"):return
	var state:={"type":"dungeon_state","id":"qa","phase":"runes","wave":0,"enemy":"Rootbound Guardian","hp":0,"max_hp":90,"notice":"Attune the vault runes","roster":[{"id":"a","name":"Fern","online":true,"accepted":true},{"id":"b","name":"Moss","online":true,"accepted":true}],"space":{"width":9,"height":10,"walls":[[2,3],[6,3]],"runes":[{"id":"anchor","x":2,"z":6},{"id":"resonance","x":6,"z":6}],"checkpoint":{"x":4,"z":3},"enemy":{"x":4,"z":4},"self":"a","players":[{"id":"a","x":3,"z":8},{"id":"b","x":5,"z":8}]}}
	world._receive(state)
	if not _check(dungeon.space_view.visible and dungeon.movement.visible and dungeon.space_view.figures.size()==2,"private isometric room"):return
	dungeon.movement.get_child(1).pressed.emit()
	if not _check(sent[-1].type=="dungeon_move" and sent[-1].direction=="north","movement signal"):return
	state.phase="combat"
	state.hp=90
	state.notice="The guardian awakens."
	state.energy=100
	state.pulse_ms=2200
	state.can_strike=false
	world._receive(state)
	if not _check(dungeon.space_view.warning.visible and dungeon.buttons.strike.disabled and not dungeon.buttons.dodge.visible,"spatial strike range and pulse"):return
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless":
		root.size=Vector2i(900,700)
		await process_frame
		await RenderingServer.frame_post_draw
		await process_frame
		await RenderingServer.frame_post_draw
		var shot:=root.get_texture().get_image()
		if shot!=null and not shot.is_empty():
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/qa/m34"))
			var result:=shot.save_png("res://build/qa/m34/spatial_vault.png")
			print("M34_CAPTURE_EXIT ",result)
			if result!=OK:push_error("M34 capture save failed: "+str(result))
	world._receive({"type":"dungeon_closed","notice":"QA complete"})
	if not _check(not dungeon.panel.visible,"cleanup"):return
	world.queue_free()
	await process_frame
	print("M34_LIVING_UI_SMOKE_PASS")
	quit(0)
