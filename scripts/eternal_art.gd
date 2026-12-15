extends RefCounted
const Kit=preload("res://scripts/lebellia_environment.gd")
static func prop(world:Node3D,id:String,at:Vector3)->Node3D:
 var n:=Kit.prop(world,"eternal_"+id,at,1.0,0.0,"eternal_scholars")
 if n!=null:
  n.remove_meta("capital_environment_id")
  n.set_meta("eternal_asset",id)
 return n
static func furnish(world:Node3D,c:Vector3,library:bool)->void:
 if not library:
  preload("res://scripts/astral_proving_art.gd").furnish(world,c)
  for x in [-3.0]:
   if prop(world,"lens",c+Vector3(x,0,-3.3))!=null:
    world._collider(c+Vector3(x,.5,-3.3),Vector3(1.3,1,1.3))
  return
 for x in [-3.7,3.7]:
  for z in [-3.0,.1]:
   if prop(world,"archive",c+Vector3(x,0,z))!=null:
    world._collider(c+Vector3(x,.5,z),Vector3(1.65,1,1.26))
 if prop(world,"lens",c+Vector3(0,0,-3.3))!=null:
  world._collider(c+Vector3(0,.5,-3.3),Vector3(1.3,1,1.3))
