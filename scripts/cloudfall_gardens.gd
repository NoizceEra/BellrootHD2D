extends RefCounted
## Island cliff art, with no interaction, collision, weather or save authority.
const Model=preload("res://scripts/lebellia_environment.gd")
# Local coordinates along the existing southern cliff edges, away from bridges.
const SITES=[
	["landing","cascade",Vector3(4.5,-.15,20.15)],
	["dewdrift","garden",Vector3(-51,-.15,3.15)],
	["windgarden","rill",Vector3(30,-.15,4.15)],
	["overlook","garden",Vector3(50,-.15,3.15)],
	["silverwind","cascade",Vector3(99,-.15,8.15)],
	# x=136: a connector strip now runs south through x=126..129, so the cliff face moved east of it.
	["larkglass","garden",Vector3(136,-.15,8.15)]
]
static func decorate(world:Node3D,center:Vector3,lite:bool)->void:
	for i in SITES.size():
		if lite and i not in [0,1,2]:continue
		var row:Array=SITES[i]
		var at:Vector3=center+row[2]
		var n:=Model.prop(world,"cloudfall_"+str(row[1]),at,1.0,0.0,"cloudfall_gardens")
		if n!=null:
			n.remove_meta("capital_environment_id")
			n.set_meta("cloudfall_site",row[0])
			if row[1]!="garden":preload("res://scripts/cloudfall_flow.gd").attach(n,world,lite)

## Leave small viewing windows in the cloud bank at active cliff features.
static func rim_gap(point:Vector2,center:Vector3,lite:bool)->bool:
	for i in SITES.size():
		if lite and i not in [0,1,2]:continue
		var at:Vector3=center+SITES[i][2]
		if absf(point.x-at.x)<2.55 and point.y>=at.z-.7 and point.y<=at.z+4.0:return true
	return false
