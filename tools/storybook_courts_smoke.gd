extends SceneTree
const C=preload("res://scripts/town_domestic_courts.gd")
const Lite=preload("res://scripts/lite.gd")
const Refuge=preload("res://scripts/underroot/refuge_life.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("STORYBOOK_FAIL "+label)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	for lite in [true,false]:
		Lite.cached=1 if lite else 0
		for id in C.COURTS:
			var host:=Node3D.new();root.add_child(host)
			var court:=C.attach(host,id,lite)
			check(C.attach(host,id,lite)==court,"idempotent court")
			var models:=court.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("storybook_court"))
			check(models.size()==1,"one original court "+id)
			if models.size()==1:
				check(models[0].find_children("*","MeshInstance3D",true,false).size()==1,"single mesh")
			check(court.residents.size()==(1 if lite else 3),"population profile")
			check(court.find_children("*","CollisionObject3D",true,false).is_empty(),"no collision authority")
			check(court.find_children("*","Light3D",true,false).is_empty(),"no added dynamic lights")
			check(court.find_children("*","MeshInstance3D",true,false).size()<=12,"render budget")
			for actor in court.residents:
				check(actor.texture!=null,"valid actor texture")
				check(actor.texture is AtlasTexture and actor.has_meta("capital_model_id"),"3D-derived atlas")
				check(is_equal_approx(actor.pixel_size,.0195),"court visual scale")
			for t in [0.,3.,4.5,6.,9.,10.5,12.,16.]:
				court.tick(t,false)
				check(absf(court.residents[0].position.x)<=.651,"caretaker route")
				if not lite:
					check(court.residents[2].position==Vector3(-1.12,0,.18),"fixed visitor")
					check(court.residents[2].texture!=null,"animated visitor")
			court.tick(5.,true)
			for actor in court.residents:check(actor.texture!=null,"reduced motion")
			if not lite:
				check(court.residents[2].get_meta("civic_activity")==0,"reduced visitor")
			host.free()
			check(not is_instance_valid(court),"lifecycle")
			print("STORYBOOK_COURT ",id," lite=",lite)
		for id in Refuge.PEOPLE:
			check(Refuge.CLOTHES[id].has("sheet"),"baked resident "+id)
			var tex:=Refuge._resident_frame(id,0,0)
			check(tex!=null and tex.get_size()==Vector2(80,80),"resident art "+id)
	Lite.cached=-1
	print("STORYBOOK_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
