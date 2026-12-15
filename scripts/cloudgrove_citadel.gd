extends RefCounted
## Scenic reliefs below existing island decks; existing movement remains authoritative.
const Kit=preload("res://scripts/lebellia_environment.gd")
static func prop(world:Node3D,kind:String,at:Vector3,scale_vector:Vector3=Vector3.ONE)->Node3D:
	var n:=Kit.prop(world,"citadel_"+kind,at,1.0,0.0,"cloudgrove_citadel")
	if n!=null:
		n.scale=scale_vector
		n.remove_meta("capital_environment_id")
		n.set_meta("citadel_art",kind)
	return n
static func foundation(world:Node3D,center:Vector3,r:Rect2,index:int)->Node3D:
	var mid:=r.get_center()
	var kind:="cliff_crown" if index in [0,1,2,6,8,9] else "cliff_garden"
	return prop(world,kind,center+Vector3(mid.x,-.97,mid.y),Vector3(r.size.x*.98,1.0,r.size.y*.98))
static func archive(world:Node3D,center:Vector3)->Node3D:
	return prop(world,"archive_spire",center+Vector3(0,4.94,-30.9),Vector3(.8,1.0,.8))
