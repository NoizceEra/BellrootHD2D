extends RefCounted
## Lebellia: streamed capital, shared presence is negotiated separately.
const NAME:="Lebellia"
const CENTER:=Vector3(420,0,0)
const SIZE:=Vector2(120,108)
const GATE:=Vector3(3,0,7)
const ARRIVAL:=Vector3(420,0,45)
const RETURN:=Vector3(3,0,8.5)
const DATA_PATH:="res://content/regions/lebellia.json"
const Cloud:=preload("res://scripts/cloudgrove.gd")
const Willow:=preload("res://scripts/willowmere.gd")
static var cached:Dictionary={}
static func layout()->Dictionary:
	if cached.is_empty():
		var f:=FileAccess.open(DATA_PATH,FileAccess.READ)
		if f!=null:
			var d:Variant=JSON.parse_string(f.get_as_text())
			if d is Dictionary and d.get("id","")=="lebellia" and d.get("schema",0)==1:cached=d
	return cached
static func holds(p:Vector3)->bool:
	return absf(p.x-CENTER.x)<=60.0 and absf(p.z-CENTER.z)<=54.0
static func at(x:float,z:float,y:float=0.0)->Vector3:
	return CENTER+Vector3(x,y,z)
static func nearby(p:Vector3)->String:
	if not holds(p):return "entry" if p.distance_to(GATE)<2.2 else ""
	for n in layout().get("npcs",[]):
		if p.distance_to(at(float(n.x),float(n.z)))<2.5:return str(n.id)
	return ""
static func npc(id:String)->Dictionary:
	for n in layout().get("npcs",[]):
		if n.id==id:return n
	return {}
static func prompt(game:Node)->String:
	var id:=nearby(game.player.global_position)
	if id=="entry":return "[E]  Lebellia wayfarer gate"
	if id!="":return "[E]  "+str(npc(id).get("name","City steward"))+" — "+str(npc(id).get("role",""))
	return ""
static func available(game:Node)->bool:
	return game.player.alive and not game.in_combat() and not game.dungeon.inside()
static func move(game:Node,destination:Vector3,fee:int=0)->bool:
	if not available(game) or game.flags.coins<fee:return false
	var previous:Vector3=game.player.global_position
	var coins:int=game.flags.coins
	game.flags.coins-=fee
	# End the previous map session before a disconnected region transition.
	var presence:Node=game.shared_presence
	if is_instance_valid(presence) and (presence.connected or presence.connecting):
		presence.socket.close(1000,"Lebellia travel")
		presence._clear()
		presence.reconnect_attempts=0
		presence._retry_later()
	game.dungeon._move(destination)
	if not game.save_game():
		game.flags.coins=coins
		game.dungeon._move(previous)
		game._deny("Could not save travel checkpoint")
		return false
	game.hud.banner(NAME if holds(destination) else game.zone_at(destination),"City of a Thousand Chimes" if holds(destination) else "Wayfarer passage")
	return true
static func route_names(game:Node)->Array:
	var names:Array=["Chimecross"]
	for id in game.WAYSTONES:
		if id!="Chimecross" and id in game.waystones:names.append(id)
	if game.player.level>=Cloud.LEVEL:names.append("Cloudgrove")
	if game.player.level>=Willow.LEVEL:names.append("Willowmere")
	return names
static func travel(game:Node,id:String)->bool:
	if nearby(game.player.global_position)!="gate" or not id in route_names(game):return false
	if id=="Chimecross":return move(game,RETURN)
	if id=="Cloudgrove":return move(game,Cloud.landing(),Cloud.FEE)
	if id=="Willowmere":return move(game,Willow.landing())
	return move(game,game.WAYSTONES[id]+Vector3(0,0,1.2),game.ferry_fee(id))
static func interact(game:Node)->bool:
	var id:=nearby(game.player.global_position)
	if id=="":return false
	if not available(game):
		game._deny("Cannot use city services in combat")
		return true
	if id=="entry":
		move(game,ARRIVAL)
		return true
	if id=="archive":
		game.hud.windows.open("journal","",5)
	elif id=="lodge":
		game.hud.windows.open("companions")
	else:
		game.hud.windows.open("lebellia")
		if id in ["guide","garden","gate"] and is_instance_valid(game.shared_presence) and game.shared_presence.connected and game.shared_presence.joined_map=="lebellia":game.shared_presence._send({"type":"lebellia_get"})
	return true
static func _material(c:Color)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=c
	m.roughness=.9
	return m
static func decorate_season(world:Node,season:String)->void:
	var region:Dictionary=world.region_stream.live.get("lebellia",{})
	var parent:Node=region.get("root")
	if not is_instance_valid(parent):return
	var display:Node3D=parent.get_node_or_null("LebelliaFestival") as Node3D
	if not is_instance_valid(display):return
	for child in display.get_children():
		child.visible=child.name==season

static func _festival_models(world:Node)->void:
	var display:=Node3D.new()
	display.name="LebelliaFestival"
	display.position=at(-38,29)
	world.add_child(display)
	var seasons:=["Seedwake","Highbough","Harvestsong","Stillwater"]
	var season:String=seasons[posmod(int(floor((Time.get_unix_time_from_system()-345600.0)/604800.0)),4)]
	for name in seasons:
		var model:PackedScene=load("res://art/living_world/models/season_"+name.to_lower()+".glb")
		if model==null:continue
		var node:Node3D=model.instantiate()
		node.name=name
		node.visible=name==season
		display.add_child(node)
	var caravan:PackedScene=load("res://art/living_world/models/windwright_caravan.glb")
	if caravan!=null:
		var node:Node3D=caravan.instantiate()
		node.position=at(-12,31)
		node.name="LebelliaParkedCaravan"
		world.add_child(node)

static func build(world:Node)->void:
	var data:=layout()
	var stone:Material=world.mats.cobble
	var grass:Material=world.mats.grass
	var white:Material=world.mats.plaster
	var gold:=_material(Color("d9b76d"))
	var teal:=_material(Color("35696a"))
	var wall:=_material(Color("88785b"))
	world._box(CENTER+Vector3(0,-.5,0),Vector3(120,1,108),grass)
	# Connected avenues, broad central square and uninterrupted north/south walk.
	for x in [-19.0,19.0]:
		world._box(at(x,0,.018),Vector3(5,.036,104),stone)
	for z in [-18.0,18.0]:
		world._box(at(0,z,.018),Vector3(116,.036,5),stone)
	world._box(at(0,0,.026),Vector3(34,.052,34),stone)
	for d in data.get("districts",[]):
		world._box(at(float(d.x),float(d.z),.014),Vector3(35,.028,29),stone)
		Cloud._landmark_label(world,at(float(d.x),float(d.z)-3,2.6),str(d.name))
	# Architectural blocks use the same footprint as server movement collision.
	var roofs:Dictionary={}
	for b in data.get("buildings",[]):
		var x:=float(b.x)
		var z:=float(b.z)
		var w:=float(b.w)
		var depth:=float(b.d)
		var h:=float(b.h)
		var tint:=str(b.roof)
		if not roofs.has(tint):roofs[tint]=_material(Color(tint))
		world._box(at(x,z,h/2),Vector3(w,h,depth),white,true)
		var roof:=PrismMesh.new()
		roof.size=Vector3(w+.5,2.0,depth+.5)
		world._mesh(roof,at(x,z,h+1),roofs[tint])
		world._box(at(x,z+depth/2+.025,1.0),Vector3(1.2,2,.08),world.mats.wood)
		for dx in [-w*.28,w*.28]:
			world._box(at(x+dx,z+depth/2+.04,h*.62),Vector3(.8,1.0,.09),world.mats.window)
		world._box(at(x,z+depth/2+.06,h*.84),Vector3(w,.18,.12),gold)
	# Grand bell monument; the footprint is reserved in both physics engines.
	world._box(at(0,0,.45),Vector3(6,.9,6),wall,true)
	world._cyl(at(0,0,1.25),2.4,2.9,.7,gold,12)
	world._cyl(at(0,0,3.7),.95,2.2,3.8,gold,16)
	world._cyl(at(0,0,5.8),.55,.95,.6,gold,12)
	Cloud._landmark_label(world,at(0,0,6.5),"Grand Bell Plaza")
	for x in [-59.8,59.8]:
		world._box(at(x,0,1.0),Vector3(.4,2,108),wall,true)
	for z in [-53.8,53.8]:
		world._box(at(0,z,1.0),Vector3(120,2,.4),wall,true)
	for x in [-56.0,56.0]:
		for z in [-48.0,-32.0,-16.0,0.0,16.0,32.0,48.0]:
			world._cyl(at(x,z,1.15),.17,.26,2.3,world.mats.wood,6)
			world._cyl(at(x,z,2.6),.85,1.3,1.9,world.mats.leaf,8)
	for x in [-8.0,8.0]:
		for z in [-14.0,14.0,30.0]:
			world._cyl(at(x,z,1.2),.12,.22,2.4,world.mats.wood,8)
			world._cyl(at(x,z,2.5),.38,.38,.5,world.mats.window,8)
	# Crown towers, merchant awnings and the seasonal garden distinguish wards.
	for x in [-15.0,15.0]:
		world._cyl(at(x,-44,7.6),2.5,2.5,1.2,wall,10)
		world._cyl(at(x,-44,9.3),0.12,3.0,2.2,gold,10)
	for x in [-48.0,-28.0]:
		for z in [-3.0,3.0]:
			world._box(at(x,z,1.05),Vector3(3,.4,1.4),world.mats.wood)
			world._box(at(x,z,2.35),Vector3(3.5,.22,2.5),teal if z<0 else gold)
			for dx in [-1.5,1.5]:
				world._cyl(at(x+dx,z,1.2),.07,.1,2.4,world.mats.wood,6)
	for z in [-6.0,6.0]:
		world._cyl(at(44,z,.25),1.2,1.4,.5,wall,10)
		world._cyl(at(44,z,.85),.7,1.1,.7,world.mats.brick,10)
	_festival_models(world)
	for n in data.get("npcs",[]):
		Willow._resident(world,str(n.sheet),at(float(n.x),float(n.z)),str(n.name)+" — "+str(n.role),"lebellia_"+str(n.id))
	Cloud._landmark_label(world,ARRIVAL+Vector3(0,2.4,0),"Lebellia • Wayfarer Gate")
static func build_entry(world:Node)->void:
	Cloud._landmark_label(world,GATE+Vector3(0,2.3,0),"Lebellia wayfarer gate")
