extends Node3D
## Twelve civic pockets, one per capital ward; no new network, collision or economy authority.
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/hero.gd")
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
 ["embassy","Charter Pavilion",Vector2(-65,6),"Yarrow","yarrow","flags","Every kingdom has its own greeting. We learn them all.","9982bd"],
 ["exchange","Freight Ledger",Vector2(65,6),"Cask","cask","freight","Count the crates twice; the roads deserve honest traders.","bc9b64"],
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
	return n
func cyl(p:Node3D,at:Vector3,a:float,b:float,h:float,i:int)->MeshInstance3D:
	var n:=P.cylinder(p,at,a,b,h,mats[i],8);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	flags.append(f)
	match kind:
		"garden":
			for x in [-.64,.64]:
				cyl(p,Vector3(x,.19,-.35),.27,.31,.38,0)
				for j in (2 if lite_mode else 3):
					var dx:float=-.12+.12*j
					cyl(p,Vector3(x+dx,.53,-.35),.028,.05,.28,4)
					cyl(p,Vector3(x+dx,.71,-.35),.04,.11,.12,2)
		"freight":
			for x in [-.44,.44]:
				box(p,Vector3(x,.24,-.32),Vector3(.64,.48,.62),0)
				box(p,Vector3(x,.49,-.32),Vector3(.10,.05,.65),3)
			box(p,Vector3(-.44,.65,-.32),Vector3(.48,.30,.46),1)
		"story":
			for x in [-.68,.68]:
				box(p,Vector3(x,.16,-.35),Vector3(.40,.32,.55),0)
				box(p,Vector3(x,.35,-.35),Vector3(.46,.10,.60),2)
			cyl(p,Vector3(0,.27,-.35),.10,.21,.54,3)
			box(p,Vector3(0,.57,-.35),Vector3(.45,.075,.40),1)
		_:
			table(p)
			match kind:
				"seal":
					box(p,Vector3(-.23,.65,-.36),Vector3(.37,.045,.41),3)
					cyl(p,Vector3(.28,.75,-.36),.08,.11,.24,2)
				"books":
					for x in [-.33,0,.33]:
						box(p,Vector3(x,.65,-.36),Vector3(.20,.10,.36),2)
						box(p,Vector3(x,.72,-.36),Vector3(.18,.035,.33),3)
				"tools":
					for x in [-.3,0,.3]:
						box(p,Vector3(x,.65,-.36),Vector3(.09,.09,.38),0)
						box(p,Vector3(x,.71,-.23),Vector3(.23,.10,.12),3)
				"produce":
					for x in [-.32,0,.32]:
						cyl(p,Vector3(x,.72,-.36),.13,.10,.22,0)
						cyl(p,Vector3(x,.84,-.36),.06,.12,.10,2)
				"glass":
					for x in [-.32,0,.32]:
						cyl(p,Vector3(x,.76,-.36),.045,.11,.30,2)
				"parcels":
					for x in [-.27,.27]:
						box(p,Vector3(x,.75,-.36),Vector3(.39,.29,.45),0)
						box(p,Vector3(x,.90,-.36),Vector3(.065,.03,.46),3)
				"tea":
					cyl(p,Vector3(0,.77,-.36),.12,.17,.30,2)
					for x in [-.30,.30]:cyl(p,Vector3(x,.69,-.36),.08,.065,.15,3)
				"flags":
					for x in [-.35,.35]:
						cyl(p,Vector3(x,.87,-.36),.025,.035,.55,0)
						box(p,Vector3(x+.12,1.03,-.36),Vector3(.24,.24,.045),2 if x<0 else 3)
				"survey":
					box(p,Vector3(0,.65,-.36),Vector3(.86,.035,.48),3)
					for x in [-.24,.24]:box(p,Vector3(x,.68,-.36),Vector3(.04,.04,.38),0)
	if not lite_mode:
		cyl(p,Vector3(-1.04,.15,.34),.13,.17,.30,0)
		cyl(p,Vector3(-1.04,.31,.34),.09,.14,.06,4)
func build()->void:
	for row in WARDS:
		mats=[P.material(Color("594953")),P.material(Color("bca483")),P.material(Color(row[7])),P.material(Color("e5cf97")),P.material(Color("709660"))]
		var p:=Node3D.new();p.name="Ward_"+row[0];p.position=Vector3(row[2].x,0,row[2].y)
		add_child(p);display(p,row[5])
		var sheet:=load("res://art/capital_wards/"+row[4]+".png") as Texture2D
		var a:=Sprite3D.new();a.name="Citizen";a.position=Vector3(.52,0,.57)
		a.pixel_size=H.PIXEL;a.offset=Vector2(0,H.CELL/2.0-H.FEET)
		a.billboard=BaseMaterial3D.BILLBOARD_ENABLED;a.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var poses:Array[AtlasTexture]=[]
		for j in 4:
			var f:=AtlasTexture.new();f.atlas=sheet;f.region=Rect2(j*80,0,80,80);poses.append(f)
		a.texture=poses[0];p.add_child(a);actors.append(a);frames.append(poses)
		var PixelModels:=preload("res://scripts/capital_species_3d.gd")
		models.append(PixelModels.attach(a,row[4]))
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
func tick(seconds:float,reduced:bool)->void:
	for i in actors.size():
		if not reduced and is_instance_valid(viewer) and actors[i].global_position.distance_squared_to(viewer.global_position)>225:continue
		actors[i].texture=frames[i][0 if reduced else posmod(int(seconds*2.2+i),4)]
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
		game.say(WARDS[i][3]+": "+WARDS[i][6])
		return true
	i=notice_nearby(game)
	if i<0:return false
	game.say(NOTICES[i][1])
	return true
