extends RefCounted
const Kit=preload("res://scripts/lebellia_environment.gd")
const F=preload("res://scripts/cloudgrove_forgotten.gd")
static func prop(world:Node3D,id:String,at:Vector3)->Node3D:
 var n:=Kit.prop(world,"forgotten_"+id,at,1.0,0.0,"cloudgrove_forgotten")
 if n!=null:
  n.remove_meta("capital_environment_id")
  n.set_meta("forgotten_asset",id)
 return n
static func place(world:Node3D,id:String,at:Vector3,size:Vector3)->void:
 if prop(world,id,at)!=null:world._collider(at+Vector3(0,size.y*.5,0),size)
static func decorate(world:Node3D,lite:bool)->void:
 place(world,"citadel",F.BASE,Vector3(7.8,2,4.4))
 for x in [-5.7,5.7]:
  place(world,"guardian_survey",F.BASE+Vector3(x,0,-2.5),Vector3(1.66,1,.84))
  if not lite:preload("res://scripts/cloudgrove_skyroot_art.gd").prop(world,"rootmass",F.BASE+Vector3(x,-.9,5.6),0,1.3)
static func furnish(world:Node3D,c:Vector3)->void:
 place(world,"engine",c+Vector3(3.8,0,-3.0),Vector3(1.9,1,1.9))
 for x in [-4.65,4.65]:
  prop(world,"guardian_warden",c+Vector3(x,0,2.7))
 preload("res://scripts/cloudgrove_skyroot_art.gd").label(world,c+Vector3(3.8,0,-1.55),"Anchor engine / recovered survey")
