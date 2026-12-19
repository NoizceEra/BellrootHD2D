extends RefCounted
## Interior-only textile and heraldry; original physical room layout is unchanged.
const Model=preload("res://scripts/lebellia_environment.gd")
const CRESTS={"hearth":"lodge","guildhall":"guild","archive":"archive","court":"crown","exchangehall":"market","foundry":"artisan","conservatory":"garden","embassyhall":"embassy","freighthall":"exchange","observatory":"watch","posthouse":"transit"}
static func build(w:Node3D,id:String,c:Vector3)->void:
	var kind:=id.trim_prefix("lebellia_")
	var rug:=MeshInstance3D.new();rug.name="RoyalWovenRug"
	var plane:=PlaneMesh.new();plane.size=Vector2(3.2,4.6);rug.mesh=plane
	var mat:=StandardMaterial3D.new()
	mat.albedo_texture=load("res://art/royal_interiors/rug_"+kind+".png")
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.roughness=1.0
	rug.material_override=mat;rug.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rug.visibility_range_end=58.0;rug.visibility_range_end_margin=6.0
	rug.position=c+Vector3(0,.045,.2);w.add_child(rug)
	for x in [-1.8,1.8]:
		var crest:=Model.prop(w,"wardcrest_"+str(CRESTS[kind]),c+Vector3(x,1.03,-4.37),1.0,0.0,"royal_detail")
		if crest!=null:crest.set_meta("royal_room_crest",kind)
