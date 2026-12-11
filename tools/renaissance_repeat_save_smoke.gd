extends SceneTree
const Main=preload("res://main.tscn")
const Store=preload("res://scripts/save_store.gd")
func _initialize()->void:call_deferred("_run")
func check(ok:bool,why:String)->bool:
	if not ok:
		push_error("RENAISSANCE_REPEAT_SAVE_FAIL: "+why)
		quit(1)
	return ok
func checkpoint(game:Node)->Dictionary:
	game.hud.set_paused(true)
	for b in game.hud.pause_menu.find_children("*","Button",true,false):
		if b.text=="Save game":
			b.pressed.emit()
			if game.hud.toast_label.text!="Game saved":return {}
			return Store.read(game.save_path)
	return {}
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not check(not scratch.is_empty() and DirAccess.dir_exists_absolute(scratch),"isolated saves"):return
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	var game:Node=main.game
	game.save_path=scratch.path_join("repeat_save.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.close_menus()
	await process_frame
	await process_frame
	if game.world.arrival.locked():game.world.arrival.finish()
	game.flags["chimecross_intro_seen"]=true
	game.world.arrival.story_available=false
	var first:=checkpoint(game)
	if not check(not first.is_empty(),"first pause Save"):return
	game.hud.open_menu("skills")
	await process_frame
	game.hud.skill_panel.open(2)
	await process_frame
	game.hud.escape()
	if not check(not game.input_locked(),"world restored after Hero"):return
	game.player.global_position+=Vector3(1.25,0,0)
	var expected:=Vector2(game.player.global_position.x,game.player.global_position.z)
	var second:=checkpoint(game)
	if not check(not second.is_empty() and Vector2(second.pos[0],second.pos[1]).distance_to(expected)<.01 and first.pos!=second.pos,"second save with new position"):return
	var backup:=Store.read(game.save_path+".bak")
	if not check(not backup.is_empty() and backup.pos==first.pos,"previous checkpoint retained"):return
	game.player.global_position+=Vector3(4,0,0)
	if not check(game.load_game() and Vector2(game.player.global_position.x,game.player.global_position.z).distance_to(expected)<.01,"Continue restores second position"):return
	print("RENAISSANCE_REPEAT_SAVE_PASS: actual pause save, Skills/Hero transitions, changed position, backup and reload")
	main.queue_free()
	await process_frame
	quit(0)
