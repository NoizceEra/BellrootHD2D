extends SceneTree
## Frozen Wave25 minimap geometry/whole-chart projection routines.
## Synthetic positions and draw inputs assert exact arithmetic and painter order;
## separate actual starter entry/save/Continue/movement exercises real HUD.
const Atlas=preload("res://scripts/realm_atlas.gd")
const Ring=preload("res://scripts/lebellia_ring.gd")
const Outer=preload("res://scripts/lebellia_outskirts.gd")
const Capital=preload("res://scripts/lebellia.gd")
const Routes=preload("res://scripts/underroot/routes.gd")
const Map=preload("res://scripts/minimap.gd")
const Weather=preload("res://scripts/weather.gd")
var checks:=0
var failures:=0
var digest:=HashingContext.new()
var ref_points:=PackedVector2Array()
var ref_colors:=PackedColorArray()
var ref_indices:=PackedInt32Array()

func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		if failures<10:push_error("MAP_BATCH_FAIL "+msg)

func legacy_to(m:Control,p:Vector3)->Vector2:
	if not m.whole:
		var c:Vector3=m.game.player.global_position
		return m.size/2.0+Vector2(p.x-c.x,p.z-c.z)*(m.size.x/m.span)
	var rid:String=Ring.at(m.game.player.global_position)
	if rid!="":
		var rb:Rect2=Ring.bounds(rid)
		return (Vector2(p.x,p.z)-rb.position)/rb.size*m.size
	var oid:String=Outer.at(m.game.player.global_position)
	if oid!="":
		var bounds:Rect2=Outer.bounds(oid)
		return (Vector2(p.x,p.z)-bounds.position)/bounds.size*m.size
	var id:=Atlas.realm(m.game.player.global_position)
	if id=="chimecross" and not m.local_atlas and not Atlas.H.home_holds(m.game.player.global_position):id=""
	if id!="":return Atlas.project(id,p,m.size)
	var bounds:=Rect2(Vector2(Capital.CENTER.x,Capital.CENTER.z)-Capital.SIZE/2,Capital.SIZE) if Capital.holds(m.game.player.global_position) else Rect2(-30,-58,326,116)
	return (Vector2(p.x,p.z)-bounds.position)/bounds.size*m.size

func legacy_poly(pts:PackedVector2Array,c:Color)->void:
	var base:=ref_points.size()
	for pt in pts:
		ref_points.append(pt)
		ref_colors.append(c)
	for i in range(1,pts.size()-1):
		ref_indices.append_array(PackedInt32Array([base,base+i,base+i+1]))

func legacy_disc(center:Vector2,r:float,c:Color)->void:
	var pts:=PackedVector2Array()
	for i in 14:
		var a:=TAU*float(i)/14.0
		pts.append(center+Vector2(cos(a),sin(a))*r)
	legacy_poly(pts,c)

func clear(m:Control)->void:
	m._batch_points.clear()
	m._batch_colors.clear()
	m._batch_indices.clear()
	ref_points.clear()
	ref_colors.clear()
	ref_indices.clear()

func compare_arrays(m:Control)->void:
	check(m._batch_points==ref_points,"vertex order exact")
	check(m._batch_colors==ref_colors,"colors exact")
	check(m._batch_indices==ref_indices,"triangle indices exact")
	digest.update(var_to_bytes(m._batch_points))
	digest.update(var_to_bytes(m._batch_colors))
	digest.update(var_to_bytes(m._batch_indices))

func _initialize()->void:call_deferred("_run")

func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or FileAccess.file_exists(scratch.path_join("hero.json")) or not "--world-url=off" in OS.get_cmdline_user_args():
		quit(2);return
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var g:Node=world.game
	g.save_path=scratch.path_join("hero.json")
	g.new_game("bow","MapBatchQA")
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	check(g.save_game(),"starter save")
	var save_hash:=FileAccess.get_sha256(g.save_path)
	check(g.load_game() and FileAccess.get_sha256(g.save_path)==save_hash,"starter Continue")
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	for i in 5:await process_frame
	check(not g.input_locked() and not g.chat_typing(),"starter unlocked")
	var before:Vector3=g.player.global_position
	var flags:Dictionary=g.flags.duplicate(true)
	var hp:float=g.player.hp
	g.player.touch_input=Vector2(-.8,0)
	for i in 35:await physics_frame
	g.player.touch_input=Vector2.ZERO
	for i in 5:await physics_frame
	var after:Vector3=g.player.global_position
	check(after.distance_to(before)>.4 and after.distance_to(before)<4.0,"actual touch movement")
	check(g.flags.quests==flags.quests and g.flags.bag==flags.bag and g.player.level==1 and g.player.hp==hp,"no story mutation")
	print("MAP_BATCH_ENTRY moved_m=",after.distance_to(before)," zone=",Weather.zone_at(after)," world_children=",world.get_child_count())
	var small:Control=g.hud.minimap
	var chart:Control=g.hud.bigmap
	check(is_instance_valid(small) and is_instance_valid(chart) and not small.whole and chart.whole,"real map instances")
	small.hide();chart.hide()
	small.custom_minimum_size=Vector2.ZERO
	chart.custom_minimum_size=Vector2.ZERO
	digest.start(HashingContext.HASH_SHA256)
	var centers:Array[Vector3]=[after,Vector3.ZERO,Vector3(24,0,-160),Vector3(-120,0,-93),Vector3(420,0,0),Vector3(150,0,0),Vector3(1100,0,-900),Vector3(-24,0,-50),Vector3(76,0,50),Vector3(-70,0,-111)]
	for id in Ring.IDS:
		var b:Rect2=Ring.bounds(id)
		for at:Vector2 in [b.get_center(),b.position,b.end]:
			centers.append(Vector3(at.x,0,at.y))
	for id in Outer.IDS:
		var b:Rect2=Outer.bounds(id)
		for at:Vector2 in [b.get_center(),b.position,b.end]:
			centers.append(Vector3(at.x,0,at.y))
	for id in Routes.IDS:centers.append(Routes.CENTERS[id])
	var rng:=RandomNumberGenerator.new()
	rng.seed=26029
	for i in 50:centers.append(Vector3(rng.randf_range(-180,1400),0,rng.randf_range(-300,500)))
	var points:Array[Vector3]=[]
	for i in 96:points.append(Vector3(rng.randf_range(-180,1400),rng.randf_range(-5,5),rng.randf_range(-300,500)))
	var projections:=0
	for center in centers:
		g.player.global_position=center
		for pair in [[small,[Vector2(174,174),Vector2(144,108)]],[chart,[Vector2(900,320),Vector2(390,430)]]]:
			var m:Control=pair[0]
			for extent in pair[1]:
				m.size=extent
				for local in [false,true]:
					m.local_atlas=local
					for p in points:
						var actual:Vector2=m._to_map(p)
						var legacy:=legacy_to(m,p)
						check(actual==legacy,"project "+str(center))
						digest.update(var_to_bytes(actual))
						projections+=1
	var geometry_groups:=0
	for batch in 100:
		clear(small)
		for i in 96:
			var center:=Vector2(rng.randf_range(-30,220),rng.randf_range(-30,220))
			var r:=float([0.0,3.0,4.5,5.0,7.0,14.0,-3.0][i%7])
			var c:=Color(rng.randf(),rng.randf(),rng.randf(),rng.randf())
			if i%4==0:
				var poly:=PackedVector2Array([center,center+Vector2(3,0),center+Vector2(3,4),center+Vector2(0,4)])
				small._batch_poly(poly,c)
				legacy_poly(poly,c)
			else:
				small._batch_disc(center,r,c)
				legacy_disc(center,r,c)
		compare_arrays(small)
		geometry_groups+=1
	clear(small)
	var old_times:Array[int]=[]
	var new_times:Array[int]=[]
	var old_proj:Array[int]=[]
	var new_proj:Array[int]=[]
	var sums:Array[Vector2]=[]
	var shape_counts:Array[int]=[]
	# 100 repetitions of a 96-dot minimap redraw's primitive generation.
	for trial in 5:
		for old in ([true,false] if trial%2==0 else [false,true]):
			var n:=0
			var at:=Time.get_ticks_usec()
			for row in 100:
				clear(small)
				for i in 96:
					var center:=Vector2(float(i%17)*10.0,float(i/17)*12.0)
					if old:legacy_disc(center,4.5,Color.WHITE)
					else:small._batch_disc(center,4.5,Color.WHITE)
				n+=ref_indices.size() if old else small._batch_indices.size()
			var elapsed:=Time.get_ticks_usec()-at
			if old:old_times.append(elapsed)
			else:new_times.append(elapsed)
			shape_counts.append(n)
			clear(small)
			var total:=Vector2.ZERO
			at=Time.get_ticks_usec()
			for row in 100:
				g.player.global_position=centers[row%centers.size()]
				chart.size=Vector2(900,320)
				chart.local_atlas=row%2==0
				for p in points:
					total+=legacy_to(chart,p) if old else chart._to_map(p)
			elapsed=Time.get_ticks_usec()-at
			if old:old_proj.append(elapsed)
			else:new_proj.append(elapsed)
			sums.append(total)
	for n in shape_counts:check(n==shape_counts[0],"paired index sum")
	for n in sums:check(n==sums[0],"paired projection sum")
	old_times.sort();new_times.sort();old_proj.sort();new_proj.sort()
	print("MAP_BATCH_TIMING dots=9600 reference_us=",JSON.stringify(old_times)," actual_us=",JSON.stringify(new_times)," median_reference_us=",old_times[2]," median_actual_us=",new_times[2])
	print("MAP_PROJECT_TIMING points=9600 reference_us=",JSON.stringify(old_proj)," actual_us=",JSON.stringify(new_proj)," median_reference_us=",old_proj[2]," median_actual_us=",new_proj[2])
	print("MAP_BATCH_PARITY centers=",centers.size()," projections=",projections," geometry_groups=",geometry_groups," shapes=",geometry_groups*96)
	g.player.global_position=after
	clear(small)
	world.queue_free()
	await process_frame
	print("MAP_BATCH_RESULT checks=",checks," failures=",failures," digest=",digest.finish().hex_encode())
	quit(0 if failures==0 else 1)
