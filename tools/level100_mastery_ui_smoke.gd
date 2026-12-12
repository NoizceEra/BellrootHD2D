extends SceneTree
const Main=preload("res://main.tscn")
const Skills=preload("res://scripts/skills.gd")
var checks:=0
var failures:=0
var game:Node
var panel:Node
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func button(label:String)->Button:
	for b in panel.find_children("*","Button",true,false):
		if b.text==label and b.is_visible_in_tree():return b
	return null
func press(label:String)->void:
	var b:=button(label)
	check("button "+label,is_instance_valid(b) and not b.disabled)
	if is_instance_valid(b) and not b.disabled:b.pressed.emit()
	await process_frame
	await process_frame
func _run()->void:
	var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):quit(2);return
	var mobile:bool="--mobile" in OS.get_cmdline_user_args()
	root.size=Vector2i(390,720) if mobile else Vector2i(1280,720)
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	game=main.game
	game.save_path=folder.path_join("underroot-wave03.json")
	game.new_game("bellstaff")
	game.started=true
	if game.world.arrival.locked():game.world.arrival.finish()
	game.world.arrival.story_available=false
	game.options.touch="on" if mobile else "off"
	game.apply_options()
	game.player.level=54
	game.player.refresh_stats()
	panel=game.hud.skill_panel
	game.hud.close_menus()
	game.hud.open_menu("skills")
	await process_frame
	await process_frame
	var label:String=Skills.base("bellstaff","44").name
	check("mastery visible at 54",is_instance_valid(button(label)))
	var initial:Dictionary=game.player.build().duplicate(true)
	await press(label)
	check("selected mastery locked",panel.picked=="44" and button("5")==null and game.player.build()==initial)
	game.hud.close_menus()
	game.player.level=55
	game.player.refresh_stats()
	game.hud.open_menu("skills")
	await process_frame
	await process_frame
	await press(label)
	await press("5")
	check("actual equipped mastery",game.player.build().loadout[4]=="44" and game.player.ability(4).name==label)
	await press("Upgrade rank (1 point)")
	check("actual rank spend",game.player.build().ranks.get("44")==1)
	var bar:ScrollBar=panel.scroll_box.get_h_scroll_bar()
	await process_frame
	await process_frame
	check("no horizontal overflow",bar.max_value-bar.page<=2.0)
	game.hud.close_menus()
	game.player.level=54
	check("unearned mastery cannot cast",game.player.ability(4).is_empty())
	game.player.level=100
	game.player.refresh_stats()
	game.hud.open_menu("hero")
	await process_frame
	var max_text:=false
	for l in panel.find_children("*","Label",true,false):
		if l.text=="Max level":max_text=true
	check("max level UI",max_text)
	main.process_mode=Node.PROCESS_MODE_DISABLED
	game.set_process(false)
	game.sfx.music_on=false
	game.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("LEVEL100_UI mobile=%s checks=%d failures=%d" % [str(mobile),checks,failures])
	quit(0 if failures==0 else 1)
