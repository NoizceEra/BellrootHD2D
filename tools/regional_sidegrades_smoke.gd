extends SceneTree
const Main=preload("res://main.tscn")
const I=preload("res://scripts/items.gd")
const ids=["reedwatch_circlet","wayfarer_grips","fogglass_pendant","rimeward_wrap","skywright_grips","rootward_locket"]
var checks:=0
var fails:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:fails+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty():quit(2);return
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	var g:Node=main.game
	g.save_path=folder.path_join("sidegrades.json")
	g.new_game("bow")
	g.started=true
	g.hud.close_menus()
	for id in ids:
		var it:Dictionary=I.ITEMS[id]
		var recipe:Array=I.RECIPES.filter(func(r):return r[1]==id)[0]
		g.flags.coins=recipe[4]+100
		for mat in recipe[3]:I.add(g.flags,mat,recipe[3][mat])
		check(I.can_craft(g.flags,recipe),"recipe available "+id)
		check(it.desc in I.describe(id),"visible item lore "+id)
		check(g.save_game(),"pre-craft checkpoint "+id)
		var previous:Dictionary=g.flags.duplicate(true)
		check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"fault setup")
		check(not g.town.craft(recipe) and g.flags==previous,"atomic craft rollback "+id)
		check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"fault removed")
		check(g.town.craft(recipe) and I.count(g.flags,id)==1,"craft succeeds "+id)
		check(g.flags.coins==100,"fee exactly once")
		check(not I.can_craft(g.flags,recipe),"ingredients consumed")
		for mat in I.salvage_yield(id):check(I.salvage_yield(id)[mat]<recipe[3][mat],"no ingredient loop")
		check(I.equip(g.flags,id),"equip "+id)
		check(g.flags.gear[it.slot]==id,"correct slot")
		check(I.unequip(g.flags,it.slot),"unequip "+id)
		check(g.save_game() and g.load_game() and I.count(g.flags,id)==1,"persisted gear "+id)
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	main.queue_free()
	await process_frame
	print("REGIONAL_SIDEGRADES %d checks, %d failures" % [checks,fails])
	quit(1 if fails else 0)
