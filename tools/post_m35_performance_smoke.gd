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
	check(not m.should_send(0.05,Vector2.LEFT) and m.should_send(0.04,Vector2.LEFT),"bounded fast direction change")
	m.record(1050,Vector2(1.2,2))
	m.record(1100,Vector2(1.4,2))
	check(m.acknowledge(1,1170,Vector2(1.2,2),Vector2(1.68,2),true,50) and m.step(0.1)==Vector2.ZERO,"aged acknowledgement compares corresponding trajectory")
	check(m.rtt_ms==120.0,"RTT excludes server input age")
	check(not m.acknowledge(0,1180,Vector2.ZERO,Vector2.ZERO,false),"out of order acknowledgement rejected")
	m.sent(2,1200,Vector2(1.8,2),Vector2.RIGHT)
	m.record(1250,Vector2(2,2))
	m.acknowledge(2,1370,Vector2(1,2),Vector2(2.48,2),true,50)
	var first:=m.step(0.1)
	m.commit(first,first)
	var residual:=m.correction
	m.acknowledge(2,1380,Vector2(1,2),Vector2(2.32,2),true,50)
	check(first.x<0 and absf(first.x)<=0.201 and m.correction==residual,"bounded correction, duplicate ACK not reapplied")
	m.commit(m.step(.1),Vector2.ZERO)
	check(m.correction==Vector2.ZERO,"blocked correction never pushes through native collider")
	m.reset()
	for i in range(40):
		m.sent(i,1000+i,Vector2.ZERO,Vector2.ZERO)
	check(m.history.size()==32 and not m.history.has(0),"bounded history")
	m.reset()
	m.sent(1,0,Vector2.ZERO,Vector2.ZERO)
	check(not m.should_send(0.2,Vector2.ZERO) and m.should_send(0.31,Vector2.ZERO),"idle traffic reduced")
	# Actual GDScript prediction under asymmetric latency. Delayed packets
	# represent the server trajectory at send time + age, not current time.
	for rtt in [40,120,240,400]:
		m.reset()
		var pos:=Vector2.ZERO
		var max_step:=0.0
		var packets:Array[Dictionary]=[]
		var seq:=0
		for tick in range(401):
			var now:=1000+tick*10
			var direction:=Vector2.RIGHT if tick<160 else (Vector2.DOWN if tick<300 else Vector2.ZERO)
			pos+=direction*.04
			m.record(now,pos)
			if m.should_send(.01,direction):
				seq+=1
				m.sent(seq,now,pos,direction)
				packets.append({"arrival":now+rtt+30,"seq":seq,"at":now,"age":30})
			for packet in packets.duplicate():
				if int(packet.arrival)<=now:
					var t:=int(packet.at)+30
					var elapsed_ticks:=float(t-1000)/10.0+1.0
					var authoritative:=Vector2(minf(elapsed_ticks,160)*.04,clampf(elapsed_ticks-160,0,140)*.04)
					m.acknowledge(packet.seq,now,authoritative,pos,direction!=Vector2.ZERO,packet.age)
					packets.erase(packet)
			var offset:=m.step(.01)
			max_step=maxf(max_step,offset.length())
			pos+=offset
			m.commit(offset,offset)
		check(max_step<=.021 and pos.distance_to(Vector2(6.4,5.6))<.12,"straight/turn/stop at %dms RTT stays smooth"%rtt)
		print("MOTION_SIM_RTT ",rtt," corrections=",m.correction_count," final_error=",pos.distance_to(Vector2(6.4,5.6)))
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
