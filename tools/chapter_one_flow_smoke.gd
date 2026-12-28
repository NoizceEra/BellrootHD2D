extends SceneTree
## Chapter I beats through the real game: Wren's first talk, the Rain Bell, the peek spot and Wren's drawer. Needs BELLROOT_QA_SAVE_ROOT.
const SP=preload("res://scripts/story_pages.gd")
const C1=preload("res://scripts/chapter_one.gd")
const Chain=preload("res://scripts/story_chain.gd")
const M24=preload("res://scripts/m24_finale.gd")
const Pebble=preload("res://scripts/pebble_return.gd")
const Arrival=preload("res://scripts/willowmere_arrival.gd")
const Skyway=preload("res://scripts/cloudgrove_skyway.gd")
const Seal=preload("res://scripts/cloudgrove_seal_wayfinder.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func check_route(flags:Dictionary, clue:String, capital_first:bool=false)->void:
	var before:=flags.duplicate(true)
	var reply:=C1.drawer_reply(flags)
	check(reply.contains(clue),"Wren's drawer points to "+clue)
	check(reply.contains("Go and see Lebellia first")==capital_first,"capital guidance matches the earned handoff")
	check(reply.ends_with("take a friend."),"Wren keeps her companion advice")
	check(flags==before,"drawer guidance reads saved progress without changing it")
func check_routes()->void:
	var early:Dictionary={"chorus":true,"done":true}
	check_route(early,"Mina")
	check(C1.drawer_reply(early).contains("A bell is no use to a traveller who cannot get home."),"Wren's established road-home promise stays in the repaired handoff")
	var crossing:=early.duplicate(true)
	crossing["quests"]={M24.LAST:{"done":true}}
	check_route(crossing,"Pebble")
	var willow:=crossing.duplicate(true)
	willow["chests"]=[Pebble.RETURNED]
	check_route(willow,"landing kettle")
	willow.chests.append(Arrival.KETTLE)
	check_route(willow,"tide-letters")
	var cloud:=crossing.duplicate(true)
	cloud["discovered_regions"]=["Cloudgrove"]
	check_route(cloud,"seed-pod")
	cloud["chests"]=[Skyway.SKYWAY]
	check_route(cloud,"Regent Aurel")
	cloud["sky"]="tie"
	cloud.chests.append_array([Skyway.OWL,Seal.SEAL,Seal.WAYFINDER])
	check(Chain.lebellia_open(cloud),"test fixture has earned the capital handoff")
	check_route(cloud,"charter of open roads",true)
	cloud.sky="free"
	check_route(cloud,"charter of open roads",true)
	# No added flags, quest completion or forced restart for older city/below saves.
	check_route({"discovered_regions":["Lebellia"]},"Follow the road you have opened")
	check_route({"chests":["plains_waystation_lantern_seen"]},"Follow the road you have opened")
func _run()->void:
	var dir:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if dir.is_empty() or not DirAccess.dir_exists_absolute(dir):
		quit(2)
		return
	check_routes()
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
	g.hud.dialog_panel.hide()
	g.hud.close_menus()
	g.player.global_position=g.villager.global_position
	check(g.nearby_prompt().contains("Talk to Elder Wren"),"player receives Wren's actual interaction prompt")
	g.interact()
	check(SP.seen(f,"ch1_drawer") and SP.seen(f,"ch1_light"),"Wren's drawer and the light play in order")
	check(C1.drawer_choice(f)==2,"skipping the book saves the quiet answer")
	check(g.hud.dialog_name.text=="Elder Wren" and g.hud.dialog_label.text==C1.drawer_reply(f),"real Chapter I callback shows route-aware Wren text")
	check(g.hud.dialog_label.text.contains("Mina") and not g.hud.dialog_label.text.contains("Lebellia first"),"actual fresh character is not sent to the locked city")
	check(g.save_game() and g.load_game(),"drawer choice survives save and load")
	check(C1.drawer_choice(g.flags)==2 and g.flags.chests.count("wren_drawer_sit")==1,"legacy drawer key remains idempotent")
	g._talk_wren()
	check(g.hud.dialog_label.text.contains(C1.echo(g.flags)),"Wren still remembers the original quiet answer")
	# Simulate a pre-drawer city save: historical players could reach the city
	# before the new story gates were introduced. Test the loaded save and real
	# interaction rather than treating a fixture dictionary as playthrough QA.
	g.flags.chests.erase("wren_drawer_sit")
	g.flags.chests.erase(SP.key("ch1_drawer"))
	g.flags.chests.erase(SP.key("ch1_light"))
	var discovered:Array=g.flags.get("discovered_regions",[]).duplicate()
	if not "Lebellia" in discovered:
		discovered.append("Lebellia")
	g.flags["discovered_regions"]=discovered
	check(g.save_game() and g.load_game(),"older city-shaped save without a drawer record loads")
	check(Chain.past_lebellia(g.flags) and Chain.lebellia_open(g.flags),"older city visit still grants the capital route")
	g.hud.dialog_panel.hide()
	g.hud.close_menus()
	g.player.global_position=g.villager.global_position
	check(g.nearby_prompt().contains("Talk to Elder Wren"),"older save can interact with Wren")
	g.interact()
	check(g.hud.dialog_label.text==C1.drawer_reply(g.flags) and g.hud.dialog_label.text.contains("Follow the road you have opened"),"older city save hears the non-regressive drawer handoff")
	check(C1.drawer_choice(g.flags)==2 and g.flags.chests.count("wren_drawer_sit")==1 and Chain.lebellia_open(g.flags),"old save choice persists once without closing its route")
	print("CH1_FLOW checks=%d failures=%d"%[checks,failures])
	quit(1 if failures>0 else 0)
