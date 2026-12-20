extends Node3D
## Regional cultural performances. Not a shared festival clock, equipment, or reward authority.
const P=preload("res://scripts/underroot/props.gd")
const StaticBatch=preload("res://scripts/static_batch.gd")
const H=preload("res://scripts/hero.gd")
const Daily=preload("res://scripts/town_daily_life.gd")
# [title, local x,z, tune, performer1, performer2, tradition]
const SHOWS={
 "chimecross":["Seedblossom Dance",-2,11,"seeddance","acorn_fiddler","seed_dancer","A harvest dance for seeds shared freely."],
 "lebellia":["Silk Chorus",38,36,"silkchorus","chorus_harpist","silk_dancer","A courtly song for the tree's many voices."],
 "cloudgrove":["Wind Ribbon Revel",-50,0,"windribbon","wind_flutist","ribbon_dancer","A ribbon dance honoring the returning wind."],
 "willowmere":["Reed & Lily Gathering",0,14,"reedlily","reed_piper","lily_dancer","A marsh melody welcoming boats home."],
 "underroot":["Glowlantern Vigil",0,8,"glowlantern","glow_drummer","lantern_dancer","A quiet lantern song for those below."]
}
var region:=""
var lite_mode:=false
var viewer:Node3D
var hud:Node
var mats:Array[StandardMaterial3D]=[]
var actors:Array[Sprite3D]=[]
var frames:Array=[]
var ornaments:Array[Node3D]=[]
var baseline:Array[float]=[]
var clock:=0.0
var elapsed:=0.0
static func attach(parent:Node3D,id:String,lite:bool,player:Node3D=null,options:Node=null)->Node3D:
	if not SHOWS.has(id):return null
	var key:="RegionalFestival_"+id
	var old:=parent.get_node_or_null(key) as Node3D
	if old!=null:return old
	var n=load("res://scripts/regional_festivals.gd").new()
	n.name=key;n.region=id;n.lite_mode=lite;n.viewer=player;n.hud=options
	n.position=Daily.CENTRES[id]+Vector3(SHOWS[id][1],0,SHOWS[id][2])
	parent.add_child(n)
	n.add_to_group("regional_festivals")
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
	var n:=P.cylinder(self,at,a,b,h,mats[i],8)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n
func performer(id:String,x:float)->void:
	var sheet:=load("res://art/festival/"+id+".png") as Texture2D
	var actor:=Sprite3D.new()
	actor.name=id
	actor.position=Vector3(x,.08,0)
	actor.pixel_size=H.PIXEL
	actor.offset=Vector2(0,H.CELL/2.0-H.FEET)
	actor.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	actor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pose:Array[AtlasTexture]=[]
	for j in 4:
		var f:=AtlasTexture.new()
		f.atlas=sheet
		f.region=Rect2(j*80,0,80,80)
		pose.append(f)
	actor.texture=pose[0]
	add_child(actor);actors.append(actor);frames.append(pose)
	if region=="lebellia":preload("res://scripts/capital_species_3d.gd").attach(actor,id)
func build()->void:
	for i in Daily.COLORS[region].size():mats.append(P.material(Color(Daily.COLORS[region][i]),.15 if i==3 else 0.0))
	var row:Array=SHOWS[region]
	cyl(Vector3(0,.035,0),1.3,1.3,.07,0)
	cyl(Vector3(0,.08,0),1.17,1.17,.035,1)
	for x in [-1.05,1.05]:cyl(Vector3(x,.80,-.85),.045,.07,1.60,0)
	box(Vector3(0,1.6,-.85),Vector3(2.2,.08,.10),0)
	for j in (3 if lite_mode else 5):
		var x:float=-.8+j*(.8 if lite_mode else .4)
		var f:=box(Vector3(x,1.42,-.85),Vector3(.28,.3,.035),4 if j%2==0 else 3)
		f.set_meta("mover",true) # tick rotates ornaments; join opt-out
		ornaments.append(f);baseline.append(f.rotation.z)
	match region:
		"chimecross":
			for x in [-.95,.95]:cyl(Vector3(x,.19,.64),.17,.22,.30,2)
		"lebellia":
			for x in [-.95,.95]:
				cyl(Vector3(x,.24,.64),.07,.20,.42,3)
				box(Vector3(x,.49,.64),Vector3(.22,.15,.18),4)
		"cloudgrove":
			for x in [-.95,.95]:
				var vane:=box(Vector3(x,.43,.64),Vector3(.22,.45,.05),2)
				vane.set_meta("mover",true)
				ornaments.append(vane);baseline.append(vane.rotation.z)
		"willowmere":
			for x in [-.95,.95]:
				cyl(Vector3(x,.15,.64),.18,.22,.22,2)
				cyl(Vector3(x,.29,.64),.05,.15,.10,4)
		"underroot":
			for x in [-.95,.95]:
				cyl(Vector3(x,.18,.64),.15,.21,.28,0)
				cyl(Vector3(x,.37,.64),.10,.14,.22,3)
	if not lite_mode:
		for x in [-.42,.42]:box(Vector3(x,.16,.86),Vector3(.2,.14,.24),2)
	# Distinct regional instrument geometry, not a claim of animated hand playing.
	match region:
		"chimecross":
			cyl(Vector3(-.55,.21,.42),.18,.13,.30,0)
			var neck:=box(Vector3(-.55,.40,.42),Vector3(.07,.32,.08),1)
			neck.rotation.z=-.28
			box(Vector3(-.55,.39,.46),Vector3(.035,.34,.025),3)
		"lebellia":
			var post:=box(Vector3(-.77,.37,.42),Vector3(.06,.57,.09),0)
			post.rotation.z=-.2
			var arm:=box(Vector3(-.51,.40,.42),Vector3(.065,.57,.09),3)
			arm.rotation.z=.67
			box(Vector3(-.61,.17,.42),Vector3(.39,.075,.10),0)
			for x in [-.69,-.60,-.51]:box(Vector3(x,.31,.44),Vector3(.018,.25,.025),3)
		"cloudgrove":
			var flute:=cyl(Vector3(-.55,.35,.38),.035,.035,.55,3)
			flute.rotation.z=PI*.5
			for x in [-.70,-.55,-.40]:box(Vector3(x,.38,.38),Vector3(.03,.02,.03),0)
		"willowmere":
			for j in 3:cyl(Vector3(-.71+.13*j,.27,.42),.04,.04,.25+.08*j,1)
		"underroot":
			cyl(Vector3(-.55,.27,.42),.21,.25,.40,0)
			cyl(Vector3(-.55,.49,.42),.22,.22,.05,3)
			box(Vector3(-.55,.53,.42),Vector3(.37,.035,.04),1)
	performer(row[4],-.55)
	performer(row[5],.55)
	var l:=Label3D.new()
	l.text=row[0]
	l.font_size=26;l.pixel_size=.005
	l.position=Vector3(0,1.94,0)
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.visibility_range_end=7.0
	add_child(l)
	# Draw-call ratchet (opt wave 36): static range-62 stage prims join
	# per material; ornament movers (meta), performers, label untouched.
	StaticBatch.join_kit_landmarks(self,0,true,40.0 if lite_mode else 62.0,6.0)
func tick(seconds:float,reduced:bool)->void:
	for i in actors.size():
		var a:=actors[i]
		a.texture=frames[i][0 if reduced else posmod(int(seconds*2.5+i),4)]
		if region=="lebellia":preload("res://scripts/capital_species_3d.gd").pose(a,0,seconds+i,false,reduced,true)
		a.rotation.z=0 if reduced else .055*sin(seconds*2.4+i)
		a.position.y=.08 if reduced else .08+.035*(1.0+sin(seconds*3.0+i))
	for i in ornaments.size():ornaments[i].rotation.z=baseline[i]+(0 if reduced else .09*sin(seconds*.9+i))
func _process(delta:float)->void:
	clock+=delta;elapsed+=delta
	if elapsed<.2:return
	elapsed=0
	var reduced:bool=is_instance_valid(hud) and bool(hud.get("access_motion"))
	if not reduced and is_instance_valid(viewer) and global_position.distance_squared_to(viewer.global_position)>225:return
	tick(clock,reduced)
static func nearest(game:Node,radius:float)->Node3D:
	if not is_instance_valid(game.player) or not game.player.alive:return null
	var best:Node3D=null
	var distance:=radius
	for n in game.get_tree().get_nodes_in_group("regional_festivals"):
		var d:float=game.player.global_position.distance_to(n.global_position)
		if d<=distance:distance=d;best=n
	return best
static func music_key(game:Node)->String:
	var n:=nearest(game,5.5)
	return "festival_"+SHOWS[n.region][3] if n!=null and not game.in_combat() else ""
static func prompt(game:Node)->String:
	var n:=nearest(game,1.75)
	return "[E]  Enjoy "+SHOWS[n.region][0] if n!=null and not game.in_combat() else ""
static func interact(game:Node)->bool:
	var n:=nearest(game,1.75)
	if n==null or game.in_combat():return false
	game.say(SHOWS[n.region][0]+": "+SHOWS[n.region][6])
	return true
