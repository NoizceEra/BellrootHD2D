extends RefCounted
## Scenic satellite islands, below all walkable routes. No new terrain authority.
const Model=preload("res://scripts/lebellia_environment.gd")
const ISLANDS=[
	["seedfall","waterfall",Vector3(-19,-3.0,27),.95,0.0],
	["pilgrim_bell","shrine",Vector3(13,-3.6,24),.9,.4],
	["nursery_bloom","garden",Vector3(-43,-4.0,11),1.05,.2],
	# The east side was later built over (Grand Academy, Lenswright lab, connectors, land to z~44), which left
	# these two inside or under that land at z=15..17. z=48 is the nearest open sky at least 3 units clear of it.
	["silverwind_veil","waterfall",Vector3(116,-4.0,48),1.2,-.2],
	["larkglass_bloom","garden",Vector3(132,-4.1,48),1.1,.3]
]
# Existing bridge indices, never alter rectangles or rails.
const BRIDGE_INDICES=[0,3,7,8,13,14]
static func dress(parent:Node3D,center:Vector3,bridges:Array,lite:bool)->void:
	for i in ISLANDS.size():
		if lite and i not in [0,2]:continue
		var row:Array=ISLANDS[i]
		var at:Vector3=center+row[2]
		var n:=Model.prop(parent,"sky_"+str(row[1]),at,float(row[3]),float(row[4]),"sky_isles")
		if n!=null:
			n.remove_meta("capital_environment_id")
			n.set_meta("sky_satellite",row[0])
			if row[1]=="waterfall":preload("res://scripts/cloudfall_flow.gd").attach(n,parent,lite)
	for i in BRIDGE_INDICES.size():
		if lite and i not in [0,5]:continue
		var idx:int=BRIDGE_INDICES[i]
		var r:Rect2=bridges[idx]
		var mid:=r.get_center()
		var along_x:=r.size.x>r.size.y
		var at:=center+Vector3(mid.x,-.20,r.end.y+.04) if along_x else center+Vector3(r.position.x-.04,-.20,mid.y)
		var n:=Model.prop(parent,"sky_swag",at,1.0,0.0 if along_x else -PI/2,"sky_isles")
		if n!=null:
			n.remove_meta("capital_environment_id")
			n.set_meta("sky_bridge_swag",idx)
	preload("res://scripts/cloudgrove_decor_wave2.gd").dress(parent,center,bridges,lite)
	preload("res://scripts/cloudgrove_props_wave2.gd").dress(parent,center,bridges,lite)
	preload("res://scripts/cloudgrove_story_props.gd").dress(parent,center,bridges,lite)

## Preserve the cloud sea while leaving windows around authored satellite islands.
static func cloud_gap(point:Vector2,radius:float,lite:bool)->bool:
	for i in ISLANDS.size():
		if lite and i not in [0,2]:continue
		var at:Vector3=ISLANDS[i][2]
		if point.distance_to(Vector2(at.x,at.z))<radius+3.2:return true
	return false
