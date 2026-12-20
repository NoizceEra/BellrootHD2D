extends Node3D
## Twelve civic pockets, one per capital ward; no new network, collision or economy authority.
const P=preload("res://scripts/underroot/props.gd")
const StaticBatch=preload("res://scripts/static_batch.gd")
const H=preload("res://scripts/hero.gd")
const CivicPose=preload("res://scripts/civic_performance.gd")
const CENTER:=Vector3(420,0,0)
# ward, title, local position, resident, costume, work, speech, palette accent
const WARDS=[
 ["crown","Council Dispatch",Vector2(-6,-37),"Ilex","ilex","seal","Every petition gets a place on the council table.","be905c"],
 ["archive","Illuminators' Desk",Vector2(-41,-38),"Sapphira","sapphira","books","We illuminate the margins so another reader can find their way.","8d7fb6"],
 ["guild","Apprentice Assembly",Vector2(35,-38),"Tern","tern","tools","A guild begins with a neighbor willing to teach.","649b9b"],
 ["market","Spice & Seed Stall",Vector2(-38,-6),"Anise","anise","produce","These seeds came from three kingdoms in one basket.","d58d62"],
 ["artisan","Brass & Glass Bench",Vector2(35,-6),"Flint","flint","glass","The finest glass is made slowly, with a steady flame.","cba45e"],
 ["garden","Orchid Conservatory",Vector2(-40,39),"Roselle","roselle","garden","The capital keeps a garden for every branch of the tree.","8ab46d"],
 ["transit","Wayfarer Post",Vector2(-6,33),"Swift","swift","parcels","Letters travel farther than their writers sometimes can.","6da6ad"],
 ["lodge","Guest Tea Terrace",Vector2(35,34),"Myrtle","myrtle","tea","There is always another cup for someone on the road.","c27b83"],
 ["embassy","Charter Pavilion",Vector2(-61,6),"Yarrow","yarrow","flags","Every kingdom has its own greeting. We learn them all.","9982bd"],
 ["exchange","Freight Ledger",Vector2(61,6),"Cask","cask","freight","Count the crates twice; the roads deserve honest traders.","bc9b64"],
 ["watch","Frontier Chart Desk",Vector2(-6,-59),"Rime","rime","survey","An empty spot on a map is a question, not an answer.","869eae"],
 ["commons","Public Story Circle",Vector2(-6,59),"Bramblette","bramblette","story","Tell a tale from home and the city becomes a little larger.","9aaa69"]
]
const NOTICES=[["Council notice","Visitors may read petitions in the Hall of the Crown. Steward Talla keeps the city's official council business."],["Archive notice","The Rootsong Reading Hall preserves conflicting accounts. Archivist Luma can direct travelers to the local records."],["Guild notice","The Charter Hall welcomes visitors. Marshal Reed handles guild services; the academy courtyard is for apprentices."],["Market notice","Saffron Exchange keeps the trade weights. Merchant Bracken is the market guide."],["Craft notice","The Glassbell Foundry displays apprentice patterns. Artificer Finch can explain the city's crafting services."],["Garden notice","Petalglass Conservatory preserves gifts from other gardens. Ask Keeper Moss about the seasonal festival."],["Travel notice","Wayfarer Pip handles routes to the known world. The outer roads have signposts at each gate."],["Hearth notice","The Hearthroot Inn offers shelter. Tamer Aster tends the capital's Chorling services."],["Embassy notice","Visitors from different kingdoms may disagree without surrendering their records. Envoy Bramble keeps the charter desk."],["Freight notice","Quartermaster Sedge records caravan manifests. Check the destination before leaving the capital."],["Survey notice","Scout Mica keeps the frontier reports. The Deepbark survey seal does not replace an authorized Underroot charter."],["Commons notice","This public circle welcomes stories from every kingdom. Host Fern greets visitors near the southern commons."]]
var lite_mode:=false
var viewer:Node3D
var hud:Node
var actors:Array[Sprite3D]=[]
var frames:Array=[]
var models:Array[Node3D]=[]
var flags:Array[Node3D]=[]
var mats:Array[StandardMaterial3D]=[]
var elapsed:=0.0
var clock:=0.0
static func attach(parent:Node3D,lite:bool,player:Node3D=null,options:Node=null)->Node3D:
	var old:=parent.get_node_or_null("CapitalWardLife") as Node3D
	if old!=null:return old
	var n=load("res://scripts/lebellia_ward_life.gd").new()
	n.name="CapitalWardLife";n.lite_mode=lite;n.viewer=player;n.hud=options
	n.position=CENTER
	parent.add_child(n);n.build()
	n.add_to_group("capital_ward_life")
	n.set_process(is_instance_valid(player))
	return n
func box(p:Node3D,at:Vector3,size:Vector3,i:int)->MeshInstance3D:
	var n:=P.box(p,at,size,mats[i]);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n
func cyl(p:Node3D,at:Vector3,a:float,b:float,h:float,i:int)->MeshInstance3D:
	var n:=P.cylinder(p,at,a,b,h,mats[i],8);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n
func table(p:Node3D)->void:
	for x in [-.42,.42]:box(p,Vector3(x,.25,-.36),Vector3(.14,.50,.48),0)
	box(p,Vector3(0,.54,-.36),Vector3(1.10,.12,.66),1)
func display(p:Node3D,kind:String)->void:
	box(p,Vector3(0,.035,0),Vector3(2.6,.05,2.0),1)
	# The rear ornament is deliberately slender; the civic avenue stays open.
	for x in [-1.10,1.10]:cyl(p,Vector3(x,.72,-.78),.035,.065,1.44,0)
	box(p,Vector3(0,1.45,-.78),Vector3(2.28,.08,.11),3)
	var f:=box(p,Vector3(0,1.18,-.78),Vector3(.55,.46,.045),2)
	f.set_meta("mover",true) # tick rotates flags; join opt-out
	flags.append(f)
	# Authored three-dimensional work display stays within the original reserved pocket.
	preload("res://scripts/lebellia_environment.gd").prop(p,"ward_"+kind,Vector3(0,0,-.36),.95)

	if not lite_mode:
		cyl(p,Vector3(-1.04,.15,.34),.13,.17,.30,0)
		cyl(p,Vector3(-1.04,.31,.34),.09,.14,.06,4)
func build()->void:
	for row in WARDS:
		mats=[P.material(Color("594953")),P.material(Color("bca483")),P.material(Color(row[7])),P.material(Color("e5cf97")),P.material(Color("709660"))]
		var p:=Node3D.new();p.name="Ward_"+row[0];p.position=Vector3(row[2].x,0,row[2].y)
		add_child(p);display(p,row[5])
		var model_id:String=row[4]
		var PixelModels:=preload("res://scripts/capital_species_3d.gd")
		var rat:bool=not PixelModels.rat_model(model_id).is_empty()
		var sheet:Texture2D
		if not rat:sheet=load("res://art/capital_wards/"+model_id+".png") as Texture2D
		var a:=Sprite3D.new();a.name="Citizen";a.position=Vector3(.52,0,.57)
		a.pixel_size=H.PIXEL;a.offset=Vector2(0,H.CELL/2.0-H.FEET)
		a.billboard=BaseMaterial3D.BILLBOARD_ENABLED;a.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var poses:Array[AtlasTexture]=[]
		for j in 4:
			var f:=PixelModels.frame(model_id,0,j) if rat else null
			if f==null and not rat:
				f=AtlasTexture.new();f.atlas=sheet;f.region=Rect2(j*80,0,80,80)
			poses.append(f)
		a.texture=poses[0];p.add_child(a);actors.append(a);frames.append(poses)
		models.append(PixelModels.attach(a,model_id))
		for j in 4:
			var rendered:=PixelModels.frame(row[4],0,j)
			if rendered!=null:poses[j]=rendered
		a.texture=poses[0]
		var l:=Label3D.new();l.text=row[3]+" — "+row[1];l.position=Vector3(0,1.87,0)
		l.font_size=25;l.pixel_size=.005;l.billboard=BaseMaterial3D.BILLBOARD_ENABLED;l.visibility_range_end=6.0
		p.add_child(l)
		# Two small ward-coloured pennants above the existing display, within its footprint.
		for side in [-1,1]:
			box(p,Vector3(side*.70,1.32,-.80),Vector3(.24,.27,.04),2)
			box(p,Vector3(side*.70,1.18,-.80),Vector3(.24,.035,.045),3)
		# Public ward notice, in the existing civic footprint.
		box(p,Vector3(-.66,.45,.56),Vector3(.08,.90,.08),0)
		box(p,Vector3(-.66,.90,.56),Vector3(.58,.40,.08),3)
		box(p,Vector3(-.66,.90,.61),Vector3(.48,.30,.015),1)
		# Draw-call ratchet (opt wave 36): 11 static range-62 prims in 4
		# materials per ward join to 4 cells; flag mover (meta), GLB
		# display, citizen sprite and label stay untouched.
		StaticBatch.join_kit_landmarks(p,0,true,40.0 if lite_mode else 62.0,6.0)
func tick(seconds:float,reduced:bool)->void:
	for i in actors.size():
		if not reduced and is_instance_valid(viewer) and actors[i].global_position.distance_squared_to(viewer.global_position)>225:continue
		var actor:=actors[i]
		if reduced:
			actor.texture=frames[i][0];actor.set_meta("civic_activity",0)
		else:
			var facing_visitor:=-1
			if is_instance_valid(viewer):
				var offset:=viewer.global_position-actor.global_position
				if offset.length_squared()<=5.0625 and offset.length_squared()>.0025:
					facing_visitor=Pixel.dir_from(Vector2(offset.x,offset.z))
			CivicPose.apply(actor,str(WARDS[i][4]),CivicPose.work(seconds,i,5,facing_visitor))

		flags[i].rotation.z=0.0 if reduced else .065*sin(seconds*.8+i)
func _process(delta:float)->void:
	clock+=delta;elapsed+=delta
	if elapsed<.2:return
	elapsed=0
	tick(clock,is_instance_valid(hud) and bool(hud.get("access_motion")))
static func spot(i:int)->Vector3:
	var v:Vector2=WARDS[i][2]
	return CENTER+Vector3(v.x+.52,0,v.y+.57)
static func nearby(game:Node)->int:
	if not is_instance_valid(game.player) or not game.player.alive or game.in_combat() or game.dungeon.inside():return -1
	# Only active streamed capital owns these residents.
	if game.get_tree().get_nodes_in_group("capital_ward_life").is_empty():return -1
	for i in WARDS.size():
		if game.player.global_position.distance_to(spot(i))<=.82:return i
	return -1
static func notice_spot(i:int)->Vector3:
	var v:Vector2=WARDS[i][2]
	return CENTER+Vector3(v.x-.66,0,v.y+.56)
static func notice_nearby(game:Node)->int:
	if not is_instance_valid(game.player) or not game.player.alive or game.in_combat() or game.dungeon.inside():return -1
	if game.get_tree().get_nodes_in_group("capital_ward_life").is_empty():return -1
	for i in WARDS.size():
		if game.player.global_position.distance_to(notice_spot(i))<=.65:return i
	return -1
static func prompt(game:Node)->String:
	var i:=nearby(game)
	if i>=0:return "[E]  Speak to "+WARDS[i][3]
	i=notice_nearby(game)
	return "[E]  Read "+NOTICES[i][0] if i>=0 else ""
static func interact(game:Node)->bool:
	var i:=nearby(game)
	if i>=0:
		var line:String=WARDS[i][3]+": "+WARDS[i][6]
		# Chapter III depth: first talk records the resident's oral
		# history, later talks carry after-gated ward errands
		# (ch3_lebellia_depth). Solo only; shared sessions keep
		# presentation-only speech, mirroring game.ch45_talk_line.
		var shared:Variant=game.get("shared_presence")
		if not (is_instance_valid(shared) and (shared.connected or shared.connecting or shared.home_active())):
			var depth=preload("res://scripts/ch3_lebellia_depth.gd")
			var before:Dictionary=game.flags.duplicate(true)
			var result:Dictionary=depth.converse(game.flags,str(WARDS[i][0]))
			if result.changed:
				if not game.save_game():
					game.flags=before
					game.hud.toast("The conversation could not be saved.")
				else:
					if result.testimony:
						game.sfx.play("quest")
						game.hud.toast("An oral history was recorded in your journal")
					if str(result.line)!="":line+="\n\n"+str(result.line)
		game.say(line)
		return true
	i=notice_nearby(game)
	if i<0:return false
	game.say(NOTICES[i][1])
	return true
