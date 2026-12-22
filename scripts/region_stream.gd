extends RefCounted
## Independent scene ownership for disconnected destinations. Shared mainland
## collision, quest state, actors, doorway geometry and network authority stay resident.
const Cloud:=preload("res://scripts/cloudgrove.gd")
const Fen:=preload("res://scripts/willowmere_fen.gd")
const Willow:=preload("res://scripts/willowmere.gd")
const Zones:=preload("res://scripts/zones.gd")
const Rooms:=preload("res://scripts/interiors.gd")
const Lite:=preload("res://scripts/lite.gd")
const StaticBatch:=preload("res://scripts/static_batch.gd")
const LabelCull:=preload("res://scripts/label_cull.gd")
const SpriteCull:=preload("res://scripts/sprite_cull.gd")
const Registry:=preload("res://scripts/region_registry.gd")
var registry:=Registry.new()
var world:Node3D
var live:Dictionary={}
var current:=""
var eager:=false
var loads:=0
var unloads:=0
var peak_build_usec:=0
var prep_steps:Array[Callable]=[]
var prep_root:Node3D
var prep_lamps:Array=[]
var prefetched:=false
var prepared_steps:=0
var peak_step_usec:=0
var last_cloud_step_usec:Array[int]=[]
var cancelled_preparations:=0
var capital_transition:=false
var capital_steps_done:=0
var capital_peak_step_usec:=0

## The existing transition flag also locks staged sky travel.
func travel_mark(region:String,stage:String)->void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.bellrootMark?.("+JSON.stringify("travel:"+region+":"+stage)+")")

## Called only after a durable departure checkpoint and input lock. The caller
## yields before building, and restores the source region if travel is refused.
func release_for_staged_travel(id:String)->void:
	if eager:return
	if id!="cloudgrove":_cancel_cloud()
	for old in live.keys():
		if old!=id:_discard(old)
	world.room_stream.trim_for_travel()

func prepare_cloud()->bool:
	if live.has("cloudgrove"):return true
	_start_cloud()
	prefetched=false
	var total:=prep_steps.size()
	var done:=0
	while not prep_steps.is_empty():
		_cloud_step()
		done+=1
		travel_mark("cloudgrove","stage:%d/%d"%[done,total])
		await world.get_tree().process_frame
	return live.has("cloudgrove")

func cancel_prepared(id:String)->void:
	if id=="cloudgrove":_cancel_cloud()
	if live.has(id) and current!=id:_discard(id)

func prepare_capital()->bool:
	if live.has("lebellia"):return true
	_cancel_cloud()
	var city=load("res://scripts/lebellia.gd")
	var group:=Node3D.new()
	group.name="Region_lebellia"
	group.visible=false
	world.add_child(group)
	var lamp_start:int=world.lamps.size()
	var steps:Array[Callable]=city.build_steps(world)
	capital_steps_done=0
	capital_peak_step_usec=0
	for step in steps:
		var first:=world.get_child_count()
		var start:=Time.get_ticks_usec()
		step.call()
		var placed:=group.get_child_count()
		for n in world.get_children().slice(first):n.reparent(group,true)
		StaticBatch.merge(group,placed)
		capital_peak_step_usec=maxi(capital_peak_step_usec,Time.get_ticks_usec()-start)
		capital_steps_done+=1
		if OS.has_feature("web") and (capital_steps_done%5==0 or capital_steps_done==steps.size()):
			city.travel_mark("stage:%d/%d"%[capital_steps_done,steps.size()])
		await world.get_tree().process_frame
	if is_instance_valid(world.game) and world.game.underroot_route_allowed():
		var first:=world.get_child_count()
		var routes=preload("res://scripts/underroot/routes.gd")
		routes.marker(world,routes.TRADE_GATE,"Accord trade stair")
		for n in world.get_children().slice(first):n.reparent(group,true)
	steps.clear()
	_join_streamed(group)
	_apply_lite(group)
	LabelCull.sweep(group)
	SpriteCull.sweep(group)
	world.shadow_cull.register(group)
	world.shadow_cull.invalidate()
	group.visible=true
	live["lebellia"]={"root":group,"lamps":world.lamps.slice(lamp_start)}
	loads+=1
	return true
func cancel_capital()->void:
	if live.has("lebellia") and current!="lebellia":_discard("lebellia")

func _start_cloud()->void:
	if prep_root!=null or live.has("cloudgrove"):
		return
	last_cloud_step_usec.clear()
	prep_root=Node3D.new()
	prep_root.name="Region_cloudgrove"
	prep_root.visible=false
	world.add_child(prep_root)
	prep_steps=Cloud.build_steps(world)
	prep_steps.append(func():load("res://scripts/settlement_ecosystem.gd").build(world,"cloudgrove"))
func _cloud_step()->void:
	var start:=Time.get_ticks_usec()
	var first:=world.get_child_count()
	var first_lamp:int=world.lamps.size()
	var step:Callable=prep_steps.pop_front()
	step.call()
	var placed:=prep_root.get_child_count()
	for n in world.get_children().slice(first):
		n.reparent(prep_root,true)
	StaticBatch.merge(prep_root,placed)
	prep_lamps.append_array(world.lamps.slice(first_lamp))
	prepared_steps+=1
	var elapsed:=Time.get_ticks_usec()-start
	last_cloud_step_usec.append(elapsed)
	peak_step_usec=maxi(peak_step_usec,elapsed)
	if prep_steps.is_empty():
		_finish_cloud()
func _finish_cloud()->void:
	_join_streamed(prep_root)
	_apply_lite(prep_root)
	LabelCull.sweep(prep_root)
	SpriteCull.sweep(prep_root)
	world.shadow_cull.register(prep_root)
	world.shadow_cull.invalidate()
	prep_root.visible=true
	live["cloudgrove"]={"root":prep_root,"lamps":prep_lamps.duplicate()}
	prep_root=null
	prep_lamps.clear()
	if is_instance_valid(world.game):
		Cloud.apply(world,str(world.game.flags.get("sky","")))
	loads+=1
## Streamed nested-prim join (placement 2026-12-21, generalizing the
## Underroot prim join #609): StaticBatch.merge(group) only sees direct
## children, so nested unnamed prims under plain named holders (landmark
## roofs, outskirts/ring dressing, exterior/plains Props trees) stayed
## range-0 and unjoined, and ranged kit GLBs never cluster-joined.
## Range nested prims 58+6 (routes._range_prims guards), then
## proximity-cluster join + ground-hugging shadow sweep, before the
## Lite clamp so joined 58 cells clamp to 46+6 in Lite. Scripted/meta/
## grouped/invisible subtrees are untouched. Holders whose visibility
## toggles after build are excluded by name — joining would bake their
## pieces into the group and break the toggle (LanternVigil festival,
## LebelliaFestival seasons, FenGather_ markers, CgTie/CgFree ending
## holders joined in place in cloudgrove._story). Census (std,
## MeshInstance3D surfaces): registry regions 5050->4521 (-529);
## lebellia 1377->1272, cloudgrove 880->834, willowmere 482->460,
## fen 760->743, outskirts/ring 1119->822, dungeons -46 total,
## exterior 86->70/76->56, windgrass 213->116, frontier 245->140;
## range-0 surfaces fall in every region. No new bytes/prims/tris.
const JOIN_EXCLUDE:=["LanternVigil","LebelliaFestival","FenGather_","OpenSkyNeighbours","CgTie","CgFree"]
func _join_streamed(group:Node3D)->void:
	var tagged:Array=[]
	var stack:Array=group.get_children()
	while not stack.is_empty():
		var n:Node=stack.pop_back()
		stack.append_array(n.get_children())
		for prefix in JOIN_EXCLUDE:
			if str(n.name).begins_with(prefix) and n.get_meta_list().is_empty():
				n.set_meta("no_join",true)
				tagged.append(n)
				break
	_range_prims(group,Vector3.ONE)
	# QA 2026-12-22: streamed regions join with Lite cluster/absorb
	# parameters on Lite (was desktop 10/22/6 even on Lite, so
	# Cloudgrove village kept desktop cells); desktop inert.
	StaticBatch.join_kit_landmarks(group,0,true,58.0,6.0,Lite.on())
	StaticBatch.shadow_off_ground_hugging(group)
	for n in tagged:n.remove_meta("no_join")
func _range_prims(node:Node,holder_scale:Vector3)->void:
	for child in node.get_children():
		if child.get_script()!=null or not child.get_meta_list().is_empty():continue
		if child is MeshInstance3D:
			var piece:=child as MeshInstance3D
			var mesh:=piece.mesh as PrimitiveMesh
			if mesh==null or piece.get_child_count()>0 or not piece.visible:continue
			if not str(piece.name).begins_with("@") or not piece.get_groups().is_empty():continue
			if piece.visibility_range_end>0.0:continue
			if (mesh.get_aabb().size*holder_scale*piece.scale.abs()).length()>=14.0:continue
			piece.visibility_range_end=58.0
			piece.visibility_range_end_margin=6.0
		elif child is Node3D and not child is GeometryInstance3D:
			if not (child as Node3D).visible:continue
			_range_prims(child,holder_scale*(child as Node3D).scale.abs())
func _apply_lite(group:Node3D)->void:
	# QA 2026-12-22: aligned with main._lite_clamp (46 cap,
	# joined spread compensation, low-piece 32 cap); the old
	# flat 48 left streamed Cloudgrove village Lite draws at
	# 230 vs 227 ceiling, alignment measured 213.
	# QA 2026-12-21: minf guard — flat 52.0 raised tight authored
	# Lite ranges (joined 40 cells, fauna 32) and pre-stamped
	# labels/sprites ahead of LabelCull/SpriteCull (Lite 40+4).
	# No join follows here; builder joins already ran authored.
	# QA 2026-12-22: desktop branch mirrors main._lite_clamp
	# desktop caps (unjoined 54, low 36, joined 54-spread).
	var lite:=Lite.on()
	var unjoined_cap:float=46.0 if lite else 54.0
	var low_cap:float=32.0 if lite else 36.0
	var joined_cap:float=42.0 if lite else 54.0
	for n in group.find_children("*","GeometryInstance3D",true,false):
		if n is Label3D or n is Sprite3D or n is AnimatedSprite3D:
			continue
		if n.get_aabb().size.length()<40.0:
			var cap:float=unjoined_cap-n.visibility_range_end_margin
			if not n.has_meta("join_spread") and (n.global_transform*n.get_aabb()).end.y<=3.0:
				cap=low_cap-n.visibility_range_end_margin
			if n.has_meta("join_spread"):
				n.visibility_range_end_margin=4.0
				cap=joined_cap-minf(float(n.get_meta("join_spread")),12.0)
			n.visibility_range_end=cap if n.visibility_range_end==0.0 else minf(n.visibility_range_end,cap)
func _discard(id:String)->void:
	var entry:Dictionary=live[id]
	for lamp in entry.lamps:
		world.lamps.erase(lamp)
	var group:Node=entry.root
	if id=="willowmere_fen" and is_instance_valid(world.game):
		for e in group.get_children():
			if e.has_meta("fen_spawn"):
				e._wild_clear()
				world.game.enemies.erase(e)
				if world.game.target==e:
					world.game.target=null
	if id in preload("res://scripts/underroot/routes.gd").IDS and is_instance_valid(world.game):
		for e in group.get_children():
			if e.has_meta("deep_foe"):
				e.alive=false
				e.target=null
				world.game.enemies.erase(e)
				if world.game.target==e:world.game.target=null
	world.remove_child(group)
	group.queue_free()
	live.erase(id)
	if id=="lebellia":preload("res://scripts/capital_species_3d.gd").release_cache()
	if id=="cloudgrove":preload("res://scripts/hero.gd").release_sky_cache()
	unloads+=1
func _cancel_cloud()->void:
	if prep_root!=null:
		for lamp in prep_lamps:
			world.lamps.erase(lamp)
		world.remove_child(prep_root)
		prep_root.queue_free()
		prep_root=null
		prep_steps.clear()
		prep_lamps.clear()
		cancelled_preparations+=1
	if prefetched and live.has("cloudgrove") and current!="cloudgrove":
		_discard("cloudgrove")
	prefetched=false
## At most one step per rendered frame near the ferry, only eligible characters.
## No partial destination is entered; ensure completes any outstanding steps.
func prepare_near_ferry(pos:Vector3,eligible:bool)->void:
	# Web clients build only after explicitly choosing the ferry; repeated
	# approaches otherwise churn a whole kingdom while the player is walking.
	if eager or capital_transition or current!="" or OS.has_feature("web"):
		return
	var near:=pos.distance_squared_to(Vector3(-5.8,0,5.0))<=(100.0 if prefetched else 64.0)
	if not eligible or not near:
		_cancel_cloud()
		return
	if live.has("cloudgrove"):
		return
	_start_cloud()
	prefetched=true
	if not prep_steps.is_empty():
		_cloud_step()

func setup(w:Node3D)->void:
	world=w
	eager="--qa-eager-regions" in OS.get_cmdline_user_args()
func destination(pos:Vector3)->String:
	return registry.destination(pos)
func ensure(id:String)->void:
	var exterior=load("res://scripts/underroot/exterior_story.gd")
	if id in exterior.ids() and (not is_instance_valid(world.game) or not world.game.exterior_allowed(id)):
		if live.has(id):_discard(id)
		return
	if id=="great_plains_windgrass" and (not is_instance_valid(world.game) or not world.game.windgrass_allowed()):
		if live.has(id):_discard(id)
		return
	if id=="great_plains_frontier" and (not is_instance_valid(world.game) or not world.game.plains_allowed()):
		if live.has(id):_discard(id)
		return
	if id in preload("res://scripts/underroot/routes.gd").IDS:
		if not is_instance_valid(world.game) or not world.game.underroot_region_allowed(id):
			if live.has(id):_discard(id)
			return
	if live.has(id):
		return
	if not registry.entries.has(id):
		return
	var start:=Time.get_ticks_usec()
	if id=="cloudgrove":
		_start_cloud()
		while not prep_steps.is_empty():
			_cloud_step()
	else:
		var first:=world.get_child_count()
		var first_lamp:int=world.lamps.size()
		if id=="lebellia":
			preload("res://scripts/lebellia.gd").build(world)
			if is_instance_valid(world.game) and world.game.underroot_route_allowed():
				var routes=preload("res://scripts/underroot/routes.gd")
				routes.marker(world,routes.TRADE_GATE,"Accord trade stair")
		elif id in load("res://scripts/lebellia_outskirts.gd").IDS:
			load("res://scripts/lebellia_outskirts.gd").build(world,id,Lite.on())
		elif id in load("res://scripts/lebellia_ring.gd").IDS:
			load("res://scripts/lebellia_ring.gd").build(world,id,Lite.on())
		elif id=="willowmere":
			Willow.build(world)
			load("res://scripts/settlement_ecosystem.gd").build(world,"willowmere")
			Cloud._landmark_label(world,preload("res://scripts/lebellia.gd").WILLOW_GATE+Vector3(0,2.0,0),"Lebellia charter ferry")
		elif id in exterior.ids():
			var beyond:Node3D=load("res://scripts/underroot/exterior_region.gd").build(id,Lite.on())
			if beyond==null:return
			beyond.position=exterior.center(id)
			world.add_child(beyond)
		elif id=="great_plains_windgrass":
			var reach:Node3D=load("res://scripts/underroot/windgrass_region.gd").build(Lite.on())
			reach.position=load("res://scripts/underroot/windgrass_story.gd").CENTER
			world.add_child(reach)
		elif id=="great_plains_frontier":
			var frontier:Node3D=load("res://scripts/underroot/great_plains_region.gd").build(Lite.on())
			frontier.position=load("res://scripts/underroot/great_plains_story.gd").CENTER
			world.add_child(frontier)
		elif id=="willowmere_fen":
			Fen.build(world)
		elif id in preload("res://scripts/underroot/routes.gd").IDS:
			if not is_instance_valid(world.game) or not world.game.underroot_region_allowed(id):return
			var preview:=preload("res://scripts/underroot/routes.gd").build(id,Lite.on())
			if preview==null:return
			world.add_child(preview)
			if id=="underroot_refuge":preload("res://scripts/underroot/refuge_life.gd").update_shift(preview,world.game.refuge_shift,world.game.refuge_shift_timer,world.game.hud.access_motion)
		else:
			world.build_arena(registry.entries[id].builder)
		var nodes:=world.get_children().slice(first)
		var group:=Node3D.new()
		group.name="Region_"+id.replace(":","_")
		world.add_child(group)
		for n in nodes:
			n.reparent(group,true)
		if id in preload("res://scripts/underroot/routes.gd").IDS and is_instance_valid(world.game):
			world.game.spawn_deep_foes(id,group)
		StaticBatch.merge(group)
		_join_streamed(group)
		_apply_lite(group)
		LabelCull.sweep(group)
		SpriteCull.sweep(group)
		world.shadow_cull.register(group)
		world.shadow_cull.invalidate()
		live[id]={"root":group,"lamps":world.lamps.slice(first_lamp)}
		loads+=1
	peak_build_usec=maxi(peak_build_usec,Time.get_ticks_usec()-start)

## Check only regions with story gates. Do not cache authorization across frames.
func _accessible(id:String,exterior_ids:Array)->bool:
	if id in exterior_ids:
		return is_instance_valid(world.game) and world.game.exterior_allowed(id)
	if id=="great_plains_windgrass":
		return is_instance_valid(world.game) and world.game.windgrass_allowed()
	if id=="great_plains_frontier":
		return is_instance_valid(world.game) and world.game.plains_allowed()
	if id in preload("res://scripts/underroot/routes.gd").IDS:
		return is_instance_valid(world.game) and world.game.underroot_region_allowed(id)
	return true

func update(pos:Vector3)->void:
	# Keep the preparation transaction isolated from the normal position poll.
	if capital_transition:return
	var id:=destination(pos)
	var exterior_ids:Array=load("res://scripts/underroot/exterior_story.gd").ids()
	# Each resident region is checked once. Reuse the destination decision
	# within this update only, including eager QA mode.
	var destination_checked:=false
	var destination_allowed:=true
	for old in live.keys():
		var allowed:=_accessible(old,exterior_ids)
		if old==id:
			destination_checked=true
			destination_allowed=allowed
		if not allowed:_discard(old)
	if not destination_checked:destination_allowed=_accessible(id,exterior_ids)
	if not destination_allowed:id=""
	if id==current and (id=="" or live.has(id)):
		return
	current=id
	if id=="cloudgrove":
		prefetched=false
	else:
		_cancel_cloud()
	# In normal streaming, detach the source before allocating destination
	# geometry. Staged travel additionally yields to retire queued resources.
	if not eager:
		for old in live.keys():
			if old!=id:
				_discard(old)
	if id!="":
		ensure(id)

func stats()->Dictionary:
	var nodes:=0
	for entry in live.values():
		nodes+=entry.root.get_child_count()
	return {"registered":registry.entries.size(),"active":live.size(),"nodes":nodes,"current":current,"loads":loads,"unloads":unloads,"peak_build_usec":peak_build_usec,"prepared_steps":prepared_steps,"peak_step_usec":peak_step_usec,"cancelled_preparations":cancelled_preparations,"last_cloud_step_usec":last_cloud_step_usec.duplicate()}
