extends SceneTree
const Audio=preload("res://scripts/sfx.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("UI_TOUCH_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var s:=Audio.new();root.add_child(s)
	var keys:Dictionary={"ui":"press","ui_page":"page","ui_confirm":"confirm","ui_interact":"interact","deny":"deny"}
	var unique:Dictionary={}
	for cue in keys:
		var stream:=s.streams[cue] as AudioStreamWAV
		check(stream!=null and stream.resource_path.ends_with("/"+keys[cue]+".wav"),"import "+cue)
		check(stream!=null and stream.get_length()>=.1 and stream.get_length()<=.26 and not stream.stereo,"short mono "+cue)
		check(stream.loop_mode==AudioStreamWAV.LOOP_DISABLED,"one-shot "+cue)
		unique[stream.resource_path]=true
		var index:int=s.next
		s.play(cue)
		check(s.players[index].stream==stream and s.next==posmod(index+1,s.players.size()),"play "+cue)
		check(s.players[index].pitch_scale>=.985 and s.players[index].pitch_scale<=1.015,"gentle pitch variation")
	check(unique.size()==5,"distinct sounds")
	s.ui_enabled=false
	for cue in ["ui","ui_page","ui_confirm","ui_interact"]:
		var index:int=s.next;s.play(cue);check(s.next==index,"UI toggle "+cue)
	s.ui_enabled=true;s.set_volume(0.0)
	var index:int=s.next;s.play("ui");check(s.players[index].volume_db<=-79.0,"master mute")
	s.set_volume(.7);s.set_music(false)
	index=s.next;s.play("ui");check(s.players[index].volume_db>-10.0 and s.music.volume_db<=-79.0,"music separate from UI")
	check(s.streams.has("cast") and s.streams.has("strike") and s.streams.has("bell"),"gameplay cues preserved")
	for player in s.players:player.stop();player.stream=null
	s.music.stop();s.music.stream=null;s.steps.stop();s.steps.stream=null
	s.settlement_ambience.stop();s.settlement_ambience.stream=null
	s.region_tracks.clear();s.streams.clear();s.queue_free();await process_frame
	print("UI_TOUCH ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
