extends RefCounted
const Kit=preload("res://scripts/lebellia_environment.gd")
const Archive=preload("res://scripts/cloudgrove_skyroot.gd")
const OUT:=[["ruin",Vector3(0,0,0),Vector3(7.1,2,4.2)],["column",Vector3(-5.8,0,-3.9),Vector3(1.4,1,1.46)],["column",Vector3(5.8,0,-3.9),Vector3(1.4,1,1.46)]]
static func prop(world:Node3D,id:String,at:Vector3,yaw:float=0.0,scale_factor:float=1.0)->Node3D:
 var n:=Kit.prop(world,"skyroot_"+id,at,scale_factor,yaw,"cloudgrove_skyroot")
 if n!=null:
  n.remove_meta("capital_environment_id")
  n.set_meta("skyroot_asset",id)
 return n
static func place(world:Node3D,id:String,at:Vector3,size:Vector3)->void:
 if prop(world,id,at)!=null:world._collider(at+Vector3(0,size.y*.5,0),size)
static func decorate(world:Node3D,lite:bool)->void:
 for row in OUT:place(world,row[0],Archive.BASE+row[1],row[2])
 for offset in [Vector3(-5,-.75,5.4),Vector3(5,-.75,5.4)] if not lite else [Vector3(-5,-.75,5.4)]:
  prop(world,"rootmass",Archive.BASE+offset,0,1.25)
 # Vertical foundations under older sky districts, decorative only.
 for p in [Vector3(18,-1,-195),Vector3(159,-1,-142),Vector3(200,-1,-142),Vector3(275,-1,-126)] if not lite else [Vector3(18,-1,-195),Vector3(200,-1,-142)]:
  prop(world,"rootmass",p,.2,1.55)
static func label(world:Node3D,at:Vector3,title:String)->void:
 var n:=Label3D.new()
 n.text=title
 n.position=at+Vector3(0,1.75,-.5)
 n.font_size=26
 n.pixel_size=.0048
 n.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 n.visibility_range_end=8.0
 n.modulate=Color("d6e4ed")
 world.add_child(n)
static func furnish(world:Node3D,c:Vector3)->void:
 for id in Archive.STATIONS:
  var p:Vector3=c+Archive.STATIONS[id]
  place(world,"column",p+Vector3(0,0,-1.3),Vector3(1.4,1,1.46))
  label(world,p,id.capitalize()+" resonator")
 preload("res://scripts/cloudgrove_civic_art.gd").place(world,[["dispatch",Vector3(-3.9,0,.65)]],c)
 label(world,c+Vector3(-3.9,0,1.9),"Ancient survey tablet")
 prop(world,"gate",c+Archive.ARCHIVE_GATE+Vector3(0,0,.85),PI)
 label(world,c+Archive.ARCHIVE_GATE,"Starweft passage")
static func orrery(world:Node3D,c:Vector3)->void:
 prop(world,"gate",c+Archive.ORRERY_GATE+Vector3(0,0,.85),PI)
 label(world,c+Archive.ORRERY_GATE,"Skyroot passage")
