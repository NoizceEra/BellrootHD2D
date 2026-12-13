extends SceneTree
const S=preload("res://scripts/sfx.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:call_deferred("run")
func run()->void:
	var s=S.new()
	root.add_child(s)
	for zone in ["Chimecross","Lebellia","Willowmere","Cloudgrove","Rootside Refuge"]:
		s.set_region(zone)
		s._process(1.0)
		s._process(1.0)
		var track:=s.settlement_ambience.stream as AudioStreamOggVorbis
		check(track!=null,"audio stream "+zone)
		if track!=null:
			check(track.loop,"loop enabled")
			check(absf(track.get_length()-48.0)<.2,"duration")
		check(s.settlement_ambience.volume_db<s.music.volume_db,"overlay quieter")
		s.set_music(false)
		check(s.settlement_ambience.volume_db<=-79.0,"music mute also mutes bed")
		s.set_music(true)
	s.set_volume(0.0)
	check(s.settlement_ambience.volume_db<=-79.0,"volume zero")
	s.set_volume(.7)
	s.set_finale_music(true)
	s._process(1.0)
	check(s.settlement_ambience.stream==null,"finale clears environmental bed")
	s.set_finale_music(false)
	s._process(1.0)
	check(s.settlement_ambience.stream!=null,"restore regional bed")
	s.set_region("Chimecross")
	s._process(1.0)
	check(s.active_bed=="village" and s.settlement_ambience.stream!=null,"Chimecross bed")
	s.set_region("Orchard Boughs")
	check(s.active_bed=="orchard" and s.settlement_ambience.stream!=null,"same-theme exit selects orchard bed")
	s.set_region("Chimecross")
	check(s.active_bed=="village","same-theme reentry restores bed")
	var previous:AudioStream=s.settlement_ambience.stream
	s.set_region("Chimecross")
	check(s.settlement_ambience.stream==previous,"no restart on repeated zone")
	# Rapid reversal while the old theme is still playing.
	s.set_region("Cloudgrove")
	s.set_region("Chimecross")
	check(s.active_bed=="village" and not s.fading_out,"cancelled transition")

	s.set_process(false)
	s.music.stop()
	s.music.stream=null
	s.steps.stop()
	s.steps.stream=null
	s.settlement_ambience.stop()
	s.settlement_ambience.stream=null
	for player in s.players:
		player.stop()
		player.stream=null
	s.streams.clear()
	s.region_tracks.clear()
	await process_frame
	s.queue_free()
	await process_frame
	await process_frame
	print("SETTLEMENT_AUDIO ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
