extends RefCounted
## Local, streamed civic pockets; no rewards, network authority or new collisions.
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/hero.gd")
const PEOPLE={"crown_north":[["Orrin","weather observer","I watch the cloud line so the watchfolk can travel safely.","e4cfa0"],["Lark","trail mender","A well-kept trail is a promise to the next traveler.","e3d9bd"]],"crown_northeast":[["Rill","water keeper","The city fountains begin with these quiet waters.","d3e9d8"],["Pearl","reed basketmaker","I weave the reeds while the cascade sings.","f2cf9d"]],"crown_southeast":[["Barley","seed steward","We save the strongest seeds for the next season.","e9ddb1"],["Honey","orchard courier","Fresh fruit travels to the Hearth Quarter every morning.","f1d58c"]],"crown_south":[["Slate","survey assistant","Northwatch keeps the official charter; these notes are only field observations.","e1bda6"],["Mica","stone conservator","We mend the old stone without disturbing the roots beneath.","e0ca8b"]],"crown_southwest":[["Clover","habitat keeper","Leave a little room for the small creatures in the moss.","eddd9c"],["Sorrel","herbalist","The quiet grove teaches patience better than any book.","d6dba0"]],"crown_west":[["Copper","wheelwright","Every wagon deserves a sound wheel before it takes the road.","d3c2a7"],["Juniper","route clerk","I keep the caravan notices sorted by destination.","e5cf9e"]],"crown_northwest":[["Fable","manuscript keeper","A copied page can survive when the original fades.","e9d4b8"],["Inkwell","paper maker","Good paper starts with fiber, water and patience.","e8d9b1"]],"lebellia_rootwalk":[["Ash","root gardener","We guide the young vines away from the roads.","e4c791"],["Tansy","rest stop keeper","Sit beneath the roots whenever the road feels long.","ebca9a"]],"lebellia_silkterrace":[["Spindle","thread dyer","Every spool has a different shade of the kingdom.","ead2b1"],["Bobbin","loom apprentice","My first finished cloth will go to the capital market.","edcc9d"]],"lebellia_orchard":[["Crabapple","fruit sorter","Bruised fruit goes to the kitchen; perfect fruit goes to the market.","f0d6a1"],["Pollen","blossom tender","The smallest blossoms deserve the gentlest hands.","f2d1a8"]]}
static func spot(c:Vector3,i:int)->Vector3:
	return c+Vector3(-8.0 if i==0 else 8.0,0,-5.0)
static func nearby(game:Node,id:String,c:Vector3)->int:
	if not PEOPLE.has(id) or not game.world.region_stream.live.has(id):return -1
	for i in 2:
		if game.player.global_position.distance_to(spot(c,i))<1.1:return i
	return -1
static func prompt(game:Node,id:String,c:Vector3)->String:
	var i:=nearby(game,id,c)
	return "[E]  Speak to "+PEOPLE[id][i][0] if i>=0 else ""
static func interact(game:Node,id:String,c:Vector3)->bool:
	var i:=nearby(game,id,c)
	if i<0:return false
	var line:String=PEOPLE[id][i][0]+": "+PEOPLE[id][i][2]
	# Ring-resident wiring: first talk records the resident's oral
	# history, later talks carry after-gated ring errands
	# (ring_resident_depth). Solo only; shared sessions keep
	# presentation-only speech, mirroring lebellia_ward_life.
	var shared:Variant=game.get("shared_presence")
	if not (is_instance_valid(shared) and (shared.connected or shared.connecting or shared.home_active())):
		var depth=preload("res://scripts/ring_resident_depth.gd")
		var before:Dictionary=game.flags.duplicate(true)
		var result:Dictionary=depth.converse(game.flags,id+":"+str(i))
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
static func build(parent:Node3D,id:String,c:Vector3,lite:bool)->void:
	var root:=Node3D.new();root.name="CrownlandCommunity";parent.add_child(root)
	var wood:=P.material(Color("79563e"))
	var gold:=P.material(Color("e5c982"))
	for i in 2:
		var row:Array=PEOPLE[id][i]
		var n:=Node3D.new();n.name="Resident"+str(i);root.add_child(n);n.position=spot(c,i)
		var accent:=P.material(Color(row[3]))
		var a:=Sprite3D.new();a.name="Citizen";a.texture=load("res://art/crownlands/community/"+id+"_"+str(i)+".png")
		a.pixel_size=H.PIXEL;a.offset=Vector2(0,H.CELL/2.0-H.FEET)
		a.billboard=BaseMaterial3D.BILLBOARD_ENABLED;a.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;n.add_child(a)
		preload("res://scripts/capital_species_3d.gd").attach(a,id+"_"+str(i))
		var l:=Label3D.new();l.text=row[0]+" — "+row[1];l.position=Vector3(0,1.9,0)
		l.font_size=25;l.pixel_size=.005;l.billboard=BaseMaterial3D.BILLBOARD_ENABLED;l.visibility_range_end=7;n.add_child(l)
		# Low, rear-facing occupation display, off the central road.
		for x in [-.53,.53]:P.box(n,Vector3(x,.35,-1.2),Vector3(.13,.7,.58),wood)
		P.box(n,Vector3(0,.74,-1.2),Vector3(1.45,.12,.76),wood)
		var kind:String=row[1]
		if kind.contains("keeper") or kind.contains("steward") or kind.contains("tender") or kind.contains("gardener"):
			for x in [-.42,.0,.42]:
				P.cylinder(n,Vector3(x,.94,-1.2),.13,.19,.28,accent,8)
				P.cylinder(n,Vector3(x,1.15,-1.2),.06,.15,.15,gold,7)
		else:
			for x in [-.42,.0,.42]:
				P.box(n,Vector3(x,.91,-1.2),Vector3(.29,.18,.37),accent)
				P.box(n,Vector3(x,1.02,-1.2),Vector3(.25,.03,.31),gold)
		if not lite:
			P.box(n,Vector3(0,.025,-.15),Vector3(2.2,.04,2.0),accent)
		for x in [-.8,.8]:P.cylinder(n,Vector3(x,.85,-1.67),.035,.05,1.7,wood,6)
		P.box(n,Vector3(0,1.65,-1.67),Vector3(1.7,.09,.1),gold)
		P.box(n,Vector3(0,1.37,-1.67),Vector3(.55,.44,.04),accent)
	_ambient(parent,root,id,c,lite)
## Small creatures, and the three residents stroll while nobody is at their post.
static func _ambient(parent:Node3D,root:Node3D,id:String,c:Vector3,lite:bool)->void:
	var viewer:Node3D=null
	var options:Node=null
	var world:Node=parent.get_parent()
	while world!=null and not "game" in world:world=world.get_parent()
	if world!=null and is_instance_valid(world.game):
		viewer=world.game.player
		options=world.game.hud
	var life:=preload("res://scripts/lebellia_small_life.gd").outer(parent,id,c,lite,viewer,options)
	for i in 2:
		var n:=root.get_child(i)
		var labels:=n.find_children("*","Label3D",false,false)
		# Toward the middle of the clearing, ahead of the stall.
		life.add_stroller(n.get_node("Citizen"),Vector3(3.6 if i==0 else -3.6,0,1.5),labels[0] if not labels.is_empty() else null,i*5.0)
	var citizen:=parent.get_node_or_null("CrownlandCitizen") as Sprite3D
	if citizen==null:citizen=parent.get_node_or_null("OutskirtsCitizen") as Sprite3D
	if citizen==null:return
	var title:Label3D=null
	for l in parent.find_children("*","Label3D",false,false):
		if l.position.distance_to(citizen.position+Vector3(0,2.5,0))<.1:title=l
	life.add_stroller(citizen,Vector3(-4.0 if id.begins_with("crown_") else 4.0,0,-.5),title,9.0)
