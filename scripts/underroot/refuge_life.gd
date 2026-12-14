extends RefCounted
## Bounded local settlement life; no rewards, colliders or shared entitlement.
const Props=preload("res://scripts/underroot/props.gd")
const PEOPLE:={
	"rest_hall":{"name":"Keeper Fen","role":"Rest Hall steward","day":Vector3(-10,0,-3.3),"night":Vector3(-8,0,-3.3),"speech":"Rest here awhile. The lower roads can wait."},
	"provisions":{"name":"Tiller Moss","role":"Provisioner","day":Vector3(0,0,-3.3),"night":Vector3(2,0,-3.3),"speech":"Keep a lamp close, and listen for the running water."},
	"archive":{"name":"Reader Vale","role":"Survey archivist","day":Vector3(10,0,-3.3),"night":Vector3(8,0,-3.3),"speech":"Different surveyors remember different routes. Record what you find, not what you assume."},
	"warden":{"name":"Pip Reedstep","role":"Path warden","day":Vector3(-12,0,4.8),"night":Vector3(-9,0,4.8),"speech":"Follow the lanterns to the next gate. If the road is quiet, listen for the stream."},
	"gardener":{"name":"Jun Mossthread","role":"Glowcap gardener","day":Vector3(9,0,4.8),"night":Vector3(12,0,4.8),"speech":"These caps prefer damp roots. I leave the smaller ones for the next traveller."},
	"weaver":{"name":"Nell Reedstitch","role":"Basket weaver","day":Vector3(-5,0,5.5),"night":Vector3(-3,0,5.5),"speech":"Some call the old marks measures for baskets. Vale thinks they are route marks. I cannot tell which."},
	"lamplighter":{"name":"Orrin Wick","role":"Lamplighter","day":Vector3(3,0,5.5),"night":Vector3(5,0,5.5),"speech":"I hear the water rise after the lanterns dim. Pip says the two events may be unrelated."},
	"stonemender":{"name":"Bram Pebble","role":"Stone mender","day":Vector3(-16,0,-5),"night":Vector3(-15,0,-5),"speech":"One paving seam looks older than the others. Jun says damp stone can look old before its time."}
}
const SHIFT_SECONDS:=45.0
const WALK_SECONDS:=4.0
const WILDLIFE:={"snail":Vector3(-12,0,10.5),"beetle":Vector3(7,0,10.8),"moth":Vector3(14,1.4,9.8)}
static func position_for(id:String,shift:int,elapsed:float=0.0)->Vector3:
	var a:Vector3=PEOPLE[id].night if shift==1 else PEOPLE[id].day
	var b:Vector3=PEOPLE[id].day if shift==1 else PEOPLE[id].night
	return a.lerp(b,clampf((elapsed-(SHIFT_SECONDS-WALK_SECONDS))/WALK_SECONDS,0.0,1.0))
static func wildlife_position(id:String,shift:int,elapsed:float,reduced:bool=false)->Vector3:
	var origin:Vector3=WILDLIFE[id]
	if reduced:return origin
	var phase:float=TAU*(float(shift)*SHIFT_SECONDS+elapsed)/15.0
	match id:
		"snail":return origin+Vector3(.65*cos(phase),0,.25*sin(phase))
		"beetle":return origin+Vector3(.8*cos(phase*2),0,.4*sin(phase*2))
		_:return origin+Vector3(.8*cos(phase),.18*sin(phase*2),.6*sin(phase))

const CLOTHES:={"rest_hall":{"sheet":"npc_underroot_fen","top":"rootside-hearth-apron"},"provisions":{"top":"survey-lantern-coat","feet":"survey-step-boots"},"archive":{"sheet":"npc_underroot_vale","top":"rootside-archive-robe"},"warden":{"sheet":"npc_underroot_pip","top":"survey-lantern-coat","feet":"survey-step-boots"},"gardener":{"top":"rootside-hearth-apron"},"weaver":{"top":"rootside-archive-robe"},"lamplighter":{"sheet":"npc_underroot_orrin","top":"survey-lantern-coat"},"stonemender":{"top":"rootside-hearth-apron","feet":"survey-step-boots"}}
## Only fixed, authored idle outfits are retained across region eviction.
## Animated pose dictionaries stay local to each resident.
static var idle_outfits:Dictionary={}
## Baked original costumes are available on both native and web; legacy
## regional preview clothes retain their existing route-gated fallback.
static func _resident_frame(id:String,direction:int,frame:int)->ImageTexture:
	var clothes:Dictionary=CLOTHES[id]
	var sheet:String=clothes.get("sheet","")
	if sheet!="":
		var texture:=load("res://art/heroes/"+sheet+".png") as Texture2D
		if texture!=null:
			var image:=texture.get_image()
			if image!=null and image.get_size()==Vector2i(1200,640):
				return ImageTexture.create_from_image(image.get_region(Rect2i(frame*80,direction*80,80,80)))
	return ImageTexture.create_from_image(preload("res://scripts/look.gd").compose_regional("look:robe0.none.staff0",direction,frame,clothes))
static func _idle_texture(id:String)->ImageTexture:
	var clothes:Dictionary=CLOTHES[id]
	var key:=JSON.stringify(clothes)
	if not idle_outfits.has(key):
		idle_outfits[key]=_resident_frame(id,0,0)
	return idle_outfits[key]
static func decorate(parent:Node3D,shift:int,lite:bool=false)->void:
	var group:=Node3D.new()
	group.name="RefugeLife"
	parent.add_child(group)
	for id in PEOPLE:
		var p:Dictionary=PEOPLE[id]
		var n:=Node3D.new()
		n.name="Resident_"+id
		group.add_child(n)
		n.position=position_for(id,shift)
		if CLOTHES[id].has("sheet") or ("--qa-underroot-routes" in OS.get_cmdline_user_args() and not OS.has_feature("web")):
			var sprite:=Sprite3D.new()
			sprite.name="RegionalGarment"
			sprite.texture=_idle_texture(id)
			n.set_meta("pose_cache",{"0:0":sprite.texture})
			n.set_meta("pose_key","0:0")
			sprite.pixel_size=.025
			sprite.position.y=1.0
			sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
			sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
			n.add_child(sprite)
		else:
			Props.cylinder(n,Vector3(0,.43,0),.32,.45,.68,Props.material(Color("#5c8262")),8)
			var head:=SphereMesh.new()
			head.radius=.33
			head.height=.53
			Props.mesh(n,head,Vector3(0,.97,0),Props.material(Color("#a0b77b")))
			for side in [-1,1]:
				Props.box(n,Vector3(side*.18,1.13,.19),Vector3(.12,.12,.09),Props.material(Color("#233c39")))
		var label:=Label3D.new()
		label.text=p.name
		label.font_size=32
		label.pixel_size=.009
		label.position=Vector3(0,1.65,0)
		label.visibility_range_end=12.0
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		n.add_child(label)
	for id in WILDLIFE:
		var animal:=Node3D.new()
		animal.name="Wildlife_"+id
		group.add_child(animal)
		animal.position=WILDLIFE[id]
		var body:=SphereMesh.new()
		body.radius=.16
		body.height=.24
		body.radial_segments=6 if lite else 10
		body.rings=3
		var material:=Props.material(Color("#c8bb8c") if id=="snail" else Color("#83b9a4"))
		Props.mesh(animal,body,Vector3(0,.16,0),material)
		match id:
			"snail":
				var shell:=SphereMesh.new()
				shell.radius=.20
				shell.height=.4
				shell.radial_segments=8
				shell.rings=4
				Props.mesh(animal,shell,Vector3(-.1,.27,0),Props.material(Color("#ad805e")))
			"beetle":
				for side in [-1,1]:
					Props.box(animal,Vector3(0,.22,side*.09),Vector3(.28,.12,.14),Props.material(Color("#476a70")))
			"moth":
				for side in [-1,1]:
					var wing:=Props.box(animal,Vector3(side*.18,.16,0),Vector3(.29,.035,.24),Props.material(Color("#e4c995"),.16))
					wing.rotation.z=side*.28
	preload("res://scripts/settlement_fauna.gd").attach(parent,"underroot",lite)
	preload("res://scripts/settlement_quiet_corner.gd").attach(parent,"underroot",lite)
	load("res://scripts/town_daily_life.gd").attach(parent,"underroot",lite)
	load("res://scripts/town_commons.gd").attach(parent,"underroot",lite)
	load("res://scripts/town_domestic_courts.gd").attach(parent,"underroot",lite)
	load("res://scripts/regional_festivals.gd").attach(parent,"underroot",lite)
static func update_shift(parent:Node3D,shift:int,elapsed:float=0.0,reduced:bool=false)->void:
	var fauna:=parent.find_child("RegionalFauna_underroot",true,false)
	if is_instance_valid(fauna):fauna.tick(float(shift)*SHIFT_SECONDS+elapsed,reduced)
	var corner:=parent.find_child("QuietCorner_underroot",true,false)
	if is_instance_valid(corner):corner.animate_at(float(Time.get_ticks_msec())/1000.0,reduced)
	var work:=parent.find_child("TownDailyLife_underroot",true,false)
	if is_instance_valid(work):work.tick(float(shift)*SHIFT_SECONDS+elapsed,reduced)
	var commons:=parent.find_child("TownCommons_underroot",true,false)
	if is_instance_valid(commons):commons.tick(float(shift)*SHIFT_SECONDS+elapsed,reduced)
	var court:=parent.find_child("DomesticCourt_underroot",true,false)
	if is_instance_valid(court):court.tick(float(shift)*SHIFT_SECONDS+elapsed,reduced)
	var festival:=parent.find_child("RegionalFestival_underroot",true,false)
	if is_instance_valid(festival):festival.tick(float(shift)*SHIFT_SECONDS+elapsed,reduced)
	var group:=parent.find_child("RefugeLife",true,false)
	if not is_instance_valid(group):return
	for id in PEOPLE:
		var actor:=group.get_node_or_null("Resident_"+id) as Node3D
		if not is_instance_valid(actor):continue
		var next:=position_for(id,shift,elapsed)
		var moving:=elapsed>SHIFT_SECONDS-WALK_SECONDS and elapsed<SHIFT_SECONDS
		actor.position=next
		var sprite:=actor.get_node_or_null("RegionalGarment") as Sprite3D
		if not is_instance_valid(sprite):continue
		var direction:=0
		if moving:
			var travel:Vector3=PEOPLE[id].night-PEOPLE[id].day
			if shift==1:travel=-travel
			direction=Pixel.dir_from(Vector2(travel.x,travel.z))
		var frame:=int(elapsed*6.0)%4 if moving and not reduced else 0
		if moving and not reduced and CLOTHES[id].has("sheet"):
			frame=[4,5,7,8][frame]
		var key:="%d:%d" % [direction,frame]
		if actor.get_meta("pose_key","")!=key:
			var cache:Dictionary=actor.get_meta("pose_cache",{})
			if not cache.has(key):
				cache[key]=_resident_frame(id,direction,frame)
			sprite.texture=cache[key]
			actor.set_meta("pose_cache",cache)
			actor.set_meta("pose_key",key)
	for id in WILDLIFE:
		var animal:=group.get_node_or_null("Wildlife_"+id) as Node3D
		if is_instance_valid(animal):animal.position=wildlife_position(id,shift,elapsed,reduced)
static func nearby(at:Vector3,shift:int,elapsed:float=0.0)->String:
	if not at.is_finite() or absf(at.y)>1.6:return ""
	var nearest:=""
	var best:=2.0
	for id in PEOPLE:
		var p:=position_for(id,shift,elapsed)
		var distance:=Vector2(at.x-p.x,at.z-p.z).length()
		if distance<=best:
			best=distance
			nearest=id
	return nearest
static func dialogue(id:String)->String:
	if not PEOPLE.has(id):return ""
	var p:Dictionary=PEOPLE[id]
	return p.name+" — "+p.role+": "+p.speech
