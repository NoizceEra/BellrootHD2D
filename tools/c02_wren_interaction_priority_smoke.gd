extends SceneTree
const Main=preload("res://main.tscn")
const Store=preload("res://scripts/save_store.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
	print("PASS " if ok else "FAIL ", label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	var g:Node=main.game
	g.save_path=folder.path_join("wren-interaction.json")
	g.new_game("bow")
	g.started=true
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.hud.close_menus()
	# Controlled positions isolate selection, not a gameplay traversal test.
	var at:Vector3=g.villager.global_position
	var mina:Node3D=g.town.sprites["lantern-keeper"]
	for ally in g.allies:ally.global_position=at+Vector3(0,0,8)
	g.player.global_position=at+Vector3(0,0,-.6)
	mina.global_position=at+Vector3(0,0,-1.8)
	check(g.town.nearby()=="lantern-keeper","overlapping town NPC fixture")
	check(g._wren_priority() and g.nearby_prompt().contains("Elder Wren"),"closest active Wren prompt")
	g.interact()
	check(g.flags.talked and g.hud.dialog_panel.visible,"Wren quest actually accepted")
	check(Store.read(g.save_path).flags.talked,"opening durable")
	g.hud.dialog_panel.hide()
	check(not g._wren_priority(),"completed opening does not override residents")
	g.flags.talked=false
	mina.global_position=g.player.global_position+Vector3(.1,0,0)
	check(not g._wren_priority(),"closer town resident retains priority")
	g.interact()
	check(not g.flags.talked and g.hud.windows.visible,"closer NPC opens town window")
	g.hud.close_menus()
	mina.global_position=at+Vector3(0,0,-1.8)
	g.player.global_position=at+Vector3(0,0,-2.3)
	check(not g._wren_priority(),"out-of-range Wren denied")
	g.player.global_position=at+Vector3(0,0,-.6)
	g.flags.talked=true
	g.flags.warden=true
	g.flags.done=false
	check(g._wren_priority() and g.nearby_prompt().contains("Elder Wren"),"homecoming priority")
	g.flags.done=true
	g.flags.bells_restored=["fogwarden","rimewarden","stormwarden"]
	check(g._wren_priority(),"Chorus priority")
	g.flags.chorus=true
	check(not g._wren_priority(),"completed Chorus normal selection")
	check(g.load_game() and g.flags.talked and g.quest_info()[0]=="Into the Boughs","Wren reload restores saved opening")
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("C02_WREN_PRIORITY %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
