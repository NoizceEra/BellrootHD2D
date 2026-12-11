extends RefCounted
## Optional local civic festivals. No shared-account rewards or time-based currency.
const SEASONS:=["Seedwake","Highbough","Harvestsong","Stillwater"]
const NAMES:=["Seedwake Lanterns","Highbough Gathering","Harvestsong Market","Stillwater Stories"]
const STOPS:=[Vector3(382,0,32),Vector3(420,0,14),Vector3(420,0,52)]
const LOCATIONS:=["Lantern Gardens","Heartroot Plaza","South Commons"]
const ACTIVITIES:=[
 ["Tend the lantern garden","Light a civic lantern","Welcome a returning traveler"],
 ["Read the wind pennant","Tie a wayfarer ribbon","Share a route story"],
 ["Prepare a harvest basket","Ring the market chime","Set the common table"],
 ["Read a remembered name","Leave a remembrance ribbon","Share a quiet story"]
]
const WEEK:=604800
const EPOCH:=345600
static func week(now:float)->int:
	return int(floor((now-EPOCH)/WEEK)) if is_finite(now) and now>=EPOCH and now<1e12 else -1
static func active(now:float)->int:
	var w:=week(now)
	return posmod(w,4) if w>=0 else -1
static func record(flags:Dictionary,index:int)->Dictionary:
	var all:Variant=flags.get("capital_festivals",{})
	if not all is Dictionary or index<0 or index>=4:return {}
	var rec:Variant=all.get(SEASONS[index],{})
	return rec if rec is Dictionary else {}
static func progress(flags:Dictionary,now:float)->int:
	var index:=active(now)
	var rec:=record(flags,index)
	return clampi(int(rec.get("steps",0)),0,3) if rec.get("week",-1)==week(now) else 0
static func completed(flags:Dictionary)->int:
	var count:=0
	for i in 4:
		if record(flags,i).get("completed",false)==true:count+=1
	return count
static func can_advance(flags:Dictionary,step:int,now:float)->bool:
	var w:=week(now)
	var index:=active(now)
	if w<0 or step<0 or step>=3 or step!=progress(flags,now):return false
	# Clock rollback cannot reopen any previous festival week.
	for i in 4:
		if record(flags,i).get("week",-1)>w:return false
	return index>=0
static func advance(flags:Dictionary,step:int,now:float)->bool:
	if not can_advance(flags,step,now):return false
	var index:=active(now)
	var old:=record(flags,index)
	if not flags.get("capital_festivals") is Dictionary:flags.capital_festivals={}
	flags.capital_festivals[SEASONS[index]]={"week":week(now),"steps":step+1,"completed":old.get("completed",false) or step==2}
	return true
static func valid(data:Variant)->bool:
	if not data is Dictionary or data.size()>4:return false
	for key in data:
		var index:=SEASONS.find(key)
		var rec:Variant=data[key]
		if index<0 or not rec is Dictionary or rec.size()!=3:return false
		var w:Variant=rec.get("week")
		var steps:Variant=rec.get("steps")
		if not (w is int or w is float) or not is_finite(float(w)) or w<0 or w>1653439 or floor(float(w))!=w or posmod(int(w),4)!=index:return false
		if not (steps is int or steps is float) or not is_finite(float(steps)) or steps<1 or steps>3 or floor(float(steps))!=steps:return false
		if not rec.get("completed") is bool or (steps==3 and not rec.completed):return false
	return true
static func nearby(pos:Vector3)->int:
	for i in STOPS.size():
		if pos.distance_to(STOPS[i])<1.65:return i
	return -1
static func local_allowed(game:Node)->bool:
	if not game.started or not game.player.alive or game.in_combat() or game.dungeon.inside():return false
	var p:Node=game.shared_presence
	return not is_instance_valid(p) or not (p.connected or p.connecting or p.home_active())
static func description(flags:Dictionary,now:float)->String:
	var index:=active(now)
	if index<0:return "Festival calendar unavailable."
	var n:=progress(flags,now)
	if n==3:return NAMES[index]+" • All three activities recorded this week."
	return "%s • %d/3 • Next: %s at %s" %[NAMES[index],n,ACTIVITIES[index][n],LOCATIONS[n]]
static func prompt(game:Node)->String:
	var i:=nearby(game.player.global_position)
	if i<0:return ""
	return "[E]  Seasonal activity • "+LOCATIONS[i]
static func interact(game:Node,now:float=-1.0)->bool:
	var i:=nearby(game.player.global_position)
	if i<0:return false
	if now<0:now=Time.get_unix_time_from_system()
	if not local_allowed(game):
		game._deny("Local festival journal is available in solo play outside combat")
		return true
	if not can_advance(game.flags,i,now):
		game.say(description(game.flags,now))
		return true
	var before:Dictionary=game.flags.duplicate(true)
	var index:=active(now)
	advance(game.flags,i,now)
	if not game.save_game():
		game.flags=before
		game._deny("Festival record could not be saved")
		return true
	game.sfx.play("quest")
	game.hud.banner(ACTIVITIES[index][i],description(game.flags,now))
	return true
static func build(world:Node)->void:
	var model:PackedScene=preload("res://art/models/spirit_lantern.glb")
	for i in STOPS.size():
		var pos:Vector3=STOPS[i]
		var prop:Node3D=world._prop(model,pos,.65)
		prop.name="CapitalFestivalStation%d"%i
		world._cyl(pos+Vector3(0,.045,0),.8,.8,.09,world.mats.cobble,12)
		var label:=Label3D.new()
		label.text="Festival %d • %s"%[i+1,LOCATIONS[i]]
		label.font_size=28
		label.pixel_size=.005
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate=Color("ffe2a5")
		label.position=pos+Vector3(0,1.65,0)
		world.add_child(label)
