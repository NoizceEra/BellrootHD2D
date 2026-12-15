extends RefCounted
const Kit=preload("res://scripts/lebellia_environment.gd")
const CIVIC=preload("res://scripts/cloudgrove_civic.gd")
const SIZES:={"pavilion":Vector3(3.8,2,3.8),"fountain":Vector3(2.56,1,2.56),"stall":Vector3(2.14,1,1.37),"dispatch":Vector3(1.5,1,.9),"bench":Vector3(1.92,1,.70)}
const COMMONS_OUT:=[["fountain",Vector3(-5.0,0,0.0)],["pavilion",Vector3(5.0,0,0.0)],["bench",Vector3(-5.0,0,3.8)],["bench",Vector3(5.0,0,3.8)]]
const EXCHANGE_OUT:=[["stall",Vector3(-5.0,0,0.0)],["stall",Vector3(5.0,0,0.0)],["bench",Vector3(-5.0,0,3.4)],["bench",Vector3(5.0,0,3.4)]]
const COMMONS_IN:=[["dispatch",Vector3(0,0,-2.8)],["bench",Vector3(-3.6,0,-2.6)],["bench",Vector3(3.6,0,-2.6)],["bench",Vector3(-3.6,0,.8)],["bench",Vector3(3.6,0,.8)]]
const EXCHANGE_IN:=[["dispatch",Vector3(0,0,-2.8)],["stall",Vector3(3.7,0,-2.7)],["stall",Vector3(-3.7,0,-2.7)],["bench",Vector3(-3.7,0,1.3)]]
static func prop(world:Node3D,id:String,at:Vector3)->Node3D:
 var n:=Kit.prop(world,"civic_"+id,at,1.0,0.0,"cloudgrove_civic")
 if n!=null:
  n.remove_meta("capital_environment_id")
  n.set_meta("civic_asset",id)
 return n
static func place(world:Node3D,layout:Array,c:Vector3)->void:
 for row in layout:
  var size:Vector3=SIZES[row[0]]
  var at:Vector3=c+row[1]
  if prop(world,row[0],at)!=null:world._collider(at+Vector3(0,size.y*.5,0),size)
static func decorate(world:Node3D,c:Vector3,commons:bool)->void:
 place(world,COMMONS_OUT if commons else EXCHANGE_OUT,c)
static func furnish(world:Node3D,c:Vector3,commons:bool)->void:
 place(world,COMMONS_IN if commons else EXCHANGE_IN,c)
