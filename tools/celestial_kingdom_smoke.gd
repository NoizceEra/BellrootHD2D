extends SceneTree
const C=preload("res://scripts/cloudgrove.gd")
const Kit=preload("res://scripts/cloudgrove_celestial.gd")
const Lite=preload("res://scripts/lite.gd")
const Sfx=preload("res://scripts/sfx.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("CELESTIAL_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	for lite in [true,false]:
		Lite.cached=1 if lite else 0
		var host:=Node3D.new();root.add_child(host)
		for kind in ["house","tower","bell","planter","lens"]:
			var model:=Kit.prop(host,kind,Vector3.ZERO)
			check(model!=null,"model "+kind)
			if model==null:continue
			var meshes:=model.find_children("*","MeshInstance3D",true,false)
			check(meshes.size()==1,"one mesh "+kind)
			if meshes.size()==1:
				check(meshes[0].mesh.get_surface_count()==1,"single surface")
				check(meshes[0].cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no shadow")
			check(model.find_children("*","CollisionObject3D",true,false).is_empty(),"no new collision")
		var people:=Kit.populate(host,C.CENTRE,lite)
		people.set_process(false)
		check(people.actors.size()==(3 if lite else 6),"population budget")
		var positions:Array=[]
		for actor in people.actors:
			positions.append(actor.position)
			check(C.walkable(actor.position.x,actor.position.z),"walkable resident site")
			check(actor.texture is AtlasTexture,"HD2.5D resident")
			check(actor.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no resident shadows")
			check(actor.has_meta("sky_resident_role"),"role")
		people.tick(3.0,false)
		people.tick(8.0,true)
		for i in people.actors.size():
			check(people.actors[i].position==positions[i],"fixed garden activity")
			check(people.actors[i].get_meta("civic_activity")==0,"reduced motion")
		check(host.find_children("*","Light3D",true,false).is_empty(),"no dynamic lights")
		host.free()
		check(not is_instance_valid(people),"cleanup")
	Lite.cached=-1
	var bed:=load(Sfx.SETTLEMENT_BEDS.cloudgrove) as AudioStreamOggVorbis
	check(bed!=null,"new ambient bed")
	if bed!=null:check(absf(bed.get_length()-48.0)<.2,"48s audio")
	check(Sfx.settlement_bed_for("Cloudgrove")=="cloudgrove","existing routing")
	print("CELESTIAL_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
