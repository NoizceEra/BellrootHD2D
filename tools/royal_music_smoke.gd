extends SceneTree
const Audio=preload("res://scripts/sfx.gd")
const Rooms=preload("res://scripts/interiors.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("ROYAL_AUDIO_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	var s=Audio.new();root.add_child(s)
	var zones:Array=["Lebellia"]
	for id in Rooms.LIST:
		if Rooms.LIST[id].get("capital_local",false):zones.append(Rooms.LIST[id].name)
	check(zones.size()==12,"all capital locations")
	for zone in zones:
		s.set_region(zone);s._process(1.0);s._process(1.0)
		var expected:String="lebellia_royal" if zone=="Lebellia" else "lebellia_chamber"
		check(s.region_key==expected,"theme "+zone)
		var track:=s.music.stream as AudioStreamOggVorbis
		check(track!=null and track.loop and absf(track.get_length()-48.0)<.2 and track.resource_path.ends_with(expected+".ogg"),"48s loop "+zone)
		check(s.active_bed=="lebellia_royal" and s.settlement_ambience.stream!=null and s.settlement_ambience.stream.resource_path.ends_with("lebellia_royal_bed.ogg"),"soundscape "+zone)
		check(s.region_tracks.size()<=2,"cache")
		s.set_music(false)
		check(s.music.volume_db<=-79 and s.settlement_ambience.volume_db<=-79,"mute")
		s.set_music(true)
	s.set_region("Heartroot Walk");s._process(1.0);s._process(1.0)
	check(s.region_key=="lebellia" and s.active_bed=="lebellia","Crownlands region key preserved")
	check(s.music.stream.resource_path.ends_with("crownlands_pastoral.ogg") and s.settlement_ambience.stream.resource_path.ends_with("crownlands_air.ogg"),"Crownlands pastoral variation")
	s.set_region("Cloudgrove");s._process(1.0);s._process(1.0)
	check(s.region_key=="cloudgrove" and s.music.stream.resource_path.ends_with("cloudgrove_skyline.ogg"),"Cloudgrove skyline theme")
	check(s.settlement_ambience.stream.resource_path.ends_with("cloudgrove_celestial_bed.ogg"),"Cloudgrove celestial bed")

	for region in ["Chimecross","Willowmere"]:
		s.set_region(region);s._process(1.0);s._process(1.0)
		var key:String="village" if region=="Chimecross" else "willowmere"
		var expected:String="chimecross_home.ogg" if region=="Chimecross" else "willowmere_reeds.ogg"
		var track:=s.music.stream as AudioStreamOggVorbis
		check(s.region_key==key and track!=null and track.resource_path.ends_with(expected),"new theme "+region)
		check(track!=null and track.loop and absf(track.get_length()-48.0)<.2,"loop "+region)
		check(s.active_bed==key and s.settlement_ambience.stream!=null,"existing bed "+region)
		check(s.region_tracks.size()<=2,"bounded cache "+region)
	s.set_region("Lebellia");s._process(1.0);s._process(1.0)
	var previous:AudioStream=s.music.stream
	s.set_region("Lebellia");check(s.music.stream==previous and not s.fading_out,"no unnecessary restart")
	s.set_festival("festival_silkchorus");s._process(1.0);s._process(1.0)
	check(s.region_key=="festival_silkchorus","festival override")
	s.set_finale_music(true);s._process(1.0);s._process(1.0)
	check(s.region_key=="campaign_finale" and s.settlement_ambience.stream==null,"finale override")
	s.set_finale_music(false);s.set_festival("");s._process(1.0);s._process(1.0)
	check(s.region_key=="lebellia_royal" and s.active_bed=="lebellia_royal","restore")
	s.set_process(false)
	for player in s.players:player.stop();player.stream=null
	s.music.stop();s.music.stream=null
	s.steps.stop();s.steps.stream=null
	s.settlement_ambience.stop();s.settlement_ambience.stream=null
	s.region_tracks.clear();s.streams.clear()
	await process_frame
	s.queue_free();await process_frame;await process_frame
	print("ROYAL_MUSIC ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
