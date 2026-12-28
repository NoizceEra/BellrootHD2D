extends SceneTree
const Main=preload("res://main.tscn")
const L=preload("res://scripts/lebellia.gd")
const P=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const C=preload("res://scripts/underroot/campaign_completion.gd")
const E=preload("res://scripts/underroot/campaign_epilogue.gd")
const Store=preload("res://scripts/save_store.gd")
var checks:=0
var failures:=0
var g:Node
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func button(label:String)->Button:
	for b in g.hud.windows.find_children("*","Button",true,false):
		if b.text==label and b.is_visible_in_tree():return b
	return null
func has_text(value:String)->bool:
	for label in g.hud.windows.find_children("*","Label",true,false):
		if label.text.contains(value):return true
	return false
func _run()->void:
	var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):quit(2);return
	var mobile:bool="--mobile" in OS.get_cmdline_user_args()
	var chosen:="share" if "--share" in OS.get_cmdline_user_args() else "preserve"
	root.size=Vector2i(390,720) if mobile else Vector2i(1280,720)
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=folder.path_join("underroot-wave03.json")
	g.new_game("bow")
	g.started=true
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.options.touch="on" if mobile else "off"
	g.options.readable_text=true
	g.options.reduced_motion=mobile
	g.apply_options()
	check(E.pages(g.flags).is_empty(),"no premature ending")
	g.hud.windows.open("campaign_epilogue")
	check(not g.sfx.finale_music,"ineligible ending never overrides music")
	g.hud.close_menus()
	# Fixture is the prior completed Vault story, not an end-to-end journey.
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	g.flags.underroot_charter={"schema":"underroot-charter-v1","accepted":true}
	g.flags.underroot_unaa={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
	g.flags.underroot_act={"schema":1,"stage":4,"choice":chosen}
	check(P.eligible(g.flags) and not P.first_contact(g.flags),"eligible without first contact")
	check(g.world.region_stream.registry.enable_underroot_preview(),"native region registry")
	g.world.region_stream.ensure(P.ID)
	var bag:Dictionary=g.flags.bag.duplicate(true)
	var coins:int=g.flags.coins
	var xp:int=g.player.xp
	for id in P.ORDER:
		g.hud.close_menus()
		g.hud.dialog_panel.hide()
		g.dungeon._move(P.CENTER+P.SITES[id])
		await physics_frame
		g.interact()
		await process_frame
		check(not C.complete(g.flags) and E.pages(g.flags).is_empty() and g.hud.windows.mode!="campaign_epilogue","no early ending "+id)
	check(g.flags[P.KEY].records==P.ORDER,"Outer Watch complete")
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	g.dungeon._move(W.FRONTIER_EXIT)
	await physics_frame
	check(g.windgrass_travel(true),"actual reciprocal gate")
	for id in ["courier","owl_watch"]:
		g.hud.close_menus()
		g.hud.dialog_panel.hide()
		g.dungeon._move(W.CENTER+W.SITES[id])
		await physics_frame
		g.interact()
		await process_frame
		check(not C.complete(g.flags) and E.pages(g.flags).is_empty(),"no early ending "+id)
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	g.flags.chests.append("plains_bridge_held") # required finale (round 21)
	g.dungeon._move(W.CENTER+W.SITES.waystation)
	await physics_frame
	await process_frame
	check(g.save_game(),"prior checkpoint")
	var prior:=Store.read(g.save_path)
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"fault fixture")
	g.interact()
	check(not C.complete(g.flags) and g.hud.windows.mode!="campaign_epilogue","failed final save does not unlock ending")
	check(not C.complete(Store.read(g.save_path).flags),"previous save retained")
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove fault")
	g.interact()
	await process_frame
	await process_frame
	check(C.complete(g.flags),"final chapter completion")
	check(C.complete(Store.read(g.save_path).flags),"completion committed before presentation")
	check(g.hud.windows.visible and g.hud.windows.mode=="campaign_epilogue","real epilogue opens")
	check(has_text("THE WORLD TREE SAGA") and has_text("Campaign complete"),"title and completion visible")
	check(has_text("Wren meets him at the crossing"),"owner-approved reunion visible without optional letter")
	check(has_text("I helped the watch join the western and eastern roads."),"earned first-person report visible")
	check(not has_text("I found Sedge's lantern") and not has_text("Wren has lit a second lantern"),"unseen optional beats not claimed")
	check(has_text("second copy" if chosen=="share" else "entrusted"),"choice-aware reflection")
	check(has_text("Credits") and has_text("Godot Engine"),"credits visible")
	check(g.hud.windows.body.has_node("FinalePlate"),"static illustrated plate")
	var plate:Control=g.hud.windows.body.get_node("FinalePlate")
	check(plate.mouse_filter==Control.MOUSE_FILTER_IGNORE,"illustration does not intercept input")
	check(plate.custom_minimum_size.x>=180.0 and absf(plate.custom_minimum_size.y/plate.custom_minimum_size.x-156.0/440.0)<.01,"storybook plate aspect")

	for title in ["I • The first bell","II • The inner roads","III • The charter","IV • The roads that remember","V • The open sky"]:
		check(has_text(title),"chapter reflection "+title)
	check(has_text("does not automatically join a shared world"),"explicit local transition")
	check(is_instance_valid(button("Return to exploration")),"early exit")
	check(not g.hud.turn_card.visible,"orientation prompt never covers finale")
	check(g.sfx.finale_music and g.sfx.pending_region=="campaign_finale","finale soundtrack requested")
	g.sfx.set_region(P.NAME)
	check(g.sfx.pending_region=="campaign_finale","normal region request cannot interrupt finale")
	g.sfx.set_region(W.NAME)
	await create_timer(.9).timeout
	check(g.sfx.region_key=="campaign_finale" and g.sfx.music.stream is AudioStreamOggVorbis,"actual original theme resource selected")
	check(g.sfx.music.stream.loop and absf(g.sfx.music.stream.get_length()-48.0)<.1,"48-second looping composition")
	var music_on:bool=g.sfx.music_on
	g.sfx.set_music(false)
	check(g.sfx.music.volume_db<=-79.0,"music preference mute respected")
	g.sfx.set_music(music_on)
	check(g.sfx.music_on==music_on,"restore original music preference")
	if OS.get_environment("BELLROOT_QA_CAPTURE")!="":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("BELLROOT_QA_CAPTURE"))
	check(g.flags.bag==bag and g.flags.coins==coins and g.player.xp==xp,"no reward mutation")
	var b:=button("Continue exploring")
	check(is_instance_valid(b) and b.custom_minimum_size.y>=44,"explicit accessible continue")
	var bar:ScrollBar=g.hud.windows.scroll_box.get_h_scroll_bar()
	check(bar.max_value-bar.page<=2.0,"no horizontal overflow")
	if is_instance_valid(b):b.pressed.emit()
	await process_frame
	check(not g.hud.windows.visible,"continue dismisses")
	check(not g.sfx.finale_music and g.sfx.pending_region=="plains_windgrass","continue restores regional selection")
	await create_timer(.9).timeout
	check(g.sfx.region_key=="plains_windgrass","region theme restored")
	g.interact()
	await process_frame
	check(g.hud.windows.mode!="campaign_epilogue","repeat conversation no automatic ending")
	g.hud.close_menus()
	check(g.save_game(),"completed checkpoint backup")
	# Deliberately corrupt only the disposable primary. A .tmp is never recovery data.
	var corrupt:=FileAccess.open(g.save_path,FileAccess.WRITE)
	corrupt.store_string("{interrupted")
	corrupt.close()
	var tmp:=FileAccess.open(g.save_path+".tmp",FileAccess.WRITE)
	tmp.store_string(JSON.stringify(prior))
	tmp.close()
	check(C.complete(Store.read(g.save_path).flags),"recover completed backup, ignore uncommitted tmp")
	check(g.load_game() and C.complete(g.flags),"real recovered load")
	g.hud.close_menus()
	check(g.hud.windows.mode!="campaign_epilogue","reload not forced")
	g.hud.windows.open("journal","",3)
	await process_frame
	b=button("Read ending & credits")
	check(is_instance_valid(b),"journal replay button")
	if is_instance_valid(b):b.pressed.emit()
	await process_frame
	await process_frame
	check(g.hud.windows.mode=="campaign_epilogue" and has_text("Credits"),"actual ending replay")
	check(has_text("Wren meets him at the crossing"),"recovered completed save retains reunion")
	check(g.sfx.finale_music,"replay selects ending theme")
	g.hud.windows.open("journal","",3)
	check(not g.sfx.finale_music,"switching window restores music")
	b=button("Read ending & credits")
	if is_instance_valid(b):b.pressed.emit()
	await process_frame
	check(g.sfx.finale_music,"reopen after switching")
	g.hud.escape()
	check(not g.hud.windows.visible,"escape dismisses")
	check(not g.sfx.finale_music,"escape releases soundtrack")
	await process_frame
	check(g.hud.dialog_panel.visible and g.hud.dialog_label.text==E.GLIMPSE[0][1],"closing the ending shows the far tree")
	for i in E.GLIMPSE.size():g.hud.advance_dialog()
	check(not g.hud.dialog_panel.visible and E.GLIMPSE_SEEN in g.flags.chests,"last page marks it seen")
	g.dungeon._move(P.CENTER)
	g.world.region_stream.ensure(P.ID)
	await process_frame
	preload("res://scripts/chapter_legwork.gd").refresh(g)
	check(get_nodes_in_group("beyond_the_ending").size()>0 and get_nodes_in_group("beyond_the_ending").all(func(n):return n.visible),"far trees in sight after the ending")
	g.hud.windows.open("campaign_epilogue")
	g.hud.close_menus()
	await process_frame
	check(not g.hud.dialog_panel.visible,"not shown twice")
	var forged:Dictionary=g.flags.duplicate(true)
	forged.erase("underroot_act")
	check(E.pages(forged).is_empty(),"orphaned record denied")
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("CAMPAIGN_EPILOGUE mobile=%s choice=%s checks=%d failures=%d" % [str(mobile),chosen,checks,failures])
	quit(0 if failures==0 else 1)
