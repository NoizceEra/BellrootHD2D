extends RefCounted
const Kit=preload("res://scripts/lebellia_environment.gd")
static func prop(world:Node3D,id:String,at:Vector3)->Node3D:
 var n:=Kit.prop(world,"grand_"+id,at,1.0,0.0,"grandmaster")
 if n!=null:
  n.remove_meta("capital_environment_id")
  n.set_meta("grandmaster_asset",id)
 return n
static func furnish(world:Node3D,c:Vector3)->void:
 var proving=preload("res://scripts/astral_proving_art.gd")
 proving.furnish(world,c)
 for i in range(5):
  prop(world,["scepter","bow","blade","maul","hook"][i],c+Vector3(-4.9+i*.95,.4,-3.8))
