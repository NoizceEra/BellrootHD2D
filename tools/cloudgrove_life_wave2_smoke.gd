extends SceneTree
## Cloudgrove life wave 2: waypoint validity, caps, determinism, bounds, no collision objects.
## Run: godot --headless --path . --script res://tools/cloudgrove_life_wave2_smoke.gd
## Optional: BELLROOT_LIFE_COLLIDERS=<json of [[minx,minz,maxx,maxz],...]> checks routes against real colliders.
const Life:=preload("res://scripts/cloudgrove_life_wave2.gd")
const Cloud:=preload("res://scripts/cloudgrove.gd")
const Items:=preload("res://scripts/items.gd")
const Town:=preload("res://scripts/town.gd")
const Rooms:=preload("res://scripts/interiors.gd")
const Eco:=preload("res://scripts/settlement_ecosystem.gd")
const Activity:=preload("res://scripts/settlement_activity_data.gd")
const Celestial:=preload("res://scripts/cloudgrove_celestial.gd")
const Lite:=preload("res://scripts/lite.gd")

class FakePanel extends Node:
	var visible:=false
class FakeHud extends Node:
	var windows:=FakePanel.new()
	var access_motion:=false

var checks:=0
var failures:=0
var reported:={}

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		# Identical labels (one per sampled step) are reported once.
		if not reported.has(label.get_slice(" near ",0)):
			reported[label.get_slice(" near ",0)]=true
			print("LIFE2_FAIL ",label)

func _initialize()->void:
	call_deferred("run")

func world(p:Vector3)->Vector3:
	return Cloud.CENTRE+p

## Positions that other systems already own: fixed quest givers, authored walks, residents.
func occupied()->Array[Vector3]:
	var spots:Array[Vector3]=[]
	for id in Items.NPCS:
		var at:Vector3=Items.NPCS[id].at
		if Cloud.holds(at):spots.append(at)
	for id in Town.WALKS:
		for p:Vector3 in Town.WALKS[id].points:
			if Cloud.holds(p):spots.append(p)
	for row:Array in Celestial.RESIDENTS:spots.append(Cloud.CENTRE+Vector3(row[2]))
	for route:Array in Eco.profiles.cloudgrove.routes:
		spots.append(Cloud.CENTRE+Vector3(float(route[1]),0,float(route[2])))
		spots.append(Cloud.CENTRE+Vector3(float(route[3]),0,float(route[4])))
	for route:Array in Activity.ROUTES.cloudgrove:
		spots.append(Cloud.CENTRE+Vector3(float(route[3]),0,float(route[4])))
		spots.append(Cloud.CENTRE+Vector3(float(route[5]),0,float(route[6])))
	return spots

func counts(node:Node3D)->Vector2i:
	var creatures:=0
	for c:Dictionary in node.clusters:creatures+=int(c.count)
	return Vector2i(creatures,node.walkers.size())

func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty():
		push_error("LIFE2_FAIL set BELLROOT_QA_SAVE_ROOT")
		quit(2)
		return
	var source:=FileAccess.get_file_as_string("res://scripts/cloudgrove_life_wave2.gd")
	check(source.find("RandomNumberGenerator")<0 and source.find("randf")<0 and source.find("randi")<0 and source.find("randomize")<0,"no randomness in module")
	check(source.find("time_scale")<0,"no Engine.time_scale")
	var hook:=FileAccess.get_file_as_string("res://scripts/settlement_ecosystem.gd")
	check(hook.find("cloudgrove_life_wave2.gd")>=0,"spawn hook present in settlement_ecosystem")
	var colliders:Array=[]
	var collider_file:=OS.get_environment("BELLROOT_LIFE_COLLIDERS")
	if not collider_file.is_empty():
		var parsed:Variant=JSON.parse_string(FileAccess.get_file_as_string(collider_file))
		if parsed is Array:colliders=parsed

	# --- resident waypoints -------------------------------------------------------------
	var taken:=occupied()
	var ids:={}
	var door_spots:Array[Vector3]=[]
	for room in Rooms.LIST:
		var door:Vector3=Rooms.LIST[room].door
		if Cloud.holds(door):door_spots.append(door)
	for row:Array in Life.RESIDENTS:
		var id:=str(row[0])
		check(not ids.has(id),"unique id "+id)
		ids[id]=true
		var pts:Array=row[5]
		var rests:Array=row[4]
		check(pts.size()>=2 and rests.size()>=pts.size(),"route shape "+id)
		check(float(row[3])>.2 and float(row[3])<1.3,"gentle speed "+id)
		check(Pixel3DProbe.has_sheet(str(row[1])),"sheet exists "+str(row[1]))
		for k in pts.size():
			var a:=world(Vector3(float(pts[k][0]),0,float(pts[k][1])))
			var b:=world(Vector3(float(pts[(k+1)%pts.size()][0]),0,float(pts[(k+1)%pts.size()][1])))
			check(Cloud.walkable(a.x,a.z),"waypoint walkable "+id+" "+str(k))
			check(Rooms.at(a)=="","waypoint not in an interior "+id)
			# every sample along each segment, including the closing leg back to the post
			for s in 25:
				var v:=a.lerp(b,float(s)/24.0)
				check(Cloud.walkable(v.x,v.z),"segment walkable "+id+" "+str(k)+"/"+str(s))
				for spot in taken:
					if Vector2(v.x-spot.x,v.z-spot.z).length()<1.6:check(false,"clear of existing residents "+id+" near "+str(spot))
				for door in door_spots:
					if Vector2(v.x-door.x,v.z-door.z).length()<2.6:check(false,"clear of doors "+id+" near "+str(door))
				for box:Array in colliders:
					if v.x>float(box[0])-.45 and v.x<float(box[2])+.45 and v.z>float(box[1])-.45 and v.z<float(box[3])+.45:
						check(false,"clear of real collider "+id+" near "+str(v))
	check(Life.RESIDENTS.size()<=Life.MAX_RESIDENTS_FULL,"resident table within full cap")

	# --- creature boxes -------------------------------------------------------------------
	var corners:=0
	for index in Life.CREATURES.size():
		var row:Array=Life.CREATURES[index]
		var kind:=int(row[0])
		var centre:=world(Vector3(float(row[1]),float(row[2]),float(row[3])))
		var radius:=Vector3(float(row[4]),float(row[5]),float(row[6]))
		check(float(row[2])-radius.y>=.5,"creature box above ground "+str(index))
		check(float(row[2])+radius.y<=16.0,"creature box below ceiling "+str(index))
		check(radius.x<=14.5 and radius.z<=10.5,"creature box bounded "+str(index))
		check(int(row[8])<=int(row[7]),"lite count not above full "+str(index))
		for sx in [-1.0,1.0]:
			for sz in [-1.0,1.0]:
				var c:=centre+Vector3(sx*radius.x,0,sz*radius.z)
				corners+=1
				check(Cloud.holds(c),"box corner inside Cloudgrove airspace "+str(index))
				check(Rooms.at(c)=="","box never over an interior "+str(index))
		if kind==Life.MOTH or kind==Life.FINCH:
			check(Cloud.walkable(centre.x,centre.z),"island creature centred over land "+str(index))
		# sample the closed-form flight for 15 minutes of game time
		var low:=1e9
		var high:=-1e9
		for i in int(row[7]):
			var t:=0.0
			while t<900.0:
				var off:Vector3=Life.creature_offset(kind,row,i,index*37+kind*11,t)
				check(absf(off.x)<=radius.x+.001 and absf(off.y)<=radius.y+.001 and absf(off.z)<=radius.z+.001,"flight stays in box "+str(index)+" t="+str(t))
				low=minf(low,centre.y+off.y)
				high=maxf(high,centre.y+off.y)
				t+=1.7
		check(low>=.5,"flight above ground "+str(index))
		check(high<=16.0,"flight below ceiling "+str(index))
	check(corners==Life.CREATURES.size()*4,"corners sampled")

	# --- caps: lite versus full ------------------------------------------------------------
	var stage:=Node3D.new()
	root.add_child(stage)
	var eye:=Node3D.new()
	stage.add_child(eye)
	eye.global_position=Cloud.CENTRE+Vector3(0,1,0)
	var hud:=FakeHud.new()
	stage.add_child(hud)
	hud.add_child(hud.windows)
	var full:=Life.attach(stage,Cloud.CENTRE,false,eye,hud)
	var lite_parent:=Node3D.new()
	root.add_child(lite_parent)
	var lite_node:=Life.attach(lite_parent,Cloud.CENTRE,true,eye,hud)
	var fc:=counts(full)
	var lc:=counts(lite_node)
	print("LIFE2_COUNTS full creatures=",fc.x," residents=",fc.y," | lite creatures=",lc.x," residents=",lc.y)
	check(fc.x>0 and fc.x<=Life.MAX_CREATURES_FULL,"full creature cap")
	check(fc.y>0 and fc.y<=Life.MAX_RESIDENTS_FULL,"full resident cap")
	check(lc.x>0 and lc.x<=Life.MAX_CREATURES_LITE,"lite creature cap")
	check(lc.y>0 and lc.y<=Life.MAX_RESIDENTS_LITE,"lite resident cap")
	check(lc.x<fc.x and lc.y<fc.y,"lite strictly smaller than full")
	check(Life.attach(stage,Cloud.CENTRE,false,eye,hud)==full,"attach is idempotent")
	check(full.get_child_count()==full.clusters.size()+full.walkers.size(),"no stray children")

	# --- nothing collides, lights, or interacts --------------------------------------------
	for node in [full,lite_node]:
		check(node.find_children("*","CollisionObject3D",true,false).is_empty(),"no collision objects")
		check(node.find_children("*","CollisionShape3D",true,false).is_empty(),"no collision shapes")
		check(node.find_children("*","Area3D",true,false).is_empty(),"no interaction areas")
		check(node.find_children("*","Light3D",true,false).is_empty(),"no lights")
		check(node.find_children("*","Label3D",true,false).is_empty(),"no prompts or labels")
		for n:Node in node.get_children():
			if n is GeometryInstance3D:check((n as GeometryInstance3D).cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or n is Sprite3D,"creatures cast no shadow")
	for state:Dictionary in full.walkers:
		var a:Sprite3D=state.actor
		check(a.texture is AtlasTexture,"resident has HD sprite "+a.name)
		var w:=world(a.position)
		check(Cloud.walkable(w.x,w.z),"resident spawns on walkable ground "+a.name)

	# --- determinism ---------------------------------------------------------------------------
	var twin_parent:=Node3D.new()
	root.add_child(twin_parent)
	var twin:=Life.attach(twin_parent,Cloud.CENTRE,false,eye,hud)
	for step in 90:
		full.tick(.066,false)
		twin.tick(.066,false)
	var same:=true
	for ci in full.clusters.size():
		var a:PackedVector3Array=full.clusters[ci].spots
		var b:PackedVector3Array=twin.clusters[ci].spots
		if a!=b or float(full.clusters[ci].stamp)!=float(twin.clusters[ci].stamp):same=false
	check(same,"two instances pose identically")
	for c:Dictionary in full.clusters:
		var r:Array=c.row
		for p:Vector3 in c.spots:
			check(absf(p.x)<=float(r[4])+.001 and absf(p.y)<=float(r[5])+.001 and absf(p.z)<=float(r[6])+.001,"live poses stay in the flight box")
	check(float(full.clusters[0].stamp)>5.0,"clusters advance with the clock")
	for wi in full.walkers.size():
		check(full.walkers[wi].actor.position==twin.walkers[wi].actor.position,"two instances walk identically "+str(wi))
	check(Life.creature_offset(Life.RAY,Life.CREATURES[17],1,5,33.3)==Life.creature_offset(Life.RAY,Life.CREATURES[17],1,5,33.3),"offset is a pure function")

	# --- walking: real movement, rests, loops back home -----------------------------------------
	var moved_total:=0.0
	var sim:Array=[]
	for row:Array in Life.RESIDENTS:
		var pts:Array[Vector3]=[]
		for p:Array in row[5]:pts.append(Vector3(float(p[0]),0,float(p[1])))
		var rests:Array[float]=[]
		for r in row[4]:rests.append(float(r))
		sim.append({"points":pts,"rests":rests,"speed":float(row[3]),"next":1,"rest":1.0,"x":pts[0].x,"z":pts[0].z})
	var home_visits:=0
	for state:Dictionary in sim:
		var visits:=0
		var longest_step:=0.0
		var t:=0.0
		while t<600.0:
			var moved:Vector3=Life.walk_step(state,.1,false)
			moved_total+=moved.length()
			longest_step=maxf(longest_step,moved.length())
			if Vector2(float(state.x)-state.points[0].x,float(state.z)-state.points[0].z).length()<.01 and moved.length()>0.0:visits+=1
			var w:=world(Vector3(float(state.x),0,float(state.z)))
			if not Cloud.walkable(w.x,w.z):check(false,"simulated walker left the island")
			t+=.1
		check(longest_step<=float(state.speed)*.1+.0001,"never faster than its speed")
		if visits>0:home_visits+=1
	check(moved_total>50.0,"residents actually walk")
	check(home_visits==sim.size(),"every resident returns to its post")
	var held:Dictionary=sim[0].duplicate()
	held.rest=0.0
	var before:=Vector2(float(held.x),float(held.z))
	check(Life.walk_step(held,1.0,true)==Vector3.ZERO and Vector2(float(held.x),float(held.z))==before,"hold stops a walker")

	# --- yields to conversation and visitors --------------------------------------------------------
	var talker:=Node3D.new()
	root.add_child(talker)
	var talk_parent:=Node3D.new()
	root.add_child(talk_parent)
	talker.global_position=Cloud.CENTRE+Vector3(210,1,26)
	var talk:=Life.attach(talk_parent,Cloud.CENTRE,false,talker,hud)
	for state:Dictionary in talk.walkers:state.rest=0.0
	var snapshot:Array=[]
	hud.windows.visible=true
	for state:Dictionary in talk.walkers:snapshot.append(state.actor.position)
	talk.tick(.5,false)
	talk.tick(.5,false)
	for i in talk.walkers.size():check(talk.walkers[i].actor.position==snapshot[i],"resident holds while a panel is open "+str(i))
	hud.windows.visible=false
	talk.tick(.5,false)
	talk.tick(.5,false)
	var moved_any:=false
	for i in talk.walkers.size():
		if talk.walkers[i].actor.visible and talk.walkers[i].actor.position!=snapshot[i]:moved_any=true
	check(moved_any,"residents resume after the panel closes")
	var reduced_before:Array=[]
	for state:Dictionary in talk.walkers:reduced_before.append(state.actor.position)
	talk.tick(2.0,true)
	for i in talk.walkers.size():check(talk.walkers[i].actor.position==reduced_before[i],"reduced motion freezes residents "+str(i))

	# --- update rate: staggered, culled ----------------------------------------------------------------
	for node in [full,lite_node]:
		var n:int=node.clusters.size()
		var before_stamps:Array=[]
		for c:Dictionary in node.clusters:before_stamps.append(float(c.stamp))
		node.tick(.5,false)
		var changed:=0
		for ci in n:
			if float(node.clusters[ci].stamp)!=float(before_stamps[ci]):changed+=1
		var limit:=int(ceil(float(n)/(3.0 if node.lite else 2.0)))
		print("LIFE2_STAGGER lite=",node.lite," clusters=",n," reposed_in_one_tick=",changed," limit=",limit)
		check(changed>0 and changed<=limit,"clusters are staggered across ticks lite="+str(node.lite))
	check(Life.LITE_STEP>Life.STEP,"lite updates less often")
	eye.global_position=Cloud.CENTRE+Vector3(0,1,2000)
	full.tick(.1,false)
	var shown:=0
	for c:Dictionary in full.clusters:
		if (c.node as Node3D).visible:shown+=1
	for s:Dictionary in full.walkers:
		if (s.actor as Node3D).visible:shown+=1
	check(shown==0,"everything culled when the visitor is far away")
	eye.global_position=Cloud.CENTRE+Vector3(0,1,0)

	stage.free()
	lite_parent.free()
	twin_parent.free()
	talker.free()
	talk_parent.free()
	print("LIFE2_SMOKE ",checks," checks; ",failures," failures",(" (real colliders checked: %d boxes)"%colliders.size()) if colliders.size()>0 else " (no real-collider file given)")
	quit(1 if failures>0 else 0)

## Resident sheets come from the baked capital atlases; a missing sheet would render blank.
class Pixel3DProbe:
	static func has_sheet(id:String)->bool:
		return ResourceLoader.exists("res://art/capital_pixel/"+id+".png","Texture2D")
