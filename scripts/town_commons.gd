extends Node3D
## Small public gathering places, decorative local actors (never network peers).
const P=preload("res://scripts/underroot/props.gd")
const Hero=preload("res://scripts/hero.gd")
const Daily=preload("res://scripts/town_daily_life.gd")
const Hospitality=preload("res://scripts/hospitality_detail.gd")
const Models=preload("res://scripts/capital_species_3d.gd")
const CivicPose=preload("res://scripts/civic_performance.gd")
# [id,title,style,x,z,first sheet,second sheet]
const PLACES={
 "chimecross":[["produce","Orchard Exchange","produce",-10,-15,"farmer","merchant"],["porch","Patchwork Court","cloth",-17,3,"brewer","gatherer"]],
 "lebellia":[["salon","Poetry Circle","books",-54,-19,"owl_archivist","npc_lebellia_skip"],["bazaar","Festival Bazaar","produce",54,18,"merchant","turtle_bracken"]],
 "cloudgrove":[["netters","Netters' Tea","tea",-25,0,"owl_wayfinder","gatherer"],["ribbons","Wind Ribbon Court","ribbons",101,-7,"owl_archivist","farmer"]],
 "willowmere":[["tea","Reedbank Tea Circle","tea",-4,-9,"turtle_talla","turtle_bracken"],["garden","Floating Garden Exchange","garden",4,-9,"turtle_orra_work","turtle_hesh_work"]],
 "underroot":[["supper","Surveyors' Supper","tea",-10,8,"npc_underroot_fen","gatherer"],["lights","Lantern Circle","lantern",10,8,"npc_underroot_pip","npc_underroot_vale"]]
}
const STAGES={"chimecross":["porch","woodland"],"lebellia":["salon","royal"],"cloudgrove":["ribbons","sky"],"willowmere":["tea","marsh"],"underroot":["lights","root"]}
# Use actual dimensional citizen atlases. Keep service identities and actor counts.
const ART={
 "chimecross":["roam_farmer","roam_merchant","roam_brewer","roam_gatherer"],
 "lebellia":["roam_owl_archivist","roam_npc_lebellia_skip","roam_merchant","roam_turtle_bracken"],
 "cloudgrove":["roam_owl_wayfinder","roam_var_owl_snow","roam_owl_archivist","roam_var_owl_umber"],
 "willowmere":["roam_turtle_talla","roam_turtle_bracken","roam_var_turtle_olive","roam_var_turtle_coral"],
 "underroot":["roam_var_rat_cocoa","roam_var_frog_moss","roam_var_rat_silver","roam_var_frog_plum"]
}
var instrument:Node3D
var performer:Sprite3D
var stage:Node3D
var instrument_origin:=Vector3.ZERO
var region:=""
var lite_mode:=false
var viewer:Node3D
var hud:Node
var actors:Array[Sprite3D]=[]
var poses:Array=[]
var flags:Array[Node3D]=[]
var flag_rotations:Array[float]=[]
var mats:Array[StandardMaterial3D]=[]
var clock:=0.0
var accumulator:=0.0
static func attach(parent:Node3D,id:String,lite:bool,player:Node3D=null,options:Node=null)->Node3D:
	if not PLACES.has(id):return null
	var node_id:="TownCommons_"+id
	var old:=parent.get_node_or_null(node_id) as Node3D
	if old!=null:return old
	var n=load("res://scripts/town_commons.gd").new()
	n.name=node_id
	n.position=Daily.CENTRES[id]
	n.region=id
	n.lite_mode=lite
	n.viewer=player
	n.hud=options
	parent.add_child(n)
	n.build()
	n.set_process(is_instance_valid(player))
	return n
func box(p:Node3D,at:Vector3,size:Vector3,i:int)->MeshInstance3D:
	var n:=P.box(p,at,size,mats[i])
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n
func cyl(p:Node3D,at:Vector3,a:float,b:float,h:float,i:int)->MeshInstance3D:
	var n:=P.cylinder(p,at,a,b,h,mats[i],7)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n
func canopy(p:Node3D)->void:
	var theme:String=Hospitality.GARDEN_THEME[region]
	if Hospitality.architecture(p,"canopy_"+theme,Vector3.ZERO)==null:
		for x in [-.64,.64]:
			cyl(p,Vector3(x,.61,-.26),.035,.05,1.22,0)
		box(p,Vector3(0,1.24,-.26),Vector3(1.40,.07,.64),4)

func make_place(p:Node3D,style:String,id:String)->void:
	# Ground textile marks an occupied pocket without changing physics.
	box(p,Vector3(0,.022,0),Vector3(1.50,.035,1.12),1)
	if style in ["produce","cloth","ribbons"]:canopy(p)
	var model_id:String=Hospitality.COMMONS[region][id]
	Hospitality.prop(p,model_id,Vector3.ZERO)
	Hospitality.garden(p,region,lite_mode)
	# A low ornamental lantern on the rear margin, outside the citizen positions.
	var lantern:=preload("res://scripts/lebellia_environment.gd").prop(p,"lantern_pair",Vector3(.60,0,-.72),.58,0.0,"hospitality")
	if lantern!=null:
		lantern.remove_meta("capital_environment_id")
		lantern.set_meta("commons_lantern",true)

	if style in ["cloth","ribbons"]:
		for i in (2 if lite_mode else 4):
			var x:float=-.42+.28*i
			var fabric:=box(p,Vector3(x,.91,-.43),Vector3(.19,.53,.035),2 if i%2==0 else 3)
			flags.append(fabric);flag_rotations.append(fabric.rotation.z)
	if id in ["netters","supper"]:
		p.set_meta("civic_sound_style","dining")
		p.set_meta("dining_active",false)
		p.add_to_group("civic_sound_source")

	if not lite_mode:
		cyl(p,Vector3(0,.13,.47),.12,.15,.23,0)
func actor(p:Node3D,sheet:String,x:float,index:int)->void:
	var n:=Sprite3D.new()
	n.name="Citizen_"+str(index)
	n.position=Vector3(x,0,.10)
	n.pixel_size=Hero.PIXEL
	n.offset=Vector2(0,Hero.CELL/2.0-Hero.FEET)
	n.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	n.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var model_id:String=ART[region][(get_child_count()-1)*2+index]
	var f:Array[Texture2D]=[]
	for i in 4:
		var t:Texture2D=Models.frame(model_id,0,i)
		f.append(t if t!=null else Hero.sheet_frame(sheet,0,i))
	n.texture=f[0]
	p.add_child(n)
	if Models.frame(model_id,0,0)!=null:Models.attach(n,model_id)
	n.pixel_size=.0195
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("civic_sheet",sheet)
	n.set_meta("civic_side",index)
	n.set_meta("civic_place",get_child_count()-1)
	f[0]=n.texture
	actors.append(n);poses.append(f)
func build()->void:
	for i in Daily.COLORS[region].size():mats.append(P.material(Color(Daily.COLORS[region][i]),.16 if i==3 else 0.0))
	for row in PLACES[region]:
		var p:=Node3D.new()
		p.name="Gather_"+str(row[0])
		p.position=Vector3(row[3],0,row[4])
		add_child(p)
		make_place(p,row[2],row[0])
		actor(p,row[5],.91,0)
		if not lite_mode:actor(p,row[6],-.91,1)
		if str(row[0])==str(STAGES[region][0]):
			stage=p
			performer=p.get_node("Citizen_0")
			instrument=preload("res://scripts/lebellia_environment.gd").prop(p,str(STAGES[region][1]),Vector3(.48,.02,.40),.90,0.0,"civic_instruments")
			if instrument!=null:
				instrument.remove_meta("capital_environment_id")
				instrument.set_meta("civic_instrument",str(STAGES[region][1]))
				instrument_origin=instrument.position
				p.set_meta("civic_sound_style","performance_"+str(STAGES[region][1]))
				p.set_meta("performance_active",false)
				p.add_to_group("civic_sound_source")

		var l:=Label3D.new()
		l.text=row[1]
		l.font_size=24
		l.pixel_size=.005
		l.position=Vector3(0,1.78,0)
		l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		l.visibility_range_end=5.0
		p.add_child(l)
func tick(seconds:float,reduced:bool)->void:
	for i in actors.size():
		var a:=actors[i]
		if not reduced and is_instance_valid(viewer) and a.global_position.distance_squared_to(viewer.global_position)>225:continue
		if reduced:
			a.texture=poses[i][0];a.set_meta("civic_activity",0)
		else:
			var sample:=CivicPose.conversation(seconds,int(a.get_meta("civic_place")),int(a.get_meta("civic_side")),not lite_mode)
			CivicPose.apply(a,str(a.get_meta("civic_sheet")),sample)

	for gathering in get_children():
		if gathering.get_meta("civic_sound_style","")!="dining":continue
		var nearby:bool=not is_instance_valid(viewer) or viewer.global_position.distance_squared_to(gathering.global_position)<=225.0
		gathering.set_meta("dining_active",nearby and not reduced and fposmod(seconds,18.0)<7.0)
	# Short music intervals alternate with the existing conversation routine.
	if is_instance_valid(instrument):
		var active:bool=not reduced and fposmod(seconds,24.0)<7.0
		if is_instance_valid(viewer) and viewer.global_position.distance_squared_to(stage.global_position)>225.0:active=false
		stage.set_meta("performance_active",active)
		if active:
			CivicPose.apply(performer,str(performer.get_meta("civic_sheet")),Vector3i(5,posmod(int(seconds*3.0),4),1))
		instrument.position=instrument_origin
		instrument.rotation.z=.035*sin(seconds*5.0) if active else 0.0
	for i in flags.size():
		flags[i].rotation.z=flag_rotations[i]+(0.0 if reduced else .09*sin(seconds*.9+i))
func _process(delta:float)->void:
	clock+=delta;accumulator+=delta
	if accumulator<.2:return
	accumulator=0
	tick(clock,is_instance_valid(hud) and bool(hud.get("access_motion")))
