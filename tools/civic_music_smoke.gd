extends SceneTree
const Main=preload("res://main.tscn")
const Commons=preload("res://scripts/town_commons.gd")
const Sound=preload("res://scripts/civic_soundscape.gd")
const Routes=preload("res://scripts/underroot/routes.gd")
const Lite=preload("res://scripts/lite.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("CIVIC_MUSIC_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var w=Main.instantiate();root.add_child(w);await process_frame
	var voice:=w.game.sfx.get_node("CivicSoundscape") as AudioStreamPlayer3D
	voice.set_process(false)
	for id in Commons.STAGES:
		var host:Node3D=w
		if id=="underroot":
			host=Routes.build("underroot_refuge",Lite.on());w.add_child(host)
		elif id!="chimecross":
			w.region_stream.ensure(id);host=w.region_stream.live[id].root
		await process_frame
		var group=host.find_child("TownCommons_"+id,true,false)
		check(group!=null,"commons "+id)
		if group==null:continue
		group.set_process(false);group.viewer=null
		check(group.actors.size()==(2 if Lite.on() else 4),"unchanged actor budget")
		var stage:Node3D=group.stage
		var instrument:Node3D=group.instrument
		check(instrument!=null and instrument.get_meta("civic_instrument")==Commons.STAGES[id][1],"regional model")
		check(instrument.find_children("*","MeshInstance3D",true,false).size()==1,"one mesh")
		check(instrument.find_children("*","CollisionObject3D",true,false).is_empty(),"no physics")
		group.tick(1.2,false)
		check(stage.get_meta("performance_active")==true and group.performer.get_meta("civic_activity")==1,"performance phase")
		check(absf(instrument.rotation.z)<=.0351,"bounded motion")
		voice.silence();voice.cooldown=0.0
		var count:int=voice.emitted
		voice.update_voice(stage.global_position,.25,true,.7,[stage])
		check(voice.emitted==count+1 and voice.active_source==stage,"sound selection")
		check(voice.stream is AudioStreamWAV and absf(voice.stream.get_length()-4.0)<.01,"four-second phrase")
		check(voice.cooldown==10.0,"performance cooldown")
		voice.update_voice(stage.global_position,.25,true,.7,[stage])
		check(voice.emitted==count+1,"no overlap")
		group.tick(9.0,false)
		voice.update_voice(stage.global_position,.25,true,.7,[stage])
		check(not stage.get_meta("performance_active") and voice.stream==null,"rest stops audio")
		group.tick(1.2,true)
		check(not stage.get_meta("performance_active") and instrument.rotation.z==0.0,"reduced motion")
		group.tick(1.2,false);voice.cooldown=0.0
		voice.update_voice(stage.global_position,.25,true,.7,[stage])
		voice.update_voice(stage.global_position,.25,false,.7,[stage])
		check(voice.stream==null,"mute pause combat gate")
		if id=="underroot":host.queue_free()
		elif id!="chimecross":w.region_stream._discard(id)
		await process_frame
		if id!="chimecross":check(not is_instance_valid(group),"eviction")
	check(voice.cache.size()==5 and voice.max_polyphony==1,"bounded pool")
	voice.silence();voice.cache.clear()
	w.queue_free();await process_frame
	print("CIVIC_MUSIC ",checks," checks; ",failures," failures; lite=",Lite.on())
	quit(0 if failures==0 else 1)
