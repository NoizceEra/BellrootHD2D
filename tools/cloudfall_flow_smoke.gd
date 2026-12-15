extends SceneTree
const C=preload("res://scripts/cloudgrove.gd")
const G=preload("res://scripts/cloudfall_gardens.gd")
const S=preload("res://scripts/cloudgrove_sky_isles.gd")
class GameStub extends Node:
	var options:Dictionary={"reduced_motion":false}
class WorldStub extends Node3D:
	var game:Node
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("FLOW_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	for lite in [true,false]:
		var host:=WorldStub.new()
		host.game=GameStub.new();host.add_child(host.game);root.add_child(host)
		G.decorate(host,C.CENTRE,lite)
		S.dress(host,C.CENTRE,C.BRIDGES,lite)
		var drivers:=host.find_children("CloudfallFlow","Node",true,false)
		check(drivers.size()==(3 if lite else 5),"flow count")
		for driver in drivers:
			driver.set_process(false)
			var mesh:=driver.get_parent().find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
			check(mesh.mesh.get_surface_count()==1,"same draw count")
			check(mesh.material_override==driver.material,"dedicated material")
			var data:=mesh.mesh.surface_get_arrays(0)
			var uv:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
			var wet:=0
			for v in uv:
				if v.x>.5:wet+=1
			check(wet>0 and wet<uv.size(),"water only mask")
			driver.sync_motion(.2,false)
			var first:float=driver.material.get_shader_parameter("flow_phase")
			check(first>0.0,"flow advances")
			check(is_equal_approx(float(driver.material.get_shader_parameter("flow_strength")),.45 if lite else .85),"profile strength")
			host.game.options.reduced_motion=true
			check(driver.reduced(),"live accessibility preference")
			driver.sync_motion(.4,driver.reduced())
			check(is_equal_approx(float(driver.material.get_shader_parameter("flow_strength")),0.0),"reduced motion disables shimmer")
			check(is_equal_approx(float(driver.material.get_shader_parameter("flow_phase")),first),"phase freezes")
			host.game.options.reduced_motion=false
			driver.sync_motion(.2,driver.reduced())
			check(not is_equal_approx(float(driver.material.get_shader_parameter("flow_phase")),first),"resume")
		check(host.find_children("*","CollisionObject3D",true,false).is_empty(),"no colliders")
		check(host.find_children("*","Light3D",true,false).is_empty(),"no lights")
		host.free()
		check(not is_instance_valid(host),"lifecycle")
	print("CLOUDFALL_FLOW_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
