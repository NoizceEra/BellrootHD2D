extends SceneTree
const Model=preload("res://scripts/lebellia_environment.gd")
const Flow=preload("res://scripts/cloudfall_flow.gd")
class GameStub extends Node:
	var options:Dictionary={"reduced_motion":false}
class WorldStub extends Node3D:
	var game:Node
func _initialize()->void:call_deferred("run")
func run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="" or DisplayServer.get_name()=="headless":quit(2);return
	var host:=WorldStub.new()
	host.game=GameStub.new();host.add_child(host.game);root.add_child(host)
	var env:=WorldEnvironment.new();env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("536a8a")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("e0e7ff")
	env.environment.ambient_light_energy=.8;host.add_child(env)
	var sun:=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-45,-25,0);sun.light_energy=1.1;host.add_child(sun)
	var camera:=Camera3D.new();host.add_child(camera)
	camera.position=Vector3(6,3,11);camera.look_at(Vector3(0,-2.5,0))
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=9.0;camera.current=true
	var n:=Model.prop(host,"sky_waterfall",Vector3.ZERO,1.0,0.0,"sky_isles")
	var driver:=Flow.attach(n,host,false)
	driver.set_process(false)
	for i in 12:
		driver.material.set_shader_parameter("flow_phase",TAU*float(i)/12.0)
		driver.material.set_shader_parameter("flow_strength",.85)
		for j in 3:await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(qa.path_join("flow_%02d.png"%i))!=OK:quit(3);return
	host.game.options.reduced_motion=true
	driver.sync_motion(.2,driver.reduced())
	for j in 3:await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(qa.path_join("flow_reduced.png"))!=OK:quit(3);return
	print("CLOUDFALL_FLOW_VISUAL_PASS")
	quit(0)
