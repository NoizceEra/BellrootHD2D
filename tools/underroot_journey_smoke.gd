extends SceneTree
const Journey=preload("res://scripts/underroot/journey.gd")
const Charter=preload("res://scripts/underroot/charter.gd")
const Life=preload("res://scripts/underroot/refuge_life.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func fixture()->Dictionary:
	return {"quests":{"m24_lantern":{"n":1,"done":true}},"testimonies":["lebellia_charter","lebellia_council","lebellia_records"],Charter.KEY:{"schema":Charter.SCHEMA,"accepted":true}}
func _run()->void:
	var rejected:=Journey.new()
	root.add_child(rejected)
	check("no charter denied",not rejected.start({}))
	rejected.queue_free()
	for lite in [false,true]:
		var s:=Journey.new()
		root.add_child(s)
		var flags:=fixture()
		var before:=flags.duplicate(true)
		check("accepted charter starts",s.start(flags,lite))
		check("double start denied",not s.start(flags,lite))
		check("source unchanged",flags==before)
		check("audio stream",s.sound.stream!=null and s.sound.stream.loop)
		var cached:=ResourceLoader.load("res://art/underroot/quiet_roots.ogg") as AudioStreamOggVorbis
		check("audio shared unmutated",cached!=null and not cached.loop)
		s.set_muted(true)
		check("audio mute",s.muted and s.sound.volume_db<=-80.0)
		s.set_muted(false)
		check("audio unmute",not s.muted and s.sound.volume_db==-8.0)
		await physics_frame
		await physics_frame
		check("remote denied",not s.travel("landing","refuge",s.revision))
		check("skip denied",not s.travel("landing","lumenwater",s.revision))
		check("unknown denied",not s.travel("landing","unknown",s.revision))
		for i in 72:
			s.walk(Vector2.RIGHT,.1)
		check("walk reaches east gate",s.actor.position.distance_to(Journey.EAST)<1.5)
		check("stale denied",not s.travel("landing","refuge",s.revision-1))
		check("wrong source denied",not s.travel("refuge","landing",s.revision))
		check("refuge arrival",s.travel("landing","refuge",s.revision) and s.actor.position==Journey.WEST)
		await physics_frame
		await physics_frame
		check("remote resident denied",s.talk().is_empty())
		for id in Life.PEOPLE:
			s.actor.position=Life.position_for(id,0)+Vector3.UP*.65
			check("resident "+id,not s.talk().is_empty())
		check("shift updates",s.change_shift() and s.shift==1)
		await physics_frame
		await physics_frame
		for id in Life.PEOPLE:
			s.actor.position=Life.position_for(id,1)+Vector3.UP*.65
			check("night resident "+id,not s.talk().is_empty())
		for i in 25:
			s.actor.position=Journey.EAST
			check("trail travel",s.travel("refuge","lumenwater",s.revision) and s.actor.position==Journey.WEST)
			await physics_frame
			check("trail collision floor",not s.world.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Journey.WEST+Vector3.UP,Journey.WEST-Vector3.UP)).is_empty())
			check("return refuge",s.travel("lumenwater","refuge",s.revision) and s.actor.position==Journey.EAST)
			s.actor.position=Journey.WEST
			check("return landing",s.travel("refuge","landing",s.revision) and s.actor.position==Journey.EAST)
			s.actor.position=Journey.EAST
			check("return refuge again",s.travel("landing","refuge",s.revision) and s.actor.position==Journey.WEST)
			check("single active world and audio",s.get_child_count()==3)
		s.actor.position=Journey.EAST
		check("trail survey entry",s.travel("refuge","lumenwater",s.revision))
		check("remote marker denied",s.inspect_marker().is_empty())
		for id in Journey.MARKERS:
			s.actor.position=Journey.MARKERS[id]
			check("marker "+id,s.inspect_marker()==Journey.NOTES[id])
			check("repeat marker "+id,s.inspect_marker()==Journey.NOTES[id])
		check("three unique field notes",s.field_notes.size()==3)
		check("bounded dressed meshes",s.world.find_children("*","MeshInstance3D",true,false).size()<=230)
		check("three discoveries, no repeats",s.journal.size()==3)
		check("flags still unchanged",flags==before)
		s.close_preview()
		check("audio released",s.sound.stream==null and not s.active)
		s.queue_free()
		await process_frame
		await physics_frame
	print("UNDERROOT_JOURNEY: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
