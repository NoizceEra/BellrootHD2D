extends SceneTree
const Trail=preload("res://scripts/combat_trail.gd")
const Motion=preload("res://scripts/combat_motion.gd")
const Cue=preload("res://scripts/combat_cue.gd")
const Skills=preload("res://scripts/skills.gd")
const Combat=preload("res://scripts/combat.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var stage:=Node3D.new()
	root.add_child(stage)
	var combat:=Combat.new()
	stage.add_child(combat)
	var motifs:Dictionary={}
	for cls in Skills.KITS:
		var a:Dictionary=Skills.effective(cls,Skills.blank(),"48")
		var p:Dictionary=Motion.profile(cls,a)
		check(p.motif==Motion.ULTIMATES[cls],"ultimate motif "+cls)
		motifs[p.motif]=true
		for lite in [false,true]:
			for quiet in [false,true]:
				var cue=Cue.spawn(stage,p,Vector3.ZERO,Vector3.FORWARD,"impact",1.5,lite,quiet)
				check(is_instance_valid(cue) and cue.mesh.surface_get_array_len(0)>0,"ultimate geometry")
				if is_instance_valid(cue):cue.free()
	check(motifs.size()==5,"five distinct ultimate patterns")
	for lite in [false,true]:
		for kind in ["strike","charge","leap","dash"]:
			var trail=Trail.spawn(stage,Vector3.UP,Vector3(2,1,0),Color.WHITE,kind,lite,false)
			check(is_instance_valid(trail) and trail.mesh.get_surface_count()==1 and trail.get_child_count()==0,"ribbon mesh without collision")
			if is_instance_valid(trail):trail.free()
			check(Trail.spawn(stage,Vector3.UP,Vector3(2,1,0),Color.WHITE,kind,lite,true)==null,"reduced motion suppresses ribbon")
		check(Trail.spawn(stage,Vector3.ZERO,Vector3.ZERO,Color.WHITE,"dash",lite,false)==null,"zero-length denied")
		check(Trail.spawn(stage,Vector3.ZERO,Vector3(21,0,0),Color.WHITE,"dash",lite,false)==null,"outlier denied")
		for i in 30:Trail.spawn(stage,Vector3.UP,Vector3(2,1,0),Color.WHITE,"dash",lite,false)
		check(get_nodes_in_group(Trail.GROUP).size()==(Trail.LITE_CAP if lite else Trail.FULL_CAP),"trail budget")
		await create_timer(.5).timeout
		check(get_nodes_in_group(Trail.GROUP).is_empty(),"trail cleanup")
	var at:=Vector3(2,0,3)
	var label:=combat.warning_text(combat,at,"HEAVY STRIKE | STEP OUT",.3)
	check(label.text.contains("STEP OUT") and label.global_position==at+Vector3.UP*1.7,"static explicit warning")
	await create_timer(.5).timeout
	check(not is_instance_valid(label),"warning expiry")
	stage.queue_free()
	await process_frame
	print("FINAL_COMBAT_POLISH %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
