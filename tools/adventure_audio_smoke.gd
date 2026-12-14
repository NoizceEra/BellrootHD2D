extends SceneTree
const Audio=preload("res://scripts/sfx.gd")
const VFX=preload("res://scripts/calling_vfx.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("ADVENTURE_AUDIO_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var s:=Audio.new();root.add_child(s)
	var unique:Dictionary={}
	for cue in Audio.ADVENTURE_CUES:
		var sample:=s.streams[cue] as AudioStreamWAV
		check(sample!=null and sample.resource_path.ends_with("/"+cue+".wav"),"authored "+cue)
		if sample==null:continue
		check(sample.get_length()>=.1 and sample.get_length()<=.47 and not sample.stereo and sample.loop_mode==AudioStreamWAV.LOOP_DISABLED,"one shot "+cue)
		unique[sample.resource_path]=true
		var index:int=s.next
		if cue=="loot":s.last_loot_ms=-1000
		s.play(cue)
		check(s.players[index].stream==sample and s.next==posmod(index+1,s.players.size()),"dispatch "+cue)
	for zone in {"Chimecross":"grass","Windgrass Reach":"grass","The Drowsy Lily":"wood","The Hearthroot Inn":"wood","Lebellia":"stone","Cloudgrove":"stone","Brass Archive":"stone","Hollow Belfry":"stone","Willowmere":"water","Lumenwater Trail":"water"}:
		var surface:String={"Chimecross":"grass","Windgrass Reach":"grass","The Drowsy Lily":"wood","The Hearthroot Inn":"wood","Lebellia":"stone","Cloudgrove":"stone","Brass Archive":"stone","Hollow Belfry":"stone","Willowmere":"water","Lumenwater Trail":"water"}[zone]
		check(Audio.step_surface(zone)==surface,"surface "+zone)
		s.footstep(zone)
		check(s.steps.stream.resource_path.ends_with("step_"+surface+".wav"),"surface cue "+zone)
		unique[s.steps.stream.resource_path]=true
	check(unique.size()==28,"distinct assets")
	s.last_loot_ms=-1000;s.play("loot")
	var index:int=s.next;s.play("loot")
	check(s.next==index,"loot rate limit")
	s.ui_enabled=false
	for cue in ["ui_craft","ui_equip","ui_salvage"]:
		s.play(cue);check(s.next==index,"UI preference "+cue)
	s.play("hit");check(s.next!=index,"combat independent")
	s.set_volume(0.0)
	index=s.next;s.play("hit");s.footstep("Chimecross")
	check(s.players[index].volume_db<=-79.0 and s.steps.volume_db<=-79.0,"master mute")
	for cls in ["bellstaff","bow","blades","hammer","windhook"]:
		for element in ["ice","lightning","earth","wind","steel","light","root"]:
			for kind in ["strike","blast","heal","shield","resonance","dash"]:
				check(s.streams.has(VFX.cast_sound(cls,element,kind)),"cast identifier retained")
				check(s.streams.has(VFX.impact_sound(element,kind)),"impact identifier retained")
	for player in s.players:player.stop();player.stream=null
	for player in [s.music,s.steps,s.settlement_ambience]:player.stop();player.stream=null
	s.region_tracks.clear();s.streams.clear();s.queue_free();await process_frame
	print("ADVENTURE_AUDIO ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
