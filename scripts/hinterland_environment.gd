extends RefCounted
## Heritage scenery occupies established scenic footprints, never controls gameplay.
const Model=preload("res://scripts/lebellia_environment.gd")
const DISTRICTS={"chimecross":["root_bell","seed_press","root_bench"],"cloudgrove":["sail_wheel","star_armillary","cloud_mooring"],"willowmere":["reed_basin","shell_fountain","tide_tea"]}
const WAGONS={"chimecross":"home","cloudgrove":"sky","willowmere":"fen"}
static func add(parent:Node3D,id:String,at:Vector3,scale_factor:float=1.0)->Node3D:
	var n:=Model.prop(parent,id,at,scale_factor,0.0,"hinterland_environment")
	if n==null:return null
	n.set_meta("hinterland_environment_id",id)
	n.remove_meta("capital_environment_id")
	for mesh in n.find_children("*","MeshInstance3D",true,false):
		mesh.visibility_range_end=40.0 if preload("res://scripts/lite.gd").on() else 62.0
	return n
