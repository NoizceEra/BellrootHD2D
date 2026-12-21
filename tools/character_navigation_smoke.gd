extends SceneTree
const Main=preload("res://main.tscn")
const Skills=preload("res://scripts/skills.gd")
const Wardrobe=preload("res://scripts/field_wardrobe.gd")
const Store=preload("res://scripts/save_store.gd")
var checks:=0
var failures:=0
var game:Node
var hud:Node
var panel:Node
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func button(parent:Node,label:String)->Button:
	for child in parent.find_children("*","Button",true,false):
		if child.text==label and child.is_visible_in_tree():return child
	return null
func press(parent:Node,label:String)->void:
	var b:=button(parent,label)
	check("button "+label,is_instance_valid(b) and not b.disabled)
	if is_instance_valid(b) and not b.disabled:b.pressed.emit()
	await process_frame
	await process_frame
func shot(dir:String,label:String)->void:
	if "--capture" not in OS.get_cmdline_user_args():return
	for i in 8:await process_frame
	await RenderingServer.frame_post_draw
	check("capture "+label,root.get_texture().get_image().save_png(dir.path_join(label+".png"))==OK)
func fit_check(label:String,sc:ScrollContainer)->void:
	for i in 4:await process_frame
	var bar:=sc.get_h_scroll_bar()
	print("LAYOUT ",label," view=",hud.root.get_viewport_rect().size," content=",sc.get_child(0).get_combined_minimum_size()," horizontal=",bar.max_value-bar.page)
	check("no horizontal scroll "+label,bar.max_value-bar.page<=2)
func _run()->void:
	var dir:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(dir):quit(2);return
	var mobile:bool="--mobile" in OS.get_cmdline_user_args()
	if "--portrait" in OS.get_cmdline_user_args():root.size=Vector2i(390,720)
	elif mobile:root.size=Vector2i(926,428)
	else:root.size=Vector2i(1280,720)
	var world:=Main.instantiate()
	root.add_child(world)
	await process_frame
	game=world.game
	hud=game.hud
	panel=hud.skill_panel
	game.save_path=dir.path_join("navigation-smoke.json")
	game.new_game("bellstaff")
	game.flags["chimecross_intro_seen"]=true
	game.started=true
	hud.close_menus()
	if world.arrival.locked():world.arrival.finish()
	game.options.touch="on" if mobile else "off"
	game.options.ui_skin="storybook"
	game.options.hud_profile="immersive"
	game.apply_options()
	game.player.level=6
	game.player.refresh_stats()
	await process_frame
	hud.open_menu("hero")
	await process_frame
	check("Stats is direct",panel.visible and panel.tab==2)
	for label in ["Stats","Skills","Talents","Paths","Wear" if hud.root.get_viewport_rect().size.x<610.0 else "Wardrobe","Close","Bag" if hud.root.get_viewport_rect().size.x<610.0 else "Inventory"]:
		check("single navigation "+label,is_instance_valid(button(panel,label)))
	check("no nested Build tab",button(panel,"Build")==null and button(panel,"Overview")==null)
	check("attributes visible",panel.attribute_buttons.size()==Skills.ATTRS.size() and panel.attribute_buttons.might[1].is_visible_in_tree())
	var build:Dictionary=game.player.build()
	var points:=Skills.attr_points(build,game.player.level)
	panel.attribute_buttons.might[1].pressed.emit()
	check("stat + spends exactly one",Skills.attr(build,"might")==1 and Skills.attr_points(build,game.player.level)==points-1)
	panel.attribute_buttons.might[0].pressed.emit()
	check("stat - refunds exactly one",Skills.attr(build,"might")==0 and Skills.attr_points(build,game.player.level)==points)
	await fit_check("stats",panel.scroll_box)
	check("matrix present",is_instance_valid(panel.stat_matrix) and panel.stat_matrix.is_visible_in_tree() and panel.matrix_values.size()==6)
	check("matrix reflects live bonuses",panel.stat_matrix.now==preload("res://scripts/graphs.gd").shares(preload("res://scripts/graphs.gd").snapshot(game)))
	if not panel._narrow():
		var view:Rect2=panel.scroll_box.get_global_rect()
		check("matrix above fold",view.encloses(panel.stat_matrix.get_global_rect()))
		check("attribute controls above fold",panel.attribute_buttons.vigor[1].get_global_rect().end.y<=view.end.y+2)
		check("original matrix left of attributes",panel.stat_matrix.global_position.x<panel.attribute_buttons.vigor[1].global_position.x)
		check("immersive frame remains compact",panel.size.x<hud.root.get_viewport_rect().size.x*.94)
	var nav_y:float=panel.nav_strip.global_position.y
	panel.scroll_box.scroll_vertical=400
	await process_frame
	var scroll_range:float=panel.scroll_box.get_v_scroll_bar().max_value-panel.scroll_box.get_v_scroll_bar().page
	check("stats nav pinned",is_equal_approx(panel.nav_strip.global_position.y,nav_y) and (scroll_range<=2 or panel.scroll_box.scroll_vertical>0) and not panel.scroll_box.is_ancestor_of(panel.nav_strip) and is_instance_valid(button(panel,"Close")))
	panel.scroll_box.scroll_vertical=0
	await process_frame
	await shot(dir,"stats")
	await press(panel,"Bag" if hud.root.get_viewport_rect().size.x<610.0 else "Inventory")
	check("direct inventory from stats",hud.windows.visible and hud.windows.mode=="bag" and not panel.visible)
	await shot(dir,"inventory")
	await press(hud.windows,"Stats")
	check("direct stats from inventory",panel.visible and panel.tab==2 and not hud.windows.visible)
	await press(panel,"Skills")
	check("one action opens skills",panel.tab==0 and panel.ability_section=="browse")
	check("no Browse/Selected split",button(panel,"Selected skill")==null and button(panel,"Browse skills")==null)
	var before:Dictionary=build.duplicate(true)
	await fit_check("skills",panel.scroll_box)
	if not panel._narrow():
		var kit_buttons:=0
		for b in panel.body.find_children("*","Button",true,false):
			if b.has_meta("classic_kit"):kit_buttons+=1
		check("all five calling tabs",kit_buttons==5)
	await shot(dir,"skills")
	await press(panel,Skills.base(game.player.class_id,"0").name)
	check("inspect does not spend",build==before)
	if not panel._narrow():
		check("wide skills master detail",panel.ability_section=="browse" and is_instance_valid(button(panel,"5")) and button(panel,"Back to skills")==null)
		check("equip above fold",panel.scroll_box.get_global_rect().encloses(button(panel,"5").get_global_rect()))
	if panel._narrow():check("detail and back",panel.ability_section=="inspect" and is_instance_valid(button(panel,"Back to skills")))
	await fit_check("skill detail",panel.scroll_box)
	await shot(dir,"skill-detail")
	await press(panel,"5")
	check("direct equip to slot 5",build.loadout[4]=="0")
	var rank:int=int(build.ranks.get("0",0))
	await press(panel,"Upgrade rank (1 point)")
	check("explicit upgrade",int(build.ranks.get("0",0))==rank+1)
	if panel._narrow():
		await press(panel,"Back to skills")
		check("back to browse",panel.ability_section=="browse")
		await press(panel,Skills.base(game.player.class_id,"0").name)
		hud.escape()
		await process_frame
		check("escape backs out of detail",panel.visible and panel.ability_section=="browse")
	await press(panel,"Talents")
	check("direct talents",panel.tab==1)
	if not panel._narrow():
		var nodes:=0
		for b in panel.body.find_children("*","Button",true,false):
			if b.has_meta("talent_node"):nodes+=1
		check("all original talent branches visible",nodes==Skills.TALENTS.size())
	await press(panel,"Guard")
	var talent_before:=Skills.talent(build,"vigor")
	panel.inspect_talent("vigor")
	panel.inspect_talent("vigor")
	await process_frame
	check("inspection safe",Skills.talent(build,"vigor")==talent_before)
	await press(panel,"Add point (1)")
	check("explicit talent purchase",Skills.talent(build,"vigor")==talent_before+1)
	await fit_check("talents",panel.scroll_box)
	await shot(dir,"talents")
	await press(panel,"Calling traits & masteries")
	check("advanced traits reachable",is_instance_valid(button(panel,"Hide advanced traits")))
	await press(panel,"Paths")
	check("paths reachable",panel.tab==3)
	await fit_check("paths",panel.scroll_box)
	await press(panel,"Wear" if hud.root.get_viewport_rect().size.x<610.0 else "Wardrobe")
	var win:Node=hud.windows
	check("appearance one action",win.visible and win.mode=="wardrobe" and not panel.visible and not paused)
	var gear:Dictionary=game.flags.gear.duplicate(true)
	var stats_before:Dictionary=build.duplicate(true)
	await fit_check("appearance",win.scroll_box)
	nav_y=win.nav_strip.global_position.y
	win.scroll_box.scroll_vertical=400
	await process_frame
	check("appearance nav pinned",is_equal_approx(win.nav_strip.global_position.y,nav_y) and not win.scroll_box.is_ancestor_of(win.nav_strip))
	win.scroll_box.scroll_vertical=0
	await process_frame
	await shot(dir,"appearance")
	var direction:int=win.wardrobe_direction
	var old_look:Dictionary=game.flags.look.duplicate(true)
	await press(win,"Turn")
	check("turn preview without applying style",win.wardrobe_direction==(direction+2)%8 and game.flags.look==old_look)
	await press(win,"Barkplate")
	check("appearance immediately applies",Wardrobe.read(game.flags.look).top=="barkplate")
	check("no gear or stat change",game.flags.gear==gear and build==stats_before)
	var picker:OptionButton=win.find_child("ClothingSlot",true,false)
	check("clothing slot picker",is_instance_valid(picker))
	if is_instance_valid(picker):
		picker.select(3)
		picker.item_selected.emit(3)
	await process_frame
	await process_frame
	check("headwear selected",win.field_slot=="head")
	await press(win,"Acorn Circlet")
	check("other clothing slot",Wardrobe.read(game.flags.look).head=="acorn-circlet")
	await press(win,"Show locked")
	check("locked styles available to inspect",not win.earned_only)
	await press(win,"Owned")
	await press(win,"Outfits")
	check("existing full outfits directly reachable",win.tab==2 and is_instance_valid(button(win,"Clear outfit")))
	await fit_check("outfits",win.scroll_box)
	await shot(dir,"outfits")
	await press(win,"Classic looks")
	check("classic reachable",win.tab==1)
	await fit_check("classic",win.scroll_box)
	await shot(dir,"classic")
	await press(win,"Stats")
	check("return to stats",panel.visible and panel.tab==2 and not win.visible)
	await press(panel,"Close")
	check("close restores gameplay",not panel.visible and not win.visible and not paused)
	hud.open_menu("companions")
	await process_frame
	await process_frame
	for label in ["Friends","Guild","Party","Mail","Chat"]:
		check("social row "+label,is_instance_valid(button(hud.windows,label)))
	check("no Group label",button(hud.windows,"Group")==null)
	hud.close_menu_pages()
	await process_frame
	check("save validates",Store.valid(Store.read(game.save_path)))
	check("immersive preference unchanged",game.options.hud_profile=="immersive")
	print("CHARACTER_NAVIGATION %d checks, %d failures" % [checks,failures])
	world.process_mode=Node.PROCESS_MODE_DISABLED
	game.sfx.music_on=false
	game.sfx.set_process(false)
	for child in world.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
