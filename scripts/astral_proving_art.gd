extends RefCounted
const Kit=preload("res://scripts/lebellia_environment.gd")
static func prop(world:Node3D,kind:String,at:Vector3)->Node3D:
 var n:=Kit.prop(world,"proving_"+kind,at,1.0,0.0,"astral_proving")
 if n!=null:
  n.remove_meta("capital_environment_id")
  n.set_meta("proving_asset",kind)
 return n
static func furnish(world:Node3D,c:Vector3)->void:
 prop(world,"sigil",c+Vector3(0,0,-.1))
 prop(world,"arch",c+Vector3(0,0,-3.7))
 for x in [-4.6,4.6]:
  for z in [-2.9,1.7]:
   if prop(world,"beacon",c+Vector3(x,0,z))!=null:
    world._collider(c+Vector3(x,.5,z),Vector3(1.1,1,1.12))
 if prop(world,"reliquary",c+Vector3(3.0,0,-3.2))!=null:
  world._collider(c+Vector3(3,.5,-3.2),Vector3(1.12,1,.84))
