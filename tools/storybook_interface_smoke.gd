extends SceneTree
const Main:=preload("res://main.tscn")
const Save:=preload("res://scripts/save_store.gd")
const Items:=preload("res://scripts/items.gd")
const Skills:=preload("res://scripts/skills.gd")
const Social:=preload("res://scripts/world_social_ui.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1
	print("PASS " if ok else "FAIL ",label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var dir:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(dir):quit(2);return
	var world:=Main.instantiate()
	root.add_child(world)
	await process_frame
	var game:Node=world.game
	var hud:Node=game.hud
	game.save_path=dir.path_join("storybook-smoke.json")
	game.new_game("bellstaff")
	game.flags["chimecross_intro_seen"]=true
	game.started=true
	hud.close_menus()
	if world.arrival.locked():world.arrival.finish()
	game.options.touch="off"
	game.options.ui_skin="storybook"
	game.apply_options()
	for entry in hud.MENU:
		check(hud.menu_group(entry[0])>=0 or entry[0]=="options","Grouped navigation "+entry[0])
		hud.open_menu(entry[0])
		await process_frame
		check(hud.skill_panel.visible if entry[0] in ["hero","skills"] else (hud.bigmap.visible if entry[0]=="map" else hud.windows.visible and hud.windows.mode==entry[0]),"Open "+entry[0])
	hud.close_menu_pages()
	game.target=null
	game.options.hud_profile="immersive"
	hud.hud_combat_poll=0.0
	hud.refresh(.3)
	check(not hud.objective_panel.visible and not hud.dock.visible,"Immersive hides secondary HUD")
	check(hud.left_box.visible and hud.corner_box.visible,"Immersive preserves vitals and menu")
	game.options.hud_profile="full"
	hud.refresh(.3)
	check(hud.objective_panel.visible and hud.dock.visible,"Full restores HUD")
	game.options.hud_profile="adaptive"
	hud.refresh(.3)
	check(hud.objective_panel.visible and not hud.bag_label.visible,"Adaptive preserves main objective")
	check(game.save_game(),"Persist HUD preference")
	var data:Dictionary=Save.read(game.save_path)
	check(data.options.hud_profile=="adaptive" and Save.valid(data),"Valid persisted preference")
	data.options.erase("hud_profile")
	check(Save.valid(data),"Legacy save accepted")
	data.options.hud_profile="invalid"
	check(not Save.valid(data),"Invalid profile rejected")
	game.options.touch="on"
	game.apply_options()
	hud.refresh(.3)
	check(not hud.dock.visible and hud.touch.active,"Mobile uses touch controls")
	hud.open_menu("bag")
	var win:Node=hud.windows
	Items.add(game.flags,"potion_red",3)
	Items.add(game.flags,"ring_0",1)
	win.bag_query=str(Items.ITEMS["potion_red"].name).to_upper()
	check(win.bag_items()==["potion_red"],"Case-insensitive inventory name search")
	win.bag_query="not-a-real-item"
	check(win.bag_items().is_empty(),"Unmatched search returns no items")
	win.bag_query=""
	win.sort="Quantity"
	check(win.bag_items().find("potion_red")<win.bag_items().find("ring_0"),"Quantity sorting")
	win.sort="Name"
	var ordered:Array=win.bag_items()
	var alphabetical:=true
	for i in range(1,ordered.size()):
		alphabetical=alphabetical and str(Items.ITEMS[ordered[i-1]].name).naturalnocasecmp_to(str(Items.ITEMS[ordered[i]].name))<=0
	check(alphabetical,"Alphabetic inventory sorting")
	win.selected="potion_red"
	var slot_holder:=HBoxContainer.new()
	win.body.add_child(slot_holder)
	var count_before:=Items.count(game.flags,"potion_red")
	win._cell(slot_holder,"potion_red",count_before)
	slot_holder.get_child(0).pressed.emit()
	check(Items.count(game.flags,"potion_red")==count_before and win.bag_section=="detail","Touch repeat tap inspects without using item")
	await process_frame
	hud.close_menu_pages()
	hud.open_menu("skills")
	await process_frame
	check(hud.skill_panel.visible and game.input_locked(),"Skill menu blocks world input")
	var panel:Node=hud.skill_panel
	panel.show_tab(0)
	panel.ability_section="browse"
	panel.redraw()
	var tile_holder:=HBoxContainer.new()
	panel.body.add_child(tile_holder)
	panel._ability_tile(tile_holder,"0",62.0,game.player.build(),game.player.level).pressed.emit()
	check(panel.ability_section=="inspect","Touch ability tile opens inspection")
	await process_frame
	game.player.level=6
	panel.show_tab(1)
	var before:=Skills.talent(game.player.build(),"vigor")
	panel.inspect_talent("vigor")
	panel.inspect_talent("vigor")
	check(Skills.talent(game.player.build(),"vigor")==before,"Repeated touch talent inspection spends no points")
	await process_frame
	panel.show_tab(2)
	check(panel.attribute_buttons.size()==Skills.ATTRS.size(),"Stats directly exposes attribute controls")
	check(panel.attribute_buttons["might"][1].is_visible_in_tree(),"Attribute action visible without Build tab")
	check(panel.visible,"Stats and proficiency render on one page")
	hud.close_menu_pages()
	check(not hud.skill_panel.visible and not paused,"Closing menu returns to gameplay")
	hud.open_menu("journal")
	win.tab=0
	win.journal_filter="ready"
	win.redraw()
	check(win.visible and win.journal_filter=="ready","Journal turn-in filter renders")
	win.tab=1
	game.flags.discovered_regions.append("Cloudgrove")
	win.journal_region="Cloudgrove"
	var prior_flags:Dictionary=game.flags.duplicate(true)
	win.redraw()
	check(win.journal_region=="Cloudgrove" and game.flags==prior_flags,"Archived regional notes are read-only")
	hud.open_menu("map")
	check(hud.bigmap.visible and hud.map_legend.visible,"Atlas and controls visible")
	hud.bigmap.atlas_filter="travel"
	check(hud.bigmap.shows("travel") and not hud.bigmap.shows("danger") and hud.minimap.shows("danger"),"Atlas filters do not affect minimap")
	hud.bigmap.atlas_filter="all"
	hud.close_menu_pages()
	hud.show_dialog("Wren","A little light for your journey.")
	check(hud.dialog_continue.text=="Continue" and hud.dialog_continue.custom_minimum_size.y>=52,"Touch dialogue uses large plain continue")
	hud.dialog_continue.pressed.emit()
	check(not hud.dialog_panel.visible,"Dialogue closes")
	hud.open_menu("companions")
	check(hud.menu_group("friends")==hud.menu_group("companions") and hud.menu_group("guild")==hud.menu_group("companions"),"Social navigation grouped")
	hud.open_menu("friends")
	check(win.visible and win.mode=="companions","Offline social request preserves current menu")
	var social:=Social.new()
	root.add_child(social)
	var packets:Array=[]
	social.requested.connect(func(packet):packets.append(packet))
	social.show_section("friends")
	check(packets.size()==1 and packets[0].type=="social_get","Social requests existing state")
	social._act("friend_request",{"handle":""})
	check(packets.size()==1,"Empty friend request rejected")
	social._act("friend_remove",{"handle":"TestFriend"})
	check(packets.size()==1,"Destructive social action requires confirmation")
	social._act("friend_remove",{"handle":"TestFriend"})
	check(packets.size()==2 and packets[1].action=="friend_remove","Confirmed action uses original protocol")
	social._act("guild_leave")
	social.panel.hide()
	social.show_section("guild",false)
	social._act("guild_leave")
	check(packets.size()==2,"Close and reopen clears confirmation")
	social.show_home({"handle":"TestFriend","layout":{}})
	check(social.section=="homes","Home showcase opens Homes tab")
	social.queue_free()
	hud.close_menu_pages()
	var pad:Control=hud.touch
	game.options.touch_hand="right"
	game.options.touch_size="normal"
	game.apply_options()
	var original:Dictionary=pad.buttons()
	game.options.touch_hand="left"
	game.apply_options()
	var mirrored:Dictionary=pad.buttons()
	check(is_equal_approx(original.a0[0].x+mirrored.a0[0].x,pad.size.x),"Left-handed ability cluster mirrors hit targets")
	check(pad._stick_zone(Vector2(pad.size.x*.8,pad.size.y*.8)) and not pad._stick_zone(Vector2(pad.size.x*.2,pad.size.y*.8)),"Left-handed stick zone")
	game.options.touch_size="large"
	game.options.touch_opacity="soft"
	game.apply_options()
	check(pad.buttons().a0[1]>mirrored.a0[1] and is_equal_approx(pad.modulate.a,.64),"Touch size and visibility preferences")
	var safe:=true
	for hand in ["left","right"]:
		for target_size in ["small","normal","large"]:
			game.options.touch_hand=hand
			game.options.touch_size=target_size
			var layout:Dictionary=pad.buttons()
			for id in layout:
				var target:Array=layout[id]
				var centre:Vector2=target[0]
				var radius:float=target[1]
				safe=safe and centre.x>=radius and centre.y>=radius and centre.x+radius<=pad.size.x and centre.y+radius<=pad.size.y and pad.button_at(centre)==id
	check(safe,"Every touch target center remains selectable and within bounds")
	game.options.readable_text=true
	game.options.reduced_motion=true
	game.options.ui_sounds=false
	game.apply_options()
	check(hud.access_readable and hud.access_motion and not game.sfx.ui_enabled,"Accessibility preferences applied")
	var text_label:Label=hud._label(hud.root,"Reading sample",16)
	check(text_label.get_theme_font("font")==hud.readable_font,"Readable body font applied")
	text_label.queue_free()
	hud.open_menu("bag")
	check(is_equal_approx(win.modulate.a,1.0),"Reduced motion disables menu entrance fades")
	hud.close_menu_pages()
	hud.show_dialog("Elder Wren","A long account. ".repeat(150))
	check(hud.dialog_portrait.texture!=null and hud.dialog_scroll.custom_minimum_size.y<=maxf(80.0,hud.root.get_viewport_rect().size.y*.40),"Portrait and bounded long dialogue")
	hud.dialog_panel.hide()
	check(game.save_game(),"Save Grand Polish preferences")
	var grand:Dictionary=Save.read(game.save_path)
	check(Save.valid(grand) and grand.options.reduced_motion and grand.options.readable_text and grand.options.touch_opacity=="soft","Grand Polish preferences round-trip")
	grand.options.touch_hand="invalid"
	check(not Save.valid(grand),"Invalid touch hand rejected")
	grand.options.erase("touch_hand")
	grand.options.erase("reduced_motion")
	grand.options.erase("readable_text")
	grand.options.erase("ui_sounds")
	grand.options.erase("touch_size")
	grand.options.erase("touch_opacity")
	check(Save.valid(grand),"Pre-polish save compatible")
	hud.open_menu("options")
	for section in ["Audio","Display","Touch","Comfort"]:
		win.settings_section=section
		win.redraw()
		check(win.visible and win.body.get_child_count()>=5,"Settings section "+section)
	hud.close_menu_pages()
	print("STORYBOOK_INTERFACE ",checks," checks, ",failures," failures")
	world.process_mode=Node.PROCESS_MODE_DISABLED
	game.sfx.music_on=false
	game.sfx.set_process(false)
	for child in world.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	world.queue_free()
	await process_frame
	quit(1 if failures else 0)
