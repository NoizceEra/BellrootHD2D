extends SceneTree
## Actual exported title/accepted shared-garden snapshot regression.
## Run from an empty cwd against exact boot PCK with no world endpoint.
## --expect-eager records the old behaviour; --restore-stage=<pck> is a
## private fault fixture containing stage 2's original two entries.
const PATHS:=["res://art/living_world/models/resting_garden_stage_1.glb","res://art/living_world/models/resting_garden_stage_2.glb","res://art/living_world/models/resting_garden_stage_3.glb"]
var checks:=0
var failed:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		push_error("GARDEN_PROBE_FAIL "+label)
func _initialize()->void:call_deferred("_run")
func cache_state()->Array:
	var out:Array=[]
	for p in PATHS:out.append(ResourceLoader.has_cached(p))
	return out
func _run()->void:
	var args:=OS.get_cmdline_user_args()
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not "--world-url=off" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var expect_eager:= "--expect-eager" in args
	var restore_pack:=""
	for arg in args:
		if arg.begins_with("--restore-stage="):restore_pack=arg.trim_prefix("--restore-stage=")
	var expect_cache:=[expect_eager,expect_eager,expect_eager]
	var t:=Time.get_ticks_usec()
	var view_script:GDScript
	var world:Node
	if "--full" in args:
		var main:PackedScene=load("res://main.tscn")
		print("GARDEN_LOAD_US ", Time.get_ticks_usec()-t," CACHE ",JSON.stringify(cache_state()))
		world=main.instantiate()
		root.add_child(world)
		print("GARDEN_WORLD_CACHE ",JSON.stringify(cache_state()))
		view_script=load("res://scripts/world_settlement_view.gd")
	else:
		view_script=load("res://scripts/world_settlement_view.gd")
		print("GARDEN_LOAD_US ", Time.get_ticks_usec()-t," CACHE ",JSON.stringify(cache_state()))
	check(cache_state()==expect_cache,"title / view script startup cache state")
	var v:Node=view_script.new()
	root.add_child(v)
	print("GARDEN_VIEW_CACHE ", JSON.stringify(cache_state()))
	check(cache_state()==expect_cache,"unopened shared view does not load models")
	v.apply_state({"project_id":"not_garden","points":20,"revision":1,"stage":1})
	v.apply_state({"project_id":"chimecross_resting_garden","points":0,"revision":1,"stage":2})
	check(v.state.is_empty() and v.stage_model==null,"invalid project/stage does not mutate view")
	for i in range(4):
		t=Time.get_ticks_usec()
		v.apply_state({"project_id":"chimecross_resting_garden","points":i*20,"revision":i,"stage":i})
		var elapsed:=Time.get_ticks_usec()-t
		check(v.state.stage==i and v.state.points==i*20 and v.state.revision==i,"accepted snapshot state "+str(i))
		if i==2 and not restore_pack.is_empty():
			check(not is_instance_valid(v.stage_model) and v.marker.visible,"missing stage keeps authoritative state")
			check(ProjectSettings.load_resource_pack(restore_pack),"restore exact stage scene")
			v.apply_state({"project_id":"chimecross_resting_garden","points":40,"revision":2,"stage":2})
			check(is_instance_valid(v.stage_model),"same accepted snapshot retries missing stage")
		if i>0:
			check(is_instance_valid(v.stage_model) and v.stage_model.scene_file_path==PATHS[i-1] and v.stage_model.position==Vector3(14,0,8),"exact authored stage path and anchor")
		else:
			check(v.stage_model==null,"stage zero has no model")
		var old_model:Node=v.stage_model
		v.apply_state({"project_id":"chimecross_resting_garden","points":i*20,"revision":i,"stage":i})
		check(v.stage_model==old_model,"same accepted stage idempotent")
		var model:Node=v.stage_model
		var shapes:Array=[]
		if is_instance_valid(model):
			for m in model.find_children("*","MeshInstance3D",true,false):
				var mats:Array=[]
				for j in m.mesh.get_surface_count():
					var mat:Material=m.get_active_material(j)
					mats.append([mat.resource_path, mat.get_class()])
				shapes.append([str(m.transform),str(m.mesh.get_aabb()),m.mesh.get_surface_count(),mats])
		print("GARDEN_STAGE ",i," TIME ",elapsed," CACHE ",JSON.stringify(cache_state())," DATA ",JSON.stringify({"model":model.scene_file_path if is_instance_valid(model) else "","position":str(model.position) if is_instance_valid(model) else "","shapes":shapes,"stage":v.state.stage,"points":v.state.points,"collision_count":model.find_children("*","CollisionObject3D",true,false).size() if is_instance_valid(model) else 0}))
		await process_frame
	var prior:Node=v.stage_model
	v.apply_state({"project_id":"chimecross_resting_garden","points":20,"revision":1,"stage":1})
	check(v.state.stage==3 and v.stage_model==prior,"stale revision preserves final garden")
	v.queue_free()
	if world!=null:world.queue_free()
	await process_frame
	print("GARDEN_PROBE ",checks," checks; ",failed," failures")
	quit(0 if failed==0 else 1)
