extends SceneTree
## Exact Wave 15 destination classifier parity, including dynamic registration
## and non-finite / edge semantics. No save, network or scene geometry writes.
const Registry=preload("res://scripts/region_registry.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
const Lebellia=preload("res://scripts/lebellia.gd")
const Fen=preload("res://scripts/willowmere_fen.gd")
const Willow=preload("res://scripts/willowmere.gd")
const Rooms=preload("res://scripts/interiors.gd")
const Zones=preload("res://scripts/zones.gd")
const Routes=preload("res://scripts/underroot/routes.gd")
const Ext=preload("res://scripts/underroot/exterior_story.gd")
const Plains=preload("res://scripts/underroot/great_plains_story.gd")
const Wind=preload("res://scripts/underroot/windgrass_story.gd")
const Outer=preload("res://scripts/lebellia_outskirts.gd")
const Ring=preload("res://scripts/lebellia_ring.gd")
var checks:=0
var failures:=0
var census:=PackedStringArray()
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,name:String)->void:
	checks+=1
	if not ok:
		failures+=1
		if failures<20:push_error("REGISTRY_LOOKUP_FAIL "+name)

## Frozen exact pre-Wave15 implementation. Deliberately preserve ordering,
## inclusive/exclusive edges and differing finite checks.
func _legacy(reg, pos:Vector3)->String:
	var exterior=load("res://scripts/underroot/exterior_story.gd")
	var beyond:String=exterior.at(pos)
	if beyond!="" and reg.entries.has(beyond):return beyond
	var plains=load("res://scripts/underroot/great_plains_story.gd")
	var wind=load("res://scripts/underroot/windgrass_story.gd")
	if reg.entries.has(wind.ID) and wind.holds(pos):return wind.ID
	if reg.entries.has(plains.ID) and plains.holds(pos):return plains.ID
	var candidate:=Routes.at(pos)
	if candidate!="" and reg.entries.has(candidate):return candidate
	if Lebellia.holds(pos):return "lebellia"
	var outskirts:String=load("res://scripts/lebellia_outskirts.gd").at(pos)
	if outskirts!="":return outskirts
	var crownland:String=load("res://scripts/lebellia_ring.gd").at(pos)
	if crownland!="":return crownland
	if Fen.holds(pos):return "willowmere_fen"
	if Willow.holds(pos):return "willowmere"
	if Cloud.holds(pos):return "cloudgrove"
	if absf(pos.z-110.0)<=18.0:
		for id in reg.entries:
			var d:Dictionary=reg.entries[id]
			if d.kind=="dungeon" and absf(pos.x-d.arrival.x)<=23.0:return id
	var room:=Rooms.at(pos)
	if room!="" and Willow.reedgate_holds(Rooms.LIST[room].door):return "willowmere"
	if room!="" and Cloud.holds(Rooms.LIST[room].door):return "cloudgrove"
	return ""

func _box(points:Array[Vector3], center:Vector3, x:float, z:float)->void:
	for dx in [-x-.002,-x,-x+.002,0.0,x-.002,x,x+.002]:
		for dz in [-z-.002,-z,-z+.002,0.0,z-.002,z,z+.002]:
			points.append(center+Vector3(dx,0,dz))
			points.append(center+Vector3(dx,3.4,dz))

func _rect(points:Array[Vector3], rect:Rect2)->void:
	_box(points,Vector3(rect.get_center().x,0,rect.get_center().y),rect.size.x/2.0,rect.size.y/2.0)

func _sample(reg, points:Array[Vector3], label:String)->void:
	for p in points:
		var expected:=_legacy(reg,p)
		var actual:String=reg.destination(p)
		var again:String=reg.destination(p)
		check(expected==actual and actual==again,label+" "+str(p)+" expected "+expected+" got "+actual)
		census.append(label+"|"+str(p)+"|"+actual)

func _measure(reg, points:Array[Vector3], use_legacy:bool)->Array:
	var count:=0
	var start:=Time.get_ticks_usec()
	for p in points:
		var id:String=_legacy(reg,p) if use_legacy else reg.destination(p)
		count+=id.length()
	return [Time.get_ticks_usec()-start,count]

func _bench(reg,points:Array[Vector3],mode:String)->void:
	# Repeated but changing positions, mostly the actual starter mainland,
	# plus boundary samples. No exact-position result cache can explain this.
	var field:Array[Vector3]=[]
	for i in 12800:
		field.append(Vector3(float((i*17)%2900)*.1-26,0,float((i*23)%1100)*.1-54) if i%4!=0 else points[(i*19)%points.size()])
	var legacy_times:Array[int]=[]
	var actual_times:Array[int]=[]
	for run in 5:
		var a:Array;var b:Array
		if run%2==0:a=_measure(reg,field,true);b=_measure(reg,field,false)
		else:b=_measure(reg,field,false);a=_measure(reg,field,true)
		check(a[1]==b[1],"lookup totals")
		legacy_times.append(a[0]);actual_times.append(b[0])
	legacy_times.sort();actual_times.sort()
	print("REGISTRY_LOOKUP_BENCH "+mode+" ",JSON.stringify({"queries":field.size(),"reference_usec":legacy_times,"actual_usec":actual_times,"reference_median":legacy_times[2],"actual_median":actual_times[2]}))

class GateGame extends Node:
	var allowed:=false
	var calls:=0
	func windgrass_allowed()->bool:
		calls+=1
		return allowed
class GateWorld extends Node3D:
	var game:Node
	var lamps:Array=[]
class ProbeStream extends "res://scripts/region_stream.gd":
	var next_id:=""
	func destination(_pos:Vector3)->String:
		return next_id

func _idle_guard_contract()->void:
	var w:=GateWorld.new()
	root.add_child(w)
	var g:=GateGame.new()
	w.add_child(g)
	w.game=g
	var stream:=ProbeStream.new()
	stream.setup(w)
	for eager_mode in [false,true]:
		stream.eager=eager_mode
		var start:=stream.unloads
		var group:=Node3D.new()
		var lamp:=Node3D.new()
		group.add_child(lamp)
		w.add_child(group);w.lamps.append(lamp)
		stream.live[Wind.ID]={"root":group,"lamps":[lamp]}
		stream.current="";stream.next_id=""
		g.calls=0
		# The empty destination must NOT short-circuit stale resident revocation.
		stream.capital_transition=true
		stream.update(Vector3.ZERO)
		check(stream.live.has(Wind.ID) and g.calls==0,"staged travel remains isolated")
		stream.capital_transition=false
		stream.update(Vector3.ZERO)
		check(stream.live.is_empty() and w.lamps.is_empty() and g.calls==1 and stream.unloads==start+1,"stale gated resident on mainland evicted")
		# A stale nonempty current, even without a live scene, must clear.
		stream.current="cloudgrove"
		stream.prefetched=true
		stream.update(Vector3.ZERO)
		check(stream.current=="" and not stream.prefetched,"stale current and prefetch cleared")
		# Real background preparation, if any, is untouched by the idle return.
		stream.prep_root=Node3D.new();w.add_child(stream.prep_root)
		var saved_prep:Node3D=stream.prep_root
		stream.prefetched=true
		stream.update(Vector3.ZERO)
		check(stream.prep_root==saved_prep and stream.prefetched,"still-valid background preparation preserved")
		stream._cancel_cloud()
	w.queue_free()

func _idle_world_bench()->void:
	var world:Node3D=load("res://main.tscn").instantiate()
	root.add_child(world)
	var stream=world.region_stream
	var previous:Dictionary=stream.stats()
	var flags:Dictionary=world.game.flags.duplicate(true)
	var node_count:=world.get_child_count()
	check(stream.current=="" and stream.live.is_empty(),"actual title mainland starts without streamed regions")
	var points:Array[Vector3]=[]
	for i in 12800:
		var point:=Vector3(float((i*17)%2900)*.1-26,0,float((i*23)%1100)*.1-54)
		if stream.destination(point)!="":
			check(false,"actual mainland benchmark must not enter a destination")
			break
		points.append(point)
	check(points.size()==12800,"all 12,800 moving mainland samples verified")
	var times:Array[int]=[]
	for i in 5:
		var t:=Time.get_ticks_usec()
		for point in points:stream.update(point)
		times.append(Time.get_ticks_usec()-t)
		check(stream.stats()==previous and world.game.flags==flags and world.get_child_count()==node_count,"actual main streaming idle state unchanged")
	times.sort()
	print("REGISTRY_IDLE_WORLD_BENCH ",JSON.stringify({"queries":points.size(),"times_usec":times,"median_usec":times[2],"live":stream.live.size(),"nodes":node_count}))
	world.queue_free()
	await process_frame

func _run()->void:
	var reg:=Registry.new()
	var points:Array[Vector3]=[Vector3.ZERO,Vector3.INF,Vector3(NAN,0,0),Vector3(420,NAN,0),Vector3(560,INF,0),Vector3(320,NAN,0),Vector3(0,0,NAN),Vector3(100000,0,100000),Vector3(-100000,0,-100000)]
	_box(points,Lebellia.CENTER,Lebellia.SIZE.x/2,Lebellia.SIZE.y/2)
	for id in Outer.IDS:_rect(points,Outer.bounds(id))
	for id in Ring.IDS:_rect(points,Ring.bounds(id))
	for id in Routes.IDS:_box(points,Routes.CENTERS[id],21.0,14.0)
	_box(points,Plains.CENTER,44.7,28.7)
	_box(points,Wind.CENTER,50.7,30.7)
	for row in Ext.regions():
		_box(points,Ext.center(row.id),float(row.half[0])+.7,float(row.half[1])+.7)
		points.append(Ext.arrival(row.id));points.append(Ext.exit_at(row.id))
	for rect in Cloud.rects():_rect(points,rect)
	for id in Rooms.LIST:
		_box(points,Rooms.centre(id),Rooms.W/2.0,Rooms.D/2.0)
		points.append(Rooms.entry_spot(id))
		points.append(Rooms.LIST[id].door)
	for id in Zones.DUNGEONS:_box(points,Zones.arena(id),23.0,18.0)
	for id in reg.entries:
		points.append(reg.entries[id].arrival)
	var rng:=RandomNumberGenerator.new()
	rng.seed=1504
	for i in 1800:
		points.append(Vector3(rng.randf_range(-360,2100),rng.randf_range(-4,4),rng.randf_range(-480,680)))
	_sample(reg,points,"base")
	_bench(reg,points,"base")
	check(reg.enable_underroot_preview(),"actual preview registry enabled in explicit QA run")
	_sample(reg,points,"preview")
	# No stale lookup across removal/reinsertion at the identical coordinate.
	for id in Routes.IDS+[Plains.ID,Wind.ID]+Ext.ids():
		check(reg.entries.has(id),"actual preview entry "+id)
		var row:Dictionary=reg.entries[id]
		var p:Vector3=row.arrival
		var before:String=reg.destination(p)
		reg.entries.erase(id)
		check(reg.destination(p)==_legacy(reg,p),"immediate unregistration "+id)
		reg.entries[id]=row
		check(reg.destination(p)==before and before==_legacy(reg,p),"immediate reregistration "+id)
		census.append(id+"|"+before)
	_bench(reg,points,"preview")
	_idle_guard_contract()
	await _idle_world_bench()
	print("REGISTRY_LOOKUP_RESULT ",JSON.stringify({"checks":checks,"failures":failures,"points":points.size(),"digest":"\n".join(census).sha256_text()}))
	quit(0 if failures==0 else 1)
