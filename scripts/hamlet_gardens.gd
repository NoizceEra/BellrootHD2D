extends Node3D
## Local-only inhabited gardens. Stable one-time gifts; no shared economy authority.
const P=preload("res://scripts/underroot/props.gd")
const StaticBatch=preload("res://scripts/static_batch.gd")
const H=preload("res://scripts/hero.gd")
const W=preload("res://scripts/hinterland_waystations.gd")
const V=preload("res://scripts/wayside_voices.gd")
const D=preload("res://scripts/hinterland_data.gd")
const I=preload("res://scripts/items.gd")
# name, garden, location, outfit, crop style, gift, dialogue
const GARDENS={
 "chimecross":[["Tansel","Hazelnut Hollow",Vector2(-81,-4),"hazel_keeper","orchard","bark","We save a little wood for every traveler."],["Clover","Seedling Fold",Vector2(-51,-13),"seed_keeper","seed","wickthread","A good seed is a promise to someone you may never meet."],["Sorrel","Oldroot Kitchen Garden",Vector2(-52,6),"root_keeper","herb","mist","The oldest roots still remember the rain."]],
 "cloudgrove":[["Aerie","Sailflower Terrace",Vector2(120,-29),"sail_keeper","wind","kite_silk","We tie the flowers before the wind returns."],["Nacre","Star Dew Beds",Vector2(147,-32),"star_keeper","crystal","sky_dew","Dew gathers on the glass before dawn."],["Lumen","Nimbus Herb Court",Vector2(147,1),"cloud_keeper","herb","driftglass","The clouds leave their own little treasures."]],
 "willowmere":[["Sedgewick","Moonreed Nursery",Vector2(38,1),"reed_keeper","reed","wickthread","Take a thread; leave the young reeds standing."],["Pearla","Shellflower Plot",Vector2(50,-6),"shell_keeper","shell","lantern_amber","Old shells make excellent little flower pots."],["Puddle","Tideglass Garden",Vector2(74,9),"tide_keeper","lily","mist","The water brings us seeds from places we have not seen."]]
}
var region:=""
var lite_mode:=false
var world:Node3D
var actors:Array[Sprite3D]=[]
var frames:Array=[]
var mats:Array[StandardMaterial3D]=[]
var plants:Array[Node3D]=[]
var clock:=0.0
var accum:=0.0
static func attach(parent:Node3D,id:String,offset:Vector3,lite:bool)->Node3D:
	if not GARDENS.has(id):return null
	var key:="HamletGardens_"+id
	var old:=parent.get_node_or_null(key) as Node3D
	if old!=null:return old
	var n=load("res://scripts/hamlet_gardens.gd").new()
	n.name=key;n.region=id;n.position=offset;n.lite_mode=lite;n.world=parent
	parent.add_child(n);n.build()
	return n
func box(p:Node3D,at:Vector3,size:Vector3,m:int)->MeshInstance3D:
	var n:=P.box(p,at,size,mats[m]);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n
func cyl(p:Node3D,at:Vector3,a:float,b:float,h:float,m:int)->MeshInstance3D:
	var n:=P.cylinder(p,at,a,b,h,mats[m],7);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n
func plot(p:Node3D,at:Vector3,style:String)->void:
	box(p,at+Vector3(0,.13,0),Vector3(.94,.26,.65),0)
	box(p,at+Vector3(0,.28,0),Vector3(.83,.05,.54),1)
	for j in (2 if lite_mode else 3):
		var x:float=-.27+j*.27
		var h:float=.23+.08*j
		var v:=Node3D.new()
		v.position=at+Vector3(x,.30,0)
		v.set_meta("mover",true) # tick rotates plant holders; join must not descend
		p.add_child(v);plants.append(v)
		if style=="crystal":
			cyl(v,Vector3(0,.20,0),.02,.13,.40,4)
			cyl(v,Vector3(.14,.12,.03),.02,.08,.24,3)
		elif style=="shell" or style=="lily":
			cyl(v,Vector3(0,.075,0),.15,.11,.15,4)
			cyl(v,Vector3(0,.21,0),.035,.055,.26,2)
			cyl(v,Vector3(0,.35,0),.04,.13,.10,3)
		else:
			cyl(v,Vector3(0,h*.5,0),.025,.045,h,2)
			if style=="reed":box(v,Vector3(0,h,0),Vector3(.045,.18,.045),3)
			else:cyl(v,Vector3(0,h,0),.05,.12,.10,4 if style=="wind" else 3)
func build()->void:
	for c in W.PALETTES[region]:mats.append(P.material(Color(c)))
	for i in 3:
		var row:Array=GARDENS[region][i]
		var p:=Node3D.new();p.name="Garden_"+str(i);p.position=Vector3(row[2].x,0,row[2].y)
		add_child(p)
		box(p,Vector3(0,.02,0),Vector3(2.7,.035,2.0),1)
		for x in [-.68,.68]:plot(p,Vector3(x,0,-.52),row[4])
		cyl(p,Vector3(-1.12,.16,.46),.13,.17,.32,0)
		box(p,Vector3(-.9,.35,.46),Vector3(.25,.045,.09),3)
		if not lite_mode:
			box(p,Vector3(1.08,.21,-.47),Vector3(.34,.42,.36),0)
			box(p,Vector3(1.08,.45,-.47),Vector3(.4,.06,.42),1)
		var texture:=load("res://art/hamlet/"+str(row[3])+".png") as Texture2D
		var actor:=Sprite3D.new();actor.name="Gardener";actor.position=Vector3(.5,0,.62)
		actor.pixel_size=H.PIXEL;actor.offset=Vector2(0,H.CELL/2.0-H.FEET)
		actor.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		actor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Opt 2026-12-19: named resident sprite drew map-wide (census
		# far-unculled Gardener 1-3/spot); 58+6 like placement cull.
		actor.visibility_range_end=58.0;actor.visibility_range_end_margin=6.0
		var f:Array[AtlasTexture]=[]
		for j in 4:
			var a:=AtlasTexture.new();a.atlas=texture;a.region=Rect2(j*80,0,80,80);f.append(a)
		actor.texture=f[0];p.add_child(actor);actors.append(actor);frames.append(f)
		var label:=Label3D.new();label.text=row[0]+" — "+row[1]
		label.font_size=25;label.pixel_size=.005;label.position=Vector3(0,1.9,0)
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED;label.visibility_range_end=6.0
		p.add_child(label)
		# Draw-call ratchet (opt wave 36): 9 static range-62 prims in 3
		# materials per garden join to 3 cells; plant holders (movers,
		# meta-marked), gardener sprite and label stay untouched.
		StaticBatch.join_kit_landmarks(p,0,true,40.0 if lite_mode else 62.0,6.0)
func tick(seconds:float,reduced:bool,viewer:Vector3=Vector3.ZERO,gate:bool=false)->void:
	for i in actors.size():
		if gate and not reduced and actors[i].global_position.distance_squared_to(viewer)>225:continue
		actors[i].texture=frames[i][0 if reduced else posmod(int(seconds*2.3+i),4)]
	for i in plants.size():
		if gate and not reduced and plants[i].global_position.distance_squared_to(viewer)>225:continue
		plants[i].rotation.z=0.0 if reduced else .07*sin(seconds*.8+i)
func _process(delta:float)->void:
	if not is_instance_valid(world):return
	clock+=delta;accum+=delta
	if accum<.2:return
	accum=0
	var g:Variant=world.get("game")
	if is_instance_valid(g) and is_instance_valid(g.player):tick(clock,is_instance_valid(g.hud) and bool(g.hud.get("access_motion")),g.player.global_position,true)
static func spot(id:String,i:int)->Vector3:
	var v:Vector2=GARDENS[id][i][2]
	return V.OFFSETS[id]+Vector3(v.x+.5,0,v.y+.62)
static func key(id:String,i:int)->String:return "hamlet_gift_"+id+"_"+str(i)
static func nearby(game:Node)->Array:
	var p:Vector3=game.player.global_position
	if not D.local_only(p):return []
	for id in GARDENS:
		for i in 3:
			if spot(id,i).distance_to(p)<=.78:return [id,i]
	return []
static func prompt(game:Node)->String:
	var a:=nearby(game)
	if a.is_empty():return ""
	return "[E]  Speak to "+GARDENS[a[0]][a[1]][0] if V.allowed(game) else "Garden resident — solo play outside combat"
static func interact(game:Node)->bool:
	var a:=nearby(game)
	if a.is_empty():return false
	if not V.allowed(game):
		game._deny("Visit outside combat in solo play.")
		return true
	var id:String=a[0]
	var i:int=a[1]
	var row:Array=GARDENS[id][i]
	var k:=key(id,i)
	if k in game.flags.chests:
		game.say(row[0]+": "+row[6])
		return true
	var old:Dictionary=game.flags.duplicate(true)
	game.flags.chests.append(k)
	I.add(game.flags,row[5],1)
	if not game.save_game():
		game.flags=old;game._deny("The garden gift could not be saved.")
	else:game.say(row[0]+": "+row[6]+" (+"+I.ITEMS[row[5]].name+")")
	return true
