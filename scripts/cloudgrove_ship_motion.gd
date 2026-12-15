extends Node
## Stream-owned decorative airship motion; no navigation or collision authority.
var origin:Vector3
var phase:=0.0
var elapsed:=0.0
var world_ref:WeakRef
var ship:Node3D
static func attach(model:Node3D,world:Node3D)->Node:
 var driver:=new()
 driver.ship=model
 driver.origin=model.position
 driver.world_ref=weakref(world)
 model.add_child(driver)
 return driver
func reduced()->bool:
 var w:Variant=world_ref.get_ref()
 if not is_instance_valid(w):return true
 var g:Variant=w.get("game")
 return not is_instance_valid(g) or bool(g.options.get("reduced_motion",false))
func sync_motion(delta:float,quiet:bool)->void:
 if quiet:
  ship.position=origin
  ship.rotation.z=0.0
  elapsed=0.0
  return
 elapsed+=delta
 if elapsed<.06:return
 phase=fmod(phase+elapsed*.7,TAU)
 elapsed=0.0
 ship.position=origin+Vector3(0,.22*sin(phase),.12*cos(phase))
 ship.rotation.z=.025*sin(phase)
func _process(delta:float)->void:
 sync_motion(delta,reduced())
