extends SceneTree
const Main:=preload("res://main.tscn")
const LW:=preload("res://scripts/living_world.gd")
const Lite:=preload("res://scripts/lite.gd")
var failures:=0
var checks:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1
	print("PASS " if ok else "FAIL ",msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or not DirAccess.dir_exists_absolute(qa):
		quit(2)
		return
	Lite.cached=1
	var world:=Main.instantiate()
	root.add_child(world)
	await process_frame
	var game:Node=world.game
	game.save_path=qa.path_join("lw03-scene.json")
	game.new_game("hammer")
	game.started=true
	game.hud.close_menus()
	if game.world.arrival.locked():game.world.arrival.finish()
	game.flags.inspected_sites.append("orchard_marker")
	var anchor:=LW.secret_anchor("garden_bell")
	game.player.global_position=anchor+Vector3(8,0,0)
	check(not game.secret_available("garden_bell"),"Remote answer denied")
	game.player.global_position=anchor
	check(game.secret_available("garden_bell"),"At inspected landmark")
	var prior:Dictionary=game.flags.duplicate(true)
	var path:String=game.save_path
	var blocker:=FileAccess.open(qa.path_join("lw03-blocker"),FileAccess.WRITE)
	blocker.store_string("not a directory")
	blocker.close()
	game.save_path=qa.path_join("lw03-blocker/save.json")
	check(not game.answer_secret("garden_bell","rest") and game.flags==prior,"Failed save rolls discovery back")
	game.save_path=path
	game.hud.windows.open("journal","",5)
	var answer:Button=null
	for child in game.hud.windows.body.find_children("*","Button",true,false):
		if child.text=="A season of rest":answer=child
	check(answer!=null and not answer.disabled,"Journal has usable riddle answer")
	if answer!=null and not answer.disabled:answer.pressed.emit()
	check(LW.secret_solved(game.flags,"garden_bell"),"Journal button records correct answer")
	check(game.save_game() and game.load_game() and LW.secret_solved(game.flags,"garden_bell"),"Discovery reloads")
	game.hud.windows.close()
	var presence:Node=game.shared_presence
	presence.joined_map=presence._map_id()
	presence.connected=true
	presence.server_input_mode=true
	presence.awaiting_character=false
	presence.chorling_authority=true
	presence.chorling_forms_enabled=true
	var local_before:Dictionary=game.flags.duplicate(true)
	var state:Dictionary={"ready":true,"scope":"verified_character","active":"mossbell","roster":[{"id":"mossbell","name":"Mossmend","owned":true,"mastery":2,"effect":"mend","cost":12,"cooldown_ms":10000,"awakening_preview":{"name":"Bloomkeeper","available":true,"selected":true}}]}
	presence._shared_chorling_state(state)
	check(presence.shared_chorling_awakened("mossbell") and not presence.shared_chorling_awakened("lilychime"),"Verified selected form projects only active entitlement")
	game.hud.windows.open("companions")
	var revert:Button=null
	for child in game.hud.windows.body.find_children("*","Button",true,false):
		if child.text=="Return to classic":revert=child
	check(revert!=null and not revert.disabled,"Shared form has reversible selection UI")
	presence.chorling_forms_enabled=false
	game.hud.windows.redraw()
	check(not presence.shared_chorling_awakened("mossbell"),"Legacy feature flag disables cosmetic form")
	check(game.flags==local_before,"Shared state never changes local save")
	presence._clear()
	game.hud.windows.close()
	print("LW03_SCENE_SMOKE checks=",checks," failures=",failures)
	world.queue_free()
	await process_frame
	quit(1 if failures else 0)
