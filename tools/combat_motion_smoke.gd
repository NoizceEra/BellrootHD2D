extends SceneTree
const Motion=preload("res://scripts/combat_motion.gd")
const Cue=preload("res://scripts/combat_cue.gd")
const Skills=preload("res://scripts/skills.gd")
const Paths=preload("res://scripts/paths.gd")
const Combat=preload("res://scripts/combat.gd")
const Lite=preload("res://scripts/lite.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var holder:=Node3D.new()
	root.add_child(holder)
	var n:=0
	var kinds:Dictionary={}
	for cls in Skills.KITS:
		var ids:Array=[]
		for i in [0,1,2,3,4,5,24,25,44,45,46,47,48,49,50]:ids.append(str(i))
		for first in Paths.LIST[cls]:
			ids.append_array(Paths.skill_ids(cls,first.id))
			for second in first.then:ids.append_array(Paths.skill_ids(cls,second.id))
		check(ids.size()==51,"per calling census")
		for id in ids:
			var a:Dictionary=Skills.effective(cls,Skills.blank(),id)
			var profile:Dictionary=Motion.profile(cls,a)
			n+=1
			kinds[a.kind]=true
			check(profile.kind==a.kind and profile.owner==cls and profile.pose_time>0.0,"profile "+cls+id)
			check(profile.mastery==(Skills.index(id)>=44),"mastery ornament")
			for lite in [false,true]:
				for phase in ["cast","impact"]:
					var cue= Cue.spawn(holder,profile,Vector3.ZERO,Vector3.FORWARD,phase,1.0,lite,false)
					check(is_instance_valid(cue) and cue.mesh.get_surface_count()==1 and cue.mesh.surface_get_array_len(0)>0,"one batched mesh "+cls+id+phase)
					if is_instance_valid(cue):cue.free()
			check(Motion.pose_column(a.kind,profile.pose_time,profile.pose_time,false)==10,"start pose")
			check(Motion.pose_column(a.kind,.001,profile.pose_time,false)==13,"finish pose")
			check(Motion.pose_column(a.kind,.001,profile.pose_time,true)==11,"still pose")
	check(n==255 and kinds.size()==14,"all authored skills and action kinds")
	check(Cue.meshes.size()<=Cue.CACHE_CAP,"bounded mesh cache")
	var p:Dictionary=Motion.profile("hammer",Skills.effective("hammer",Skills.blank(),"bellstaff:49"))
	check(p.owner=="bellstaff","borrowed art uses origin palette")
	for lite in [false,true]:
		for reduced in [false,true]:
			var cap:int=Cue.LITE_CAP if lite else Cue.FULL_CAP
			for i in 60:Cue.spawn(holder,p,Vector3.ZERO,Vector3.FORWARD,"impact",1.0,lite,reduced)
			var live:=get_nodes_in_group(Cue.GROUP)
			check(live.size()==cap,"transient cap")
			var first:Node3D=live[0]
			var initial:Vector3=first.scale
			await create_timer(.12).timeout
			check(is_instance_valid(first) and (first.scale==initial if reduced else first.scale!=initial),"motion mode")
			await create_timer(.55).timeout
			check(get_nodes_in_group(Cue.GROUP).is_empty(),"effect cleanup")
	holder.queue_free()
	await process_frame
	print("COMBAT_MOTION_CENSUS skills=%d kinds=%d checks=%d failures=%d" % [n,kinds.size(),checks,failures])
	quit(0 if failures==0 else 1)
