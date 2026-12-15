extends SceneTree
const C=preload("res://scripts/settlement_quiet_corner.gd")
const Commons=preload("res://scripts/town_commons.gd")
const Lite=preload("res://scripts/lite.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("RETREAT_FAIL "+label)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	for lite in [true,false]:
		Lite.cached=1 if lite else 0
		for id in C.PROFILES:
			var host:=Node3D.new();root.add_child(host)
			var corner:=C.attach(host,id,lite)
			check(C.attach(host,id,lite)==corner,"idempotent")
			var art:=corner.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("storybook_retreat"))
			check(art.size()==1,"authored retreat "+id)
			if art.size()==1:check(art[0].find_children("*","MeshInstance3D",true,false).size()==1,"one mesh")
			check(corner.find_children("*","MeshInstance3D",true,false).size()==(2 if lite else 3),"mesh budget")
			check(corner.find_children("*","CollisionObject3D",true,false).is_empty(),"no colliders")
			check(corner.find_children("*","Light3D",true,false).is_empty(),"no lights")
			check(corner.position==C.PROFILES[id].at,"original location")
			for t in [0.,1.,8.,50.,3600.,14400.]:
				corner.animate_at(t,false)
				for i in corner.anchors.size():check(corner.anchors[i].position.distance_to(corner.bases[i])<.12,"bounded motion")
			corner.animate_at(14400.,true)
			for i in corner.anchors.size():check(corner.anchors[i].position==corner.bases[i],"reduced motion")
			var commons:=Commons.attach(host,id,lite)
			check(commons.actors.size()==(2 if lite else 4),"unchanged population")
			check(commons.find_children("*","CollisionObject3D",true,false).is_empty(),"commons clearance")
			for actor in commons.actors:
				check(actor.texture is AtlasTexture and actor.has_meta("capital_model_id"),"true dimensional atlas")
				check(is_equal_approx(actor.pixel_size,.0195),"visual scale")
				check(actor.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no extra shadow")
			for t in [0.,3.,8.,13.,17.,24.,14400.]:
				commons.tick(t,false)
				for actor in commons.actors:check(actor.texture is AtlasTexture,"animated atlas")
			commons.tick(14400.,true)
			for i in commons.actors.size():check(commons.actors[i].texture==commons.poses[i][0],"reduced sprite")
			host.free()
			check(not is_instance_valid(corner) and not is_instance_valid(commons),"stream lifecycle")
			print("RETREAT_REGION ",id," lite=",lite)
	Lite.cached=-1
	print("RETREAT_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
