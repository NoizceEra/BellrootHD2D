extends RefCounted
## Decorative meals only; no new items, rewards, services or collision authority.
const Model=preload("res://scripts/lebellia_environment.gd")
const COMMONS={"chimecross":{"produce":"market_woodland","porch":"meal_woodland"},"lebellia":{"salon":"poetry_table","bazaar":"market_royal"},"cloudgrove":{"netters":"meal_sky","ribbons":"meal_sky"},"willowmere":{"tea":"meal_marsh","garden":"market_marsh"},"underroot":{"supper":"meal_root","lights":"lantern_pair"}}
const ROOMS={"inn":"woodland","perch":"sky","willow_reedmarket":"marsh","lebellia_hearth":"royal","lodge_marsh":"marsh","lodge_amber":"amber","lodge_glass":"glass","lodge_ember":"ember","lodge_star":"star","lodge_root":"root"}
static func prop(parent:Node3D,id:String,at:Vector3)->Node3D:
	var n:=Model.prop(parent,id,at,1.0,0.0,"hospitality")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("hospitality_model",id)
	return n
static func room(world:Node,id:String,at:Vector3)->bool:
	if not ROOMS.has(id):return false
	var n:=prop(world,"inn_"+str(ROOMS[id]),at)
	if n==null:return false
	# Same physical tabletop envelope as Interiors._table.
	world._collider(at+Vector3(0,.5,0),Vector3(1.6,1,1.0))
	return true

static func lodging_model(world:Node,id:String,at:Vector3,kind:String)->bool:
	if not ROOMS.has(id):return false
	var theme:String=ROOMS[id]
	var asset:String="bed_"+theme if kind=="bed" else ("window_arched" if theme=="royal" or theme=="sky" else ("window_wood" if theme in ["woodland","marsh","amber"] else "window_stone"))
	var n:=Model.prop(world,asset,at,1.0,0.0,"hospitality_lodgings")
	if n==null:return false
	n.remove_meta("capital_environment_id");n.set_meta("lodging_model",asset)
	if kind=="bed":world._collider(at+Vector3(0,.25,0),Vector3(1.1,.5,2.0))
	return true
static func rug(world:Node,id:String,c:Vector3)->bool:
	if not ROOMS.has(id) or id=="lebellia_hearth":return false
	var n:=MeshInstance3D.new()
	n.name="LodgeWovenRug"
	var mesh:=PlaneMesh.new();mesh.size=Vector2(4.2,2.6);n.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.albedo_texture=load("res://art/hospitality_lodgings/rug_"+str(ROOMS[id])+".png")
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.roughness=1.0
	n.material_override=mat;n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=58.0;n.visibility_range_end_margin=6.0
	n.position=c+Vector3(0,.036,.3);world.add_child(n)
	return true

const GARDEN_THEME={"chimecross":"woodland","lebellia":"royal","cloudgrove":"sky","willowmere":"marsh","underroot":"root"}
static func architecture(parent:Node3D,id:String,at:Vector3,yaw:float=0.0)->Node3D:
	var n:=Model.prop(parent,id,at,1.0,yaw,"hospitality_architecture")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("hospitality_architecture",id)
	return n
static func wall_details(world:Node,id:String,c:Vector3)->bool:
	if not ROOMS.has(id):return false
	var theme:String=ROOMS[id]
	# All new wall ornamentation is cosmetic and confined to wall margins.
	for x in [-1.8,1.8]:
		architecture(world,"shelf_"+theme,c+Vector3(x,1.9 if theme=="royal" else .94,-4.38))
		if theme!="royal":
			architecture(world,"panel_"+theme,c+Vector3(x,1.86,-4.38))
	if theme=="royal":
		for side in [-1.0,1.0]:
			architecture(world,"panel_"+theme,c+Vector3(side*5.91,1.02,.8),-side*PI/2.0)
	return true
static func garden(parent:Node3D,region:String,lite:bool)->void:
	var theme:String=GARDEN_THEME[region]
	# Rear edge of the existing public gathering pocket, clear of actor positions.
	architecture(parent,"garden_"+theme,Vector3(0,0,-.70))
	if not lite:
		architecture(parent,"garden_"+theme,Vector3(-.60,0,-.67))
