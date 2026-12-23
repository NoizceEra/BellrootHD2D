extends SceneTree
## Chapter I beats through the real game: Wren's first talk, the Rain Bell, the peek spot and Wren's drawer. Needs BELLROOT_QA_SAVE_ROOT.
const SP=preload("res://scripts/story_pages.gd")
const C1=preload("res://scripts/chapter_one.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var dir:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var w:Node=load("res://main.tscn").instantiate()
	root.add_child(w)
	var g:Node=w.game
	g.save_path=dir.path_join("chapter_one_flow.json")
	g.new_game("bellstaff")
	if w.arrival!=null:
		w.arrival.elapsed=999.0
		w.arrival._process(0.01)
	await create_timer(0.5).timeout
	var f:Dictionary=g.flags
	check(not SP.seen(f,"ch1_wheel"),"nothing seen on a new game")
	g._talk_wren()
	check(SP.seen(f,"ch1_wheel"),"Wren's first talk shows the wheel story")
	var n:int=f.chests.count("story_ch1_wheel")
	g.hud.hide_dialog() if g.hud.has_method("hide_dialog") else null
	g._talk_wren()
	check(f.chests.count("story_ch1_wheel")==n,"the wheel story is not recorded twice")
	f.wood=99;f.silver=99
	check(g.craft_rain_bell(),"the Rain Bell can be crafted")
	await process_frame
	check(SP.seen(f,"ch1_bell"),"crafting the Rain Bell records the crooked bell story")
	check(g.save_game() and g.load_game(),"story records survive save and load")
	check(SP.seen(g.flags,"ch1_bell") and SP.seen(g.flags,"ch1_wheel"),"records are still there after load")
	f=g.flags
	f.done=true
	f.chorus=true
	g.update_world()
	g.player.global_position=C1.PEEK
	check(g.nearby_prompt().contains("Look through the gap"),"the game prompt offers the hedge gap")
	g.interact()
	check(SP.seen(f,"ch1_gap"),"using the gap records the story")
	g._talk_wren()
	check(SP.seen(f,"ch1_drawer") and SP.seen(f,"ch1_light"),"Wren's drawer and the light play in order")
	check(C1.drawer_choice(f)==2,"skipping the book saves the quiet answer")
	print("CH1_FLOW checks=%d failures=%d"%[checks,failures])
	quit(1 if failures>0 else 0)
