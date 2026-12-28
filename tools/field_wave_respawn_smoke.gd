extends SceneTree
## Controlled engine regression, not earned-game certification: exercise actual
## authored field-wave spawn, real damage/death signal and 25s timer directly.
const Main=preload("res://main.tscn")
const Legwork=preload("res://scripts/chapter_legwork.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1;print(("PASS " if ok else "FAIL ")+label)
	if not ok:failures+=1
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or not DirAccess.get_files_at(folder).is_empty():quit(2);return
	var main:=Main.instantiate();root.add_child(main);await process_frame
	var g:Node=main.game
	g.save_path=folder.path_join("field-respawn-fixture.json")
	g.new_game("bellstaff");g.started=true
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false;g.hud.close_menus()
	check(Legwork._send_wave(g,"orchard") and Legwork.foes_left()==2,"actual authored orchard spawn two living fields")
	var field:Node=Legwork._foes[0]
	var generic:Node=g._spawn("imp",Vector3(30,0,-26),1)
	var id:int=field.get_instance_id();var normal_id:int=generic.get_instance_id()
	check(field.has_meta("field_wave") and not generic.has_meta("field_wave"),"distinct actual spawned identities and field marker")
	# Fixture damage intentionally isolates the death/respawn timer; the earned
	# campaign runner never uses this shortcut and must kill each wave normally.
	field.take_damage(field.max_hp*100.0,"none",g.player)
	generic.take_damage(generic.max_hp*100.0,"none",g.player)
	check(not field.alive and not generic.alive and Legwork.foes_left()==1,"actual death signals quiet field once; ordinary dead")
	check(field.respawn==25.0 and generic.respawn==25.0,"existing generic 25s death timer assigned")
	var level:int=g.player.level;var xp:int=g.player.xp;var coins:int=g.flags.coins
	field._physics_process(26.0);generic._physics_process(26.0)
	check(field.get_instance_id()==id and not field.alive and Legwork.foes_left()==1,"same real field identity stays defeated after timer")
	check(generic.get_instance_id()==normal_id and generic.alive and generic.hp==generic.max_hp,"same ordinary identity respawns at full health as authored")
	check(g.player.level==level and g.player.xp==xp and g.flags.coins==coins,"timer does not award new rewards")
	Legwork.clear(g)
	check(Legwork.foes_left()==0,"normal authored clear owns wave lifetime")
	main.process_mode=Node.PROCESS_MODE_DISABLED;g.sfx.music_on=false;g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
	await create_timer(.25).timeout;main.queue_free();await process_frame
	print("FIELD_WAVE_RESPAWN_RESULT ",checks," checks, ",failures," failures")
	quit(0 if failures==0 else 1)