extends SceneTree
const Motion:=preload("res://scripts/world_motion_sync.gd")
const Visual:=preload("res://scripts/online_visual.gd")
const Look:=preload("res://scripts/look.gd")
var failures:=0
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,message:String)->void:
	if not ok:
		failures+=1
		push_error("PERF_FAIL "+message)
	else:
		print("PASS "+message)
func _run()->void:
	var m:=Motion.new()
	check(m.should_send(0.0,Vector2.RIGHT),"initial direction immediate")
	m.sent(1,1000,Vector2(1,2),Vector2.RIGHT)
	check(not m.should_send(0.05,Vector2.LEFT) and m.should_send(0.08,Vector2.LEFT),"bounded fast direction change")
	check(m.acknowledge(1,1100,Vector2(1.05,2),Vector2(1.4,2),true) and m.step(0.1)==Vector2.ZERO,"late acknowledgement does not pull moving player backward")
	check(m.rtt_ms==100.0,"input acknowledgement latency measured")
	check(not m.acknowledge(0,1110,Vector2.ZERO,Vector2.ZERO,false),"out of order acknowledgement rejected")
	m.sent(2,1200,Vector2(2,2),Vector2.RIGHT)
	m.acknowledge(2,1300,Vector2(1,2),Vector2(2.4,2),true)
	var first:=m.step(0.1)
	var residual:=m.correction
	m.acknowledge(2,1350,Vector2(1,2),Vector2(2.4,2),true)
	check(first.x<0 and absf(first.x)<1.0 and m.correction==residual,"one bounded correction, duplicate ACK not reapplied")
	m.acknowledge(2,1400,Vector2(1,2),Vector2(1.8,2),false)
	check(m.step(0.1).x<0,"idle authoritative convergence")
	m.reset()
	for i in range(40):
		m.sent(i,1000+i,Vector2.ZERO,Vector2.ZERO)
	check(m.history.size()==32 and not m.history.has(0),"bounded history")
	m.reset()
	m.sent(1,0,Vector2.ZERO,Vector2.ZERO)
	check(not m.should_send(0.2,Vector2.ZERO) and m.should_send(0.31,Vector2.ZERO),"idle traffic reduced")
	Visual.reset_remote_cache()
	var actors:Array=[]
	var outfits:=["robe0","robe1","robe2","leather0","leather1","leather2","plate0","plate1","plate2","sky_robe","sky_ranger","sky_dancer","sky_rider","sky_plate"]
	var hats:=["none","hood","wizard","helm"]
	var t:=Time.get_ticks_usec()
	for i in range(30):
		var actor:=Visual.new()
		actor.presence_only=true
		var appearance:="look:%s.%s.staff0" % [outfits[i%outfits.size()],hats[int(i/outfits.size())]]
		actor.configure("Frog%d"%i,"bellstaff",false,appearance)
		root.add_child(actor)
		actor.set_process(false)
		actor.apply_snapshot({"x":float(i),"z":0.0})
		actors.append(actor)
	check(Visual.total_compositions<=1,"30 remote joins limited to one cold composition per frame")
	check(actors.all(func(a):return a.sprite.texture!=null),"all joining avatars have immediate atlas fallback")
	print("PERF_JOIN_MS ",float(Time.get_ticks_usec()-t)/1000.0)
	for frame in range(35):
		await process_frame
		for a in actors:
			a._show_frame(0,0)
	check(actors.all(func(a):return a.shown_look==a.look_id and not a.pending_visual),"all unique looks eventually resolve")
	check(Visual.remote_frames.size()<=Visual.REMOTE_FRAME_CAP,"bounded isolated remote frame cache")
	var before:=Visual.total_compositions
	for a in actors:
		a._show_frame(0,0)
	check(before==Visual.total_compositions,"cached animation frame is reused")
	var enemy:=Visual.new()
	enemy.configure("Guardian","golem",true)
	root.add_child(enemy)
	enemy.apply_snapshot({"x":1.0,"z":1.0,"hp":50,"max_hp":180})
	check(enemy.plate.text.contains("50/180"),"enemy health label updates")
	enemy.apply_snapshot({"x":2.0,"z":1.0})
	check(enemy.plate.text.contains("50/180"),"movement retains health label")
	for actor in actors:
		actor.queue_free()
	enemy.queue_free()
	await process_frame
	print("POST_M35_PERFORMANCE_SMOKE_", "PASS" if failures==0 else "FAIL", " failures=",failures)
	quit(0 if failures==0 else 1)
