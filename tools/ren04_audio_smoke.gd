extends SceneTree
const Audio := preload("res://scripts/sfx.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var s := Audio.new()
	root.add_child(s)
	var ok: bool = Audio.theme_for("Reedmarsh") == "wetland" and Audio.theme_for("Cloudgrove") == "cloudgrove" and Audio.theme_for("Cinder Forge") == "depths"
	for zone in ["Reedmarsh","Cloudgrove","Willowmere","Lebellia","Cinder Forge","Chimecross"]:
		s.set_region(zone)
		s._process(1.0)
		s._process(1.0)
		ok = ok and s.region_key == Audio.theme_for(zone) and s.region_tracks.size() <= 2
		var stream:AudioStream=s.music.stream
		ok = ok and ((stream is AudioStreamWAV and stream.loop_mode == AudioStreamWAV.LOOP_FORWARD) or (stream is AudioStreamOggVorbis and stream.loop and stream.get_length()>40.0)) and s.fade == 1.0
		s.footstep(zone)
		ok = ok and s.steps.stream != null
	s.set_music(false)
	ok = ok and s.music.volume_db < -70.0
	print("REN04_AUDIO_PASS" if ok else "REN04_AUDIO_FAIL")
	for player in s.players:
		player.stop()
		player.stream = null
	s.music.stop()
	s.music.stream = null
	s.steps.stop()
	s.steps.stream = null
	s.region_tracks.clear()
	s.streams.clear()
	await process_frame
	s.queue_free()
	await process_frame
	quit(0 if ok else 1)
