extends Node3D
## Domestic garden scenes. Local cosmetic routes, not player housing or peer entities.
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/hero.gd")
const Daily=preload("res://scripts/town_daily_life.gd")
const Model=preload("res://scripts/lebellia_environment.gd")
const Models=preload("res://scripts/capital_species_3d.gd")
const Pose=preload("res://scripts/civic_performance.gd")
const Pixel=preload("res://scripts/pixel.gd")
# [id, title, x,z, style, caretaker art, visitor art]
const COURTS={
 "chimecross":["seedhome","Sweetseed Courtyard",-11,16,"orchard","farmer","gatherer"],
 "lebellia":["linenhome","Silk & Lily Court",-38,-36,"linen","npc_lebellia_skip","merchant"],
 "cloudgrove":["windhome","Windflower Homes",-29,-3.5,"wind","owl_wayfinder","owl_archivist"],
 "willowmere":["reedhome","Reed Hearth Garden",-4,-14,"reed","turtle_orra_work","turtle_talla"],
 "underroot":["glowhome","Glowpot Courtyard",-4,7,"glow","npc_underroot_fen","npc_underroot_pip"]
}
# Reuse actual Blender-rendered directional citizens, not legacy flat preview art.
const COURT_MODELS={
 "chimecross":["roam_farmer","roam_gatherer","roam_brewer"],
 "lebellia":["roam_npc_lebellia_skip","roam_merchant","roam_owl_archivist"],
 "cloudgrove":["roam_owl_wayfinder","roam_owl_archivist","roam_var_owl_snow"],
 "willowmere":["roam_var_turtle_olive","roam_turtle_talla","roam_turtle_bracken"],
 "underroot":["roam_var_rat_cocoa","roam_var_frog_moss","roam_var_rat_silver"]
}
var region:=""
var lite_mode:=false
var viewer:Node3D
var hud:Node
var mats:Array[StandardMaterial3D]=[]
var residents:Array[Sprite3D]=[]
var idle:Array[Texture2D]=[]
var walk_frames:Array=[]
var cloth:Array[Node3D]=[]
var cloth_base:Array[float]=[]
var clock:=0.0
var elapsed:=0.0
static func attach(parent:Node3D,id:String,lite:bool,player:Node3D=null,options:Node=null)->Node3D:
	if not COURTS.has(id):return null
	var key:="DomesticCourt_"+id
	var old:=parent.get_node_or_null(key) as Node3D
	if old!=null:return old
	var n=load("res://scripts/town_domestic_courts.gd").new()
	n.name=key
	n.region=id;n.lite_mode=lite;n.viewer=player;n.hud=options
	n.position=Daily.CENTRES[id]+Vector3(COURTS[id][2],0,COURTS[id][3])
	parent.add_child(n)
	n.build()
	n.set_process(is_instance_valid(player))
	return n
func box(at:Vector3,size:Vector3,i:int)->MeshInstance3D:
	var n:=P.box(self,at,size,mats[i])
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n
func cyl(at:Vector3,a:float,b:float,h:float,i:int)->MeshInstance3D:
	var n:=P.cylinder(self,at,a,b,h,mats[i],7)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n
func planter(at:Vector3,kind:String)->void:
	box(at+Vector3(0,.14,0),Vector3(.83,.28,.72),0)
	box(at+Vector3(0,.29,0),Vector3(.70,.055,.59),1)
	for j in (2 if lite_mode else 3):
		var x:float=(j-1)*.23
		var h:float=.23+.06*j
		if kind=="glow":
			cyl(at+Vector3(x,.32+h*.5,0),.035,.055,h,2)
			cyl(at+Vector3(x,.32+h,0),.04,.13,.10,3)
		elif kind=="reed":
			var stem:=box(at+Vector3(x,.32+h*.5,0),Vector3(.045,h,.04),2)
			stem.rotation.z=.12*(j-1)
			box(at+Vector3(x,.32+h,0),Vector3(.045,.16,.05),3)
		else:
			cyl(at+Vector3(x,.32+h*.5,0),.035,.055,h,2)
			cyl(at+Vector3(x,.32+h,0),.07,.13,.12,4 if kind=="wind" else 3)
func resident(sheet:String,visitor:bool)->void:
	var s:=Sprite3D.new()
	s.name="Neighbor" if visitor else "Caretaker"
	s.position=Vector3(1.02,0,.20) if visitor else Vector3(-.65,0,.81)
	s.pixel_size=H.PIXEL
	s.offset=Vector2(0,H.CELL/2.0-H.FEET)
	s.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var model_id:String=COURT_MODELS[region][residents.size()]
	var f:Texture2D=Models.frame(model_id,0,0)
	s.texture=f if f!=null else H.sheet_frame(sheet,0,0)
	add_child(s)
	if f!=null:Models.attach(s,model_id)
	s.pixel_size=.0195
	s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.set_meta("court_sheet",sheet)
	residents.append(s);idle.append(s.texture)
	var routes:Array=[]
	for direction in ([] if visitor else [Pixel.dir_from(Vector2(1,0)),Pixel.dir_from(Vector2(-1,0))]):
		var frames:Array[Texture2D]=[]
		for j in [4,5,7,8]:
			var t:Texture2D=Models.frame(model_id,direction,j)
			frames.append(t if t!=null else H.sheet_frame(sheet,direction,j))
		routes.append(frames)
	walk_frames.append(routes)
func build()->void:
	for i in Daily.COLORS[region].size():mats.append(P.material(Color(Daily.COLORS[region][i]),.14 if i==3 else 0.0))
	var row:Array=COURTS[region]
	var kind:String=row[4]
	box(Vector3(0,.025,0),Vector3(2.9,.04,2.4),1)
	# Replace the primitive back-edge trellis and planters with one authored
	# composition. Same reserved court footprint, clear public approach.
	var theme:String={"orchard":"woodland","linen":"royal","wind":"sky","reed":"marsh","glow":"root"}[kind]
	var garden:=Model.prop(self,"court_"+theme,Vector3.ZERO,1.0,0.0,"storybook_courts")
	if garden!=null:
		garden.remove_meta("capital_environment_id")
		garden.set_meta("storybook_court",theme)
	else:
		# Back-edge trellis with clear approach, no collision or service authority.
		for x in [-1.26,1.26]:
			cyl(Vector3(x,.62,-.90),.045,.065,1.24,0)
		box(Vector3(0,1.23,-.90),Vector3(2.65,.085,.11),0)
		planter(Vector3(-.79,0,-.43),kind)
		planter(Vector3(.30,0,-.43),kind)
	match kind:
		"linen","wind":
			if garden!=null:box(Vector3(0,1.19,-.84),Vector3(1.45,.035,.035),0)
			for j in (2 if lite_mode else 4):
				var f:=box(Vector3(-.54+j*.36,.99,-.82),Vector3(.28,.36,.04),4 if j%2==0 else 3)
				cloth.append(f);cloth_base.append(f.rotation.z)
		"orchard":
			if garden==null:
				for x in [-1.03,-.72]:cyl(Vector3(x,.15,.34),.13,.16,.30,0)
				cyl(Vector3(-1.03,.32,.34),.10,.13,.10,3)
		"reed":
			if garden==null:
				for x in [-.8,-.4]:box(Vector3(x,.12,.28),Vector3(.29,.24,.35),2)
				box(Vector3(-.6,.28,.28),Vector3(.12,.05,.44),3)
		"glow":
			if garden==null:
				for x in [-.75,-.35]:
					cyl(Vector3(x,.17,.28),.10,.14,.34,0)
					cyl(Vector3(x,.39,.28),.07,.12,.13,3)
	if not lite_mode and garden==null:
		box(Vector3(1.05,.21,-.45),Vector3(.43,.42,.38),0)
		box(Vector3(1.05,.46,-.45),Vector3(.47,.08,.42),1)
	resident(row[5],false)
	if not lite_mode:
		resident(row[6],true)
		var visitor_sheet:String={"chimecross":"brewer","lebellia":"owl_archivist","cloudgrove":"farmer","willowmere":"turtle_bracken","underroot":"npc_underroot_orrin"}[region]
		# A seated/standing conversational visitor stays at the left margin.
		resident(visitor_sheet,true)
		residents[2].name="VisitingNeighbor"
		residents[2].position=Vector3(-1.12,0,.18)
		residents[2].set_meta("storybook_visitor",true)
	var l:=Label3D.new()
	l.text=row[1]
	l.font_size=26;l.pixel_size=.005
	l.position=Vector3(0,1.80,0)
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.visibility_range_end=6.0
	add_child(l)
# 12-second routine: pause, walk, pause, return. No pathfinding or simulation changes.
func sample(seconds:float)->Vector2:
	var phase:=fposmod(seconds,12.0)
	if phase<3.0:return Vector2(-.65,0)
	if phase<6.0:return Vector2(lerpf(-.65,.65,(phase-3.0)/3.0),1)
	if phase<9.0:return Vector2(.65,0)
	return Vector2(lerpf(.65,-.65,(phase-9.0)/3.0),-1)
func tick(seconds:float,reduced:bool)->void:
	var s:=sample(seconds) if not reduced else Vector2(-.65,0)
	residents[0].position.x=s.x
	residents[0].texture=idle[0] if s.y==0 else walk_frames[0][0 if s.y>0 else 1][posmod(int(seconds*5.0),4)]
	for i in range(1,residents.size()):
		var actor:=residents[i]
		if reduced:
			actor.texture=idle[i]
			actor.set_meta("civic_activity",0)
		else:
			Pose.apply(actor,str(actor.get_meta("court_sheet")),Pose.conversation(seconds,1,i-1,true))
	for i in cloth.size():cloth[i].rotation.z=cloth_base[i]+(0.0 if reduced else .08*sin(seconds*.75+i))
func _process(delta:float)->void:
	clock+=delta;elapsed+=delta
	if elapsed<.2:return
	elapsed=0
	var reduced:bool=is_instance_valid(hud) and bool(hud.get("access_motion"))
	if not reduced and is_instance_valid(viewer) and global_position.distance_squared_to(viewer.global_position)>225:return
	tick(clock,reduced)
