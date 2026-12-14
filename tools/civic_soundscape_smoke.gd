extends SceneTree
const Sound=preload("res://scripts/civic_soundscape.gd")
const Main=preload("res://main.tscn")
const Lite=preload("res://scripts/lite.gd")
const Routes=preload("res://scripts/underroot/routes.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("CIVIC_SOUND_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var w=Main.instantiate();root.add_child(w)
	await process_frame
	var voice:=w.game.sfx.get_node_or_null("CivicSoundscape") as AudioStreamPlayer3D
	check(voice!=null,"one pooled voice")
	if voice==null:quit(1);return
	voice.set_process(false)
	var total:=0
	for id in ["chimecross","lebellia","cloudgrove","willowmere","underroot"]:
		var host:Node3D=w
		if id=="underroot":
			host=Routes.build("underroot_refuge",Lite.on());w.add_child(host)
		elif id!="chimecross":
			w.region_stream.ensure(id)
			host=w.region_stream.live[id].root
		await process_frame
		var life=host.find_child("TownDailyLife_"+id,true,false)
		check(life!=null,"work group "+id)
		if life==null:continue
		life.set_process(false);life.viewer=null
		var sources:Array=[]
		for child in life.get_children():
			if child.is_in_group("civic_sound_source"):sources.append(child)
		check(sources.size()==(2 if Lite.on() else 3),"budget "+id)
		total+=sources.size()
		for source in sources:
			var worker:=source.get_node("Worker") as Sprite3D
			worker.set_meta("civic_activity",1)
			voice.silence();voice.cooldown=0.0
			var pos:Vector3=source.global_position
			check(Sound.choose(pos,sources)==source,"nearest "+id)
			var count:int=voice.emitted
			voice.update_voice(pos,.25,true,.7,sources)
			check(voice.emitted==count+1 and voice.active_source==source,"play "+id)
			check(voice.stream is AudioStreamWAV and absf(voice.stream.get_length()-1.25)<.01,"imported mono cue")
			check(voice.global_position.distance_to(pos+Vector3(-.42,.65,0))<.001,"spatial origin")
			voice.update_voice(pos,.25,true,.7,sources)
			check(voice.emitted==count+1,"cooldown")
			voice.update_voice(pos,.25,false,.7,sources)
			check(voice.stream==null and voice.active_source==null,"pause/mute/combat gate")
			voice.cooldown=0.0
			voice.update_voice(pos,.25,true,0.0,sources)
			check(voice.emitted==count+1,"zero volume")
			worker.set_meta("civic_activity",3)
			check(Sound.choose(pos,[source])==null,"resting worker silent")
			worker.set_meta("civic_activity",1)
			voice.update_voice(pos,.25,true,.7,[source])
			voice.update_voice(pos+Vector3(20,0,0),.25,true,.7,[source])
			check(voice.stream==null and voice.active_source==null,"distance stop")
		voice.silence()
		if id=="underroot":host.queue_free()
		elif id!="chimecross":w.region_stream._discard(id)
		await process_frame
		if id!="chimecross":check(not is_instance_valid(life),"stream eviction")
	check(total==(10 if Lite.on() else 15),"all five regions")
	check(voice.cache.size()<=6 and voice.max_polyphony==1,"bounded resources")
	print("CIVIC_SOUNDS ",total," sources; ",checks," checks; ",failures," failures; lite=",Lite.on())
	voice.silence();voice.cache.clear()
	w.queue_free();await process_frame
	quit(0 if failures==0 else 1)
