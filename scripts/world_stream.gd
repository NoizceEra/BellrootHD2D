extends RefCounted
## Visual-only streaming. Deterministic authored transforms and physical collision
## remain resident. Never change save data, server authority or quest state here.
const Lite := preload("res://scripts/lite.gd")
const LOAD_RADIUS := 58.0
const UNLOAD_RADIUS := 82.0
const FRAME_BUDGET_USEC := 2000
const MAX_BUILDS := 4
var records: Array[Dictionary] = []
var live: Dictionary = {}
var parent: Node3D
var last_center := Vector3.INF
var pending: Array[int] = []
var loads := 0
var unloads := 0
var peak_usec := 0
var total_instances := 0
const CELL := 24.0
var cells: Dictionary={}
var last_candidates := 0
var peak_candidates := 0
var eager_qa := false
func setup(world: Node3D) -> void:
	parent=world
	eager_qa="--qa-eager-scenery" in OS.get_cmdline_user_args()
func register_patch(center: Vector3, transforms: Array, mesh_factory: Callable, shadows: bool) -> void:
	if transforms.is_empty():
		return
	records.append({"center":center,"transforms":transforms,"factory":mesh_factory,"shadows":shadows})
	total_instances+=transforms.size()
	var key:=_cell(center)
	if not cells.has(key):
		cells[key]=[]
	cells[key].append(records.size()-1)
func _cell(pos: Vector3)->Vector2i:
	return Vector2i(floori(pos.x/CELL),floori(pos.z/CELL))
func candidates(pos: Vector3)->Array[int]:
	var a:=_cell(pos-Vector3(LOAD_RADIUS,0,LOAD_RADIUS))
	var b:=_cell(pos+Vector3(LOAD_RADIUS,0,LOAD_RADIUS))
	var result: Array[int]=[]
	for x in range(a.x,b.x+1):
		for z in range(a.y,b.y+1):
			for id in cells.get(Vector2i(x,z),[]):
				result.append(id)
	return result
func _distance(pos: Vector3, center: Vector3) -> float:
	return Vector2(pos.x-center.x,pos.z-center.z).length_squared()
func _make(index: int) -> void:
	if live.has(index):
		return
	var r: Dictionary=records[index]
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	if not r.factory.is_valid():
		push_error("Missing streamed mesh factory")
		return
	mm.mesh=r.factory.call()
	if mm.mesh==null:
		return
	mm.instance_count=r.transforms.size()
	for i in mm.instance_count:
		var t: Transform3D=r.transforms[i]
		t.origin-=Vector3(r.center)
		mm.set_instance_transform(i,t)
	var node:=MultiMeshInstance3D.new()
	node.multimesh=mm
	node.position=r.center
	if not r.shadows:
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Draw-call ratchet (2026-12-19): patches load at 58 m centre distance
	# but only unload at 82 m (hysteresis), and desktop had no range cull
	# at all — so a loaded patch kept drawing (groves also into every
	# shadow split) until 82 m, flowers/shroom patches at 73-78 m costing
	# 50k+ prims each in the roots/orchard profile. Cull at 58 m + patch
	# spread like cloudgrove/lebellia patches: the nearest instance in
	# the patch stays visible to the standard 58 m, far patches stop.
	# Instance world positions unchanged. Lite keeps its tighter 48 m.
	if Lite.on() and node.get_aabb().size.length()<40.0:
		# Only the tighter Lite range uses the patch spread. Standard and
		# large Lite patches use the exact transformed AABB below.
		var spread:=0.0
		for t in r.transforms:
			spread=maxf(spread,Vector2(t.origin.x-r.center.x,t.origin.z-r.center.z).length())
		node.visibility_range_end=42.0-minf(spread,14.0)
		node.visibility_range_end_margin=4.0
		# QA 2026-12-21: spread-compensate (cap 14 m) — patch origin
		# pulled far instances past the Lite cap (48 m since QA
		# village-shadow round 3, was 52). Margin is hysteresis,
		# not fade; end-margin is effective range; pop-in 38-spread.
	else:
		# QA 2026-12-21 village prim diet: stamp the exact local AABB
		# (relative instance transforms x mesh AABB, CPU-side in
		# records). An unstamped MultiMesh has an empty AABB: the
		# renderer frustum-culls it as a point at the patch origin
		# (edge instances pop in/out with the origin, not the patch)
		# and the draw census cannot attribute its prims (headless RS
		# keeps no instance buffer). Range compensation: visibility
		# range is judged from the AABB near edge, which is what
		# 58+spread was emulating from the origin, so the end becomes
		# a plain 58 (tight AABB without compensation cost roots
		# +2636 prims, QA Lite draw-drift). Paired --shot A/B at
		# village/orchard/roots/fogwood: draws/prims identical.
		# Desktop only: Lite's 42-spread already compensates origin
		# distance and would double-compensate.
		var mesh_aabb: AABB=mm.mesh.get_aabb()
		var local_aabb:=AABB()
		var first_aabb:=true
		for t in r.transforms:
			var rel: Transform3D=t
			rel.origin-=Vector3(r.center)
			var inst_aabb: AABB=rel*mesh_aabb
			if first_aabb:
				local_aabb=inst_aabb
				first_aabb=false
			else:
				local_aabb=local_aabb.merge(inst_aabb)
		node.custom_aabb=local_aabb
		node.visibility_range_end=58.0
		node.visibility_range_end_margin=6.0
	parent.add_child(node)
	if r.shadows and "shadow_cull" in parent:  # smoke mocks lack it (QA 2026-12-21)
		parent.shadow_cull.register_node(node)
		parent.shadow_cull.invalidate()
	live[index]=node
	loads+=1
func _plan(pos: Vector3) -> void:
	last_center=pos
	pending.clear()
	for key in live.keys():
		if _distance(pos,records[key].center)>UNLOAD_RADIUS*UNLOAD_RADIUS:
			var node: Node=live[key]
			parent.remove_child(node)
			node.queue_free()
			live.erase(key)
			unloads+=1
	var nearby:=candidates(pos)
	last_candidates=nearby.size()
	peak_candidates=maxi(peak_candidates,last_candidates)
	# Calculate each eligible squared distance once. Keep candidate insertion
	# order and the original strict comparison (including equal-distance ties).
	var distances:Dictionary={}
	for i in nearby:
		if live.has(i):continue
		var distance:=_distance(pos,records[i].center)
		if distance<=LOAD_RADIUS*LOAD_RADIUS:
			distances[i]=distance
			pending.append(i)
	pending.sort_custom(func(a,b):return distances[a]<distances[b])
func update(pos: Vector3, immediate:=false) -> void:
	if not is_instance_valid(parent):
		return
	if eager_qa:
		if live.size()!=records.size():
			for i in records.size():
				_make(i)
		return
	if immediate or last_center==Vector3.INF or _distance(pos,last_center)>=16.0:
		_plan(pos)
	var start:=Time.get_ticks_usec()
	var built:=0
	while not pending.is_empty():
		if not immediate and (built>=MAX_BUILDS or (built>0 and Time.get_ticks_usec()-start>=FRAME_BUDGET_USEC)):
			break
		_make(pending.pop_front())
		built+=1
	peak_usec=maxi(peak_usec,Time.get_ticks_usec()-start)
func stats() -> Dictionary:
	var instances:=0
	for id in live:
		instances+=records[id].transforms.size()
	return {"registered_patches":records.size(),"active_patches":live.size(),"pending_patches":pending.size(),"total_instances":total_instances,"active_instances":instances,"loads":loads,"unloads":unloads,"peak_update_usec":peak_usec,"index_cells":cells.size(),"last_candidates":last_candidates,"peak_candidates":peak_candidates}
