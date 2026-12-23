extends SceneTree
## Run with the proof-run QA gates or the charter preview stays shut and
## guidance checks cascade-fail (Wave 50's misleading 15/23). Wave 54:
## the fixture seeds lebellia_intro_seen — the capital arrival film
## otherwise opens on the gate frame and input-locks every testimony
## interact (the real 15/23 cause; film covered by capital_civic_smoke).
## BELLROOT_QA_SAVE_ROOT=$(mktemp -d) godot --headless --path . \
##   --script res://tools/campaign_guidance_smoke.gd -- \
##   --qa-underroot-charter --qa-underroot-routes --qa-great-plains
const Main=preload("res://main.tscn")
const Guide=preload("res://scripts/underroot/campaign_guidance.gd")
const L=preload("res://scripts/lebellia.gd")
const Data=preload("res://scripts/data.gd")
const P=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const C=preload("res://scripts/underroot/campaign_completion.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	for arg in ["--qa-underroot-charter","--qa-underroot-routes","--qa-great-plains"]:
		if arg not in OS.get_cmdline_user_args():
			push_error("campaign_guidance_smoke needs proof-run QA args, missing "+arg)
			quit(2);return
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	var g:Node=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	g.new_game("bow")
	g.started=true
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	check(g.player.level==1 and g.quest_info()[0]=="The Stopped Wheel","fresh campaign objective")
	check(Guide.goal(g.flags,L.GATE).is_empty(),"no premature handoff")
	# Prior campaign completion fixture only. Actual city travel and testimony UI below.
	g.flags.chests.append("underroot_test_road_open") # Chapters II-III gates: story_chain_smoke
	g.flags.talked=true
	g.flags["lebellia_intro_seen"]=true
	g.flags.kills=4
	g.flags.rain_bell=true
	g.flags.sluices=["south","north"]
	g.flags.done=true
	g.flags.warden=true
	g.flags.chorus=true
	g.flags.bells_restored.assign(Data.GUARDIANS.keys())
	g.flags.quests["m24_watch"]={"n":3,"done":true}
	check(g.quest_info()[0]=="A Crossing That Holds","M24 remains primary until finished")
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	check(g.quest_info()[2]==L.GATE,"next objective leads to capital")
	g.dungeon._move(L.GATE)
	g.interact()
	await process_frame
	check(L.holds(g.player.global_position),"real gate interaction")
	for id in ["guide","crown","archive"]:
		var at:=Guide.npc_at(id)
		# In-city local objectives outrank the tracker (Wave 50 order), so
		# assert the guidance goal itself, not quest_info, inside Lebellia.
		check(Guide.goal(g.flags,at)[2]==at,"next testimony "+id)
		# Earned-chain visit pattern: close menus, hide dialog, move, interact.
		g.hud.close_menus()
		g.hud.dialog_panel.hide()
		g.dungeon._move(at)
		g.interact()
		check(g.hud.windows.mode=="lebellia" and L.Story.VOICES[id] in g.flags.testimonies,"real testimony "+id)
		g.hud.close_menus()
	check(Guide.goal(g.flags,Guide.npc_at("watch"))[2]==Guide.npc_at("watch"),"charter handoff")
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Guide.npc_at("watch"))
	g.interact()
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	var button:Button=null
	for b in g.hud.windows.find_children("*","Button",true,false):
		if b.text=="Accept survey charter":button=b;break
	check(is_instance_valid(button) and not button.disabled,"charter control available")
	if is_instance_valid(button) and not button.disabled:button.pressed.emit()
	check(g.underroot_route_allowed(),"actual charter acceptance")
	g.hud.close_menus()
	check(g.save_game() and g.load_game(),"reload charter")
	check(g.quest_info()[2]==L.GATE,"reload route back to city")
	g.dungeon._move(Guide.npc_at("watch"))
	check(Guide.goal(g.flags,g.player.global_position)[2]==Guide.npc_at("watch"),"resume guidance")
	# Completion-state contract: legitimate ordered records, not a playthrough.
	g.flags.underroot_unaa={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
	g.flags.underroot_act={"schema":1,"stage":4,"choice":"share"}
	g.flags[P.KEY]={"schema":1,"records":["fox_scout"]}
	check(P.first_contact(g.flags) and not C.complete(g.flags),"first contact is not completion")
	g.flags[P.KEY]={"schema":1,"records":P.ORDER.duplicate()}
	g.flags[W.KEY]={"schema":1,"records":W.ORDER.duplicate()}
	check(C.complete(g.flags),"final chapter fixture valid")
	check(Guide.goal(g.flags,L.RETURN)[0].contains("Complete"),"persistent completion objective")
	check(g.save_game() and g.load_game() and C.complete(g.flags),"completion persists")
	check(g.quest_info()[0].contains("Complete"),"loaded campaign complete")
	g.hud.windows.open("journal","",3)
	await process_frame
	var completion_visible:=false
	for label in g.hud.windows.find_children("*","Label",true,false):
		if label.text.contains("WORLD TREE SAGA") and label.text.contains("COMPLETE"):completion_visible=true
	check(completion_visible,"actual journal completion heading")
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("CAMPAIGN_GUIDANCE %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
