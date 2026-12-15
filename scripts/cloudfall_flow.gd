extends Node
## Per-waterfall material. Stream-owned and weakly linked to the world.
const FLOW=preload("res://shaders/cloudfall_flow.gdshader")
var source:WeakRef
var material:ShaderMaterial
var lite_mode:=false
var phase:=0.0
var elapsed:=0.0
var quiet:=true
static func attach(model:Node3D,world:Node3D,lite:bool)->Node:
	var driver:=new()
	driver.name="CloudfallFlow"
	driver.source=weakref(world)
	driver.lite_mode=lite
	driver.material=ShaderMaterial.new()
	driver.material.shader=FLOW
	for mesh in model.find_children("*","MeshInstance3D",true,false):
		mesh.material_override=driver.material
	model.add_child(driver)
	driver.sync_motion(0.0,driver.reduced())
	return driver
func reduced()->bool:
	var w:Variant=source.get_ref() if source!=null else null
	if not is_instance_valid(w):return true
	var g:Variant=w.get("game")
	return not is_instance_valid(g) or bool(g.options.get("reduced_motion",false))
func sync_motion(delta:float,reduced_motion:bool)->void:
	if reduced_motion:
		if not quiet:
			material.set_shader_parameter("flow_strength",0.0)
			quiet=true
		elapsed=0.0
		return
	if quiet:
		quiet=false
		material.set_shader_parameter("flow_strength",0.45 if lite_mode else 0.85)
		material.set_shader_parameter("flow_phase",phase)
	elapsed+=delta
	if elapsed>= (0.125 if lite_mode else 0.05):
		phase=fmod(phase+elapsed*4.0,TAU)
		elapsed=0.0
		material.set_shader_parameter("flow_phase",phase)
func _process(delta:float)->void:
	sync_motion(delta,reduced())
