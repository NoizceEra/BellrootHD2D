extends SceneTree
const C=preload("res://scripts/civic_performance.gd")
const Main=preload("res://main.tscn")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("CIVIC_PERFORMANCE_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	for i in 12:
		for step in 72:
			var t:=float(step)*.25
			var a:=C.conversation(t,i,0,true)
			var b:=C.conversation(t,i,1,true)
			check(a.x in [0,6] and b.x in [0,2] and a.y in [0,1,2,3] and b.y in [0,1,2,3],"bounded poses")
			if a.z in [1,2]:check(a.z+b.z==3,"turn taking")
			check(C.work(t,i,5,7).x==7 and C.work(t,i,5,7).z==2,"visitor facing")
	var w=Main.instantiate();root.add_child(w)
	w.game.choose_class("bellstaff");w.game.ensure_gear()
	w.region_stream.ensure("lebellia")
	await process_frame
	var capital:Node3D=w.region_stream.live.lebellia.root
	var commons=capital.find_child("TownCommons_lebellia",true,false)
	var daily=capital.find_child("TownDailyLife_lebellia",true,false)
	var wards=capital.find_child("CapitalWardLife",true,false)
	check(commons!=null and daily!=null and wards!=null,"actual groups")
	if commons==null or daily==null or wards==null:quit(1);return
	commons.viewer=null;daily.viewer=null;wards.viewer=null
	commons.tick(1.0,false);daily.tick(1.0,false);wards.tick(1.0,false)
	for a in commons.actors+daily.sprites+wards.actors:
		check(a.texture is AtlasTexture and a.texture.atlas.resource_path.begins_with("res://art/capital_pixel/"),"original 8-way atlas")
		check(a.has_meta("civic_activity"),"active state")
	commons.tick(1.0,true);daily.tick(1.0,true);wards.tick(1.0,true)
	for a in commons.actors+daily.sprites+wards.actors:
		check(a.texture.region.position==Vector2.ZERO and a.get_meta("civic_activity")==0,"reduced motion")
	wards.viewer=w.game.player
	var actor:Sprite3D=wards.actors[0]
	var original:Vector3=actor.global_position
	w.game.player.global_position=original+Vector3(1.0,0,0)
	wards.tick(1.0,false)
	check(actor.texture.region.position.y==160 and actor.get_meta("civic_activity")==2 and actor.global_position==original,"actual greeting and fixed interaction position")
	print("CIVIC_PERFORMANCE ",checks," checks; ",failures," failures")
	w.queue_free();await process_frame
	quit(0 if failures==0 else 1)
