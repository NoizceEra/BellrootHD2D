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
	else:print("PASS_NATIVE_ECONOMY "+label)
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
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var fixture:Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("BELLROOT_QA_FIXTURE")))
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
	var local:Dictionary=game.deep_progress.snapshot()
	var before:Dictionary=game.flags.duplicate(true)
	check("native economy connects",p.qa_begin(fixture))
	await wait_for(func():return p.qa_ready or not p.qa_expedition)
	check("economy negotiated",p.qa_ready and p.qa_economy_enabled)
	if fixture.get("mode")=="gather":
		check("spring actual interaction",p.qa_economy_site()=="spring" and game.nearby_prompt().contains("Lumenwater Spring"))
		game.interact()
		await wait_for(func():return p.qa_revision==3 or not p.qa_expedition)
		check("fixed gathered yields",p.qa_revision==3 and p.qa_supplies.get("reed_fibre")==3 and p.qa_supplies.get("lantern_resin")==2 and p.qa_supplies.get("rootglass")==2 and p.qa_supplies.get("silt_pearl")==2)
		check("quest and gather recorded",p.qa_economy.get("done",[]).has("lumen_sample") and p.qa_economy.get("collected",[]).has("spring"))
		game.interact()
		await wait_for(func():return p.qa_pending.is_empty())
		check("repeat gather denied",p.qa_revision==3 and p.qa_last_result.get("code")=="unavailable")
	else:
		check("forge actual interaction",p.qa_economy_site()=="forge" and not game.underroot_workbench_allowed())
		game.interact()
		await wait_for(func():return p.qa_revision==5 or not p.qa_expedition)
		check("lantern paid and quest advanced",p.qa_revision==5 and p.qa_supplies.get("accord_lantern")==1 and p.qa_supplies.get("reed_fibre")==2 and p.qa_supplies.get("lantern_resin")==1)
		await create_timer(.25).timeout
		check("real workbench opened",game.hud.windows.visible and game.hud.windows.mode=="underroot_workbench")
		var craft:=button(game.hud.windows,"Craft Ratchet Bow")
		check("real craft button available",is_instance_valid(craft) and not craft.disabled)
		if is_instance_valid(craft) and not craft.disabled:craft.pressed.emit()
		await wait_for(func():return p.qa_revision==6 or not p.qa_expedition)
		check("craft consumes exact ingredients",p.qa_revision==6 and p.qa_supplies.get("ratchet_bow")==1 and p.qa_supplies.get("reed_fibre")==0 and p.qa_supplies.get("spring_coil")==1)
		await create_timer(.25).timeout
		craft=button(game.hud.windows,"Craft Ratchet Bow")
		check("duplicate craft button disabled",is_instance_valid(craft) and craft.disabled)
		var equip:=button(game.hud.windows,"Equip Ratchet Bow")
		check("real equip available",is_instance_valid(equip) and not equip.disabled)
		if is_instance_valid(equip) and not equip.disabled:equip.pressed.emit()
		await wait_for(func():return p.qa_revision==7 or not p.qa_expedition)
		check("equipment committed",p.qa_revision==7 and p.qa_economy.get("equipped",{}).get("weapon")=="ratchet_bow")
		await create_timer(.25).timeout
		var unequip:=button(game.hud.windows,"Unequip Ratchet Bow")
		check("real unequip available",is_instance_valid(unequip) and not unequip.disabled)
		if is_instance_valid(unequip) and not unequip.disabled:unequip.pressed.emit()
		await wait_for(func():return p.qa_revision==8 or not p.qa_expedition)
		check("unequip committed",p.qa_revision==8 and p.qa_economy.get("equipped",{}).is_empty())
	check("local ledger and currency untouched",game.deep_progress.snapshot()==local and game.flags.bag==before.bag and game.flags.coins==before.coins)
	p.qa_end()
	await process_frame
	check("safe return",not p.qa_expedition and game.player.is_physics_processing() and not game.hud.windows.visible)
	print("NATIVE_PG_ECONOMY %d checks, %d failures" % [checks,failures])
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
