extends SceneTree
const Main=preload("res://main.tscn")
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func wait_for(predicate:Callable,ms:=12000)->bool:
	var end:=Time.get_ticks_msec()+ms
	while Time.get_ticks_msec()<end:
		if predicate.call():return true
		await create_timer(.02).timeout
	return false
func button(panel:Node,label:String)->Button:
	for b in panel.find_children("*","Button",true,false):
		if b.text==label and b.is_visible_in_tree():return b
	return null
func _run()->void:
	var file:=OS.get_environment("BELLROOT_QA_FIXTURE")
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if file.is_empty() or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var fixture:Variant=JSON.parse_string(FileAccess.get_file_as_string(file))
	if not fixture is Dictionary:quit(2);return
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	var game:Node=main.game
	game.save_path=scratch.path_join("underroot-wave03.json")
	game.new_game("bow")
	game.started=true
	game.hud.close_menus()
	await process_frame
	if game.world.arrival.locked():game.world.arrival.finish()
	game.world.arrival.story_available=false
	var p:Node=game.shared_presence
	var before:Dictionary=game.flags.duplicate(true)
	var local:Dictionary=game.deep_progress.bag.duplicate(true)
	var saved:=FileAccess.get_file_as_string(game.save_path) if FileAccess.file_exists(game.save_path) else ""
	check("connect actual client",p.qa_begin(fixture))
	var ready:=await wait_for(func():return p.qa_ready or not p.qa_expedition)
	check("server-authorized Refuge",ready and p.qa_ready and p.qa_region=="underroot_refuge" and p.qa_exchange_enabled)
	check("authoritative initial materials",p.qa_supplies.get("silt_pearl")==2 and p.qa_supplies.get("rootglass")==1)
	check("provisioner proximity",game.underroot_provisions_allowed())
	check("solo gear and interactions cannot leak into shared authority",not game.underroot_gear_active() and not game.underroot_interact() and not game.underroot_rest())
	check("unimplemented shared combat fails closed",not game.cast_slot(0) and not game.command_chorling())
	game.interact()
	await process_frame
	check("actual provision window",game.hud.windows.visible and game.hud.windows.mode=="underroot_provisions")
	var resin:=button(game.hud.windows,"Exchange Lantern Resin")
	check("real offer available",is_instance_valid(resin) and not resin.disabled)
	if is_instance_valid(resin) and not resin.disabled:resin.pressed.emit()
	var applied:=await wait_for(func():return p.qa_revision==1 or not p.qa_expedition)
	check("real exchange receipt",applied and p.qa_ready and p.qa_revision==1 and p.qa_supplies.get("silt_pearl")==1 and p.qa_supplies.get("lantern_resin")==1)
	await create_timer(.25).timeout
	resin=button(game.hud.windows,"Exchange Lantern Resin")
	check("duplicate button disabled",is_instance_valid(resin) and resin.disabled)
	var fibre:=button(game.hud.windows,"Exchange Reed Fibre")
	check("second actual offer",is_instance_valid(fibre) and not fibre.disabled)
	if is_instance_valid(fibre) and not fibre.disabled:fibre.pressed.emit()
	var second:=await wait_for(func():return p.qa_revision==2 or not p.qa_expedition)
	check("second exchange persisted",second and p.qa_ready and p.qa_revision==2 and p.qa_supplies.get("rootglass")==0 and p.qa_supplies.get("reed_fibre")==1)
	check("no local ledger or normal currency change",game.deep_progress.bag==local and game.flags.bag==before.bag and game.flags.coins==before.coins)
	p.qa_end()
	await process_frame
	check("safe close",not p.qa_expedition and not game.hud.windows.visible and game.player.is_physics_processing())
	check("save unchanged",saved==(FileAccess.get_file_as_string(game.save_path) if FileAccess.file_exists(game.save_path) else ""))
	print("NATIVE_PG_BARTER %d checks, %d failures" % [checks,failures])
	main.process_mode=Node.PROCESS_MODE_DISABLED
	game.navigator.reset()
	game.sfx.music_on=false
	game.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
