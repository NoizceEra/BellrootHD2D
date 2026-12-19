extends Node3D
## Local-only roaming merchants. Existing shared Lantern Caravan is untouched.
const Pixel=preload("res://scripts/pixel.gd")
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/hero.gd")
const W=preload("res://scripts/hinterland_waystations.gd")
const V=preload("res://scripts/wayside_voices.gd")
const D=preload("res://scripts/hinterland_data.gd")
const I=preload("res://scripts/items.gd")
const DWELL:=20.0
const TRAVEL:=30.0
const PERIOD:=2.0*(DWELL+TRAVEL)
const LIMIT:=3
# name, art, endpoints, stop names, products (item, base price)
const ROUTES={
 "chimecross":["Hazel's Seed Caravan","merchant",Vector2(-46,-9),Vector2(-46,7),"Cloverbell Road","Oldroot Road",[["bark",22],["wickthread",26]]],
 "cloudgrove":["Aster's Wind Caravan","owl_wayfinder",Vector2(141,-28),Vector2(141,0),"Starweft Road","Nimbus Road",[["kite_silk",52],["sky_dew",45]]],
 "willowmere":["Juniper's Reed Caravan","turtle_talla",Vector2(55,1),Vector2(68,3),"Shellsong Road","Tideglass Road",[["lantern_amber",45],["wickthread",30]]]
}
var region:=""
var lite_mode:=false
var origin:Vector3
var cart:Node3D
var actor:Sprite3D
var label:Label3D
var frames:Array[Texture2D]=[]
var elapsed:=0.0
var stop_index:=-1
var last_time:=0.0
var mats:Array[StandardMaterial3D]=[]
var stock_displays:Array=[]
var travel_facing:=0
func owner_game()->Node:
	var n:=get_parent()
	while is_instance_valid(n):
		if "game" in n:
			var g:Variant=n.get("game")
			if is_instance_valid(g):return g
		n=n.get_parent()
	return null
func refresh_stock()->void:
	var g:=owner_game()
	for i in stock_displays.size():
		var left:int=LIMIT-used(g.flags,region,i) if is_instance_valid(g) else LIMIT
		for j in stock_displays[i].size():
			stock_displays[i][j].visible=stop_index==i and j<left

static func schedule(id:String,seconds:float)->Dictionary:
	var row:Array=ROUTES[id]
	var a:Vector2=row[2]
	var b:Vector2=row[3]
	var t:=fposmod(seconds,PERIOD)
	if t<DWELL:return {"at":a,"stop":0,"remaining":DWELL-t}
	if t<DWELL+TRAVEL:return {"at":a.lerp(b,(t-DWELL)/TRAVEL),"stop":-1,"remaining":DWELL+TRAVEL-t}
	if t<2*DWELL+TRAVEL:return {"at":b,"stop":1,"remaining":2*DWELL+TRAVEL-t}
	return {"at":b.lerp(a,(t-2*DWELL-TRAVEL)/TRAVEL),"stop":-1,"remaining":PERIOD-t}
static func attach(parent:Node3D,id:String,offset:Vector3,lite:bool)->Node3D:
	if not ROUTES.has(id):return null
	var key:="HinterlandMerchant_"+id
	var old:=parent.get_node_or_null(key) as Node3D
	if old!=null:return old
	var n=load("res://scripts/hinterland_merchants.gd").new()
	n.name=key;n.region=id;n.origin=offset;n.lite_mode=lite
	parent.add_child(n)
	n.add_to_group("local_roaming_merchants")
	n.build()
	n.tick(float(Time.get_ticks_msec())*.001)
	return n
func box(p:Node3D,at:Vector3,size:Vector3,i:int)->MeshInstance3D:
	var n:=P.box(p,at,size,mats[i]);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
func cylinder(p:Node3D,at:Vector3,a:float,b:float,h:float,i:int)->MeshInstance3D:
	var n:=P.cylinder(p,at,a,b,h,mats[i],8);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
func build()->void:
	for c in W.PALETTES[region]:mats.append(P.material(Color(c)))
	cart=Node3D.new();cart.name="TradeWagon";add_child(cart)
	var heritage=preload("res://scripts/hinterland_environment.gd")
	heritage.add(cart,"wagon_"+heritage.WAGONS[region],Vector3.ZERO)
	for stop in 2:
		var goods:Array=[]
		for j in LIMIT:
			var item:=preload("res://scripts/lebellia_environment.gd").prop(cart,product(region,stop),Vector3(-.42+j*.42,.92,.49),.94,0.0,"caravan_stock")
			if item!=null:
				item.remove_meta("capital_environment_id")
				item.set_meta("caravan_product",product(region,stop))
				item.hide()
				goods.append(item)
		stock_displays.append(goods)


	actor=Sprite3D.new()
	actor.name="Merchant";actor.position=Vector3(0,0,1.10)
	actor.pixel_size=H.PIXEL;actor.offset=Vector2(0,H.CELL/2.0-H.FEET)
	actor.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	actor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Opt 2026-12-19: named resident sprite, same class as Gardener/
	# LocalResident census far-unculled; 58+6 like placement cull.
	actor.visibility_range_end=58.0;actor.visibility_range_end_margin=6.0
	for j in 4:frames.append(H.sheet_frame(ROUTES[region][1],0,j))
	actor.texture=frames[0];add_child(actor)
	label=Label3D.new();label.name="TradeSign"
	label.position=Vector3(0,1.98,0)
	label.font_size=25;label.pixel_size=.005
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.visibility_range_end=9.0
	add_child(label)
func tick(seconds:float)->void:
	var info:=schedule(region,seconds)
	var at:Vector2=info.at
	position=origin+Vector3(at.x,0,at.y)
	stop_index=info.stop;last_time=seconds
	label.text=ROUTES[region][0]+(" — "+str(ROUTES[region][4+stop_index]) if stop_index>=0 else " — On the road")
	var g:=owner_game()
	var reduced:bool=is_instance_valid(g) and is_instance_valid(g.hud) and bool(g.hud.get("access_motion"))
	if stop_index<0:
		var row:Array=ROUTES[region]
		var direction:Vector2=row[3]-row[2]
		if fposmod(seconds,PERIOD)>=2*DWELL+TRAVEL:direction=-direction
		travel_facing=Pixel.dir_from(direction)
	else:travel_facing=0
	actor.texture=H.sheet_frame(ROUTES[region][1],travel_facing,0 if reduced else posmod(int(seconds*2.2),4))
	refresh_stock()

func _process(delta:float)->void:
	elapsed+=delta
	if elapsed<.2:return
	elapsed=0
	tick(float(Time.get_ticks_msec())*.001)
static func nearby(game:Node)->Node3D:
	if not D.local_only(game.player.global_position):return null
	var best:Node3D=null
	var distance:=.85
	for n in game.get_tree().get_nodes_in_group("local_roaming_merchants"):
		if not is_instance_valid(n) or not n.is_inside_tree() or n.stop_index<0:continue
		var d:float=game.player.global_position.distance_to(n.actor.global_position)
		if d<=distance:distance=d;best=n
	return best
static func stock_key(id:String,stop:int,index:int)->String:
	return "roaming_trade_"+id+"_"+str(stop)+"_"+str(index)
static func used(flags:Dictionary,id:String,stop:int)->int:
	var n:=0
	for j in LIMIT:
		if stock_key(id,stop,j) in flags.chests:n+=1
	return n
static func product(id:String,stop:int)->String:return ROUTES[id][6][stop][0]
static func price(id:String,stop:int)->int:return maxi(int(ROUTES[id][6][stop][1]),int(I.ITEMS[product(id,stop)].value))
static func prompt(game:Node)->String:
	var n:=nearby(game)
	if n==null:return ""
	if not V.allowed(game):return "Traveling merchant — solo trade outside combat"
	var id:String=n.region
	var s:int=n.stop_index
	var left:=LIMIT-used(game.flags,id,s)
	if left==0:return "[E]  "+ROUTES[id][0]+" — Sold out"
	return "[E]  Buy "+I.ITEMS[product(id,s)].name+" ("+str(price(id,s))+" Chimes; "+str(left)+" left)"
static func interact(game:Node)->bool:
	var n:=nearby(game)
	if n==null:return false
	if not V.allowed(game):
		game._deny("Trade in solo play outside combat.")
		return true
	var id:String=n.region
	var s:int=n.stop_index
	if used(game.flags,id,s)>=LIMIT:
		game.say("The merchant has sold this stock.")
		return true
	var cost:=price(id,s)
	if game.flags.coins<cost:
		game._deny("Not enough Chimes.")
		return true
	var old:Dictionary=game.flags.duplicate(true)
	for j in LIMIT:
		var k:=stock_key(id,s,j)
		if not k in game.flags.chests:
			game.flags.chests.append(k)
			break
	game.flags.coins-=cost
	I.add(game.flags,product(id,s),1)
	if not game.save_game():
		game.flags=old
		game._deny("The caravan trade could not be saved.")
	else:
		game.sfx.play("ui_confirm")
		game.say("Purchased "+I.ITEMS[product(id,s)].name+" from "+ROUTES[id][0]+".")
		n.refresh_stock()
	return true
