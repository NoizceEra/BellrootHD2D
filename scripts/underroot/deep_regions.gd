extends RefCounted
const P=preload("res://scripts/underroot/props.gd")
const L=preload("res://scripts/underroot/landing.gd")
const C=preload("res://scripts/underroot/deep_catalog.gd")
const Field=preload("res://scripts/underroot/field_notes.gd")
const Species=preload("res://scripts/species_look.gd")
const Hollow=preload("res://scripts/underroot/hushbell.gd")
static func label(n:Node3D,at:Vector3,text:String)->void:
	Hollow.label(n,at,text)
static func sprite(n:Node3D,id:String,at:Vector3,texture:Texture2D)->void:
	var s:=Sprite3D.new()
	s.name=id
	s.texture=texture
	s.pixel_size=.027
	s.position=at+Vector3.UP
	s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	n.add_child(s)
static func art(id:String)->Texture2D:
	# ResourceLoader, not a raw filesystem load: raw loads break in
	# exported builds (C02); the imported texture ships in the bundle.
	var path:="res://art/underroot/deep/"+id+".png"
	return ResourceLoader.load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
static func navigator(n:Node3D,at:Vector3)->void:
	var atlas:=art("unaa")
	var frames:=SpriteFrames.new()
	frames.add_animation("awake")
	frames.set_animation_speed("awake",3.0)
	for i in 4:
		var t:=AtlasTexture.new()
		t.atlas=atlas
		t.region=Rect2(i*128,0,128,128)
		frames.add_frame("awake",t)
	var s:=AnimatedSprite3D.new()
	s.name="UNAA_XII"
	s.sprite_frames=frames
	s.animation="awake"
	s.position=at+Vector3.UP*1.28
	s.pixel_size=.022
	s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.modulate=Color("#898783")
	n.add_child(s)
	var nameplate:=Label3D.new()
	nameplate.name="UNAA_Name"
	nameplate.text="Dormant Navigator"
	nameplate.position=at+Vector3.UP*2.6
	nameplate.font_size=34
	nameplate.pixel_size=.009
	nameplate.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	nameplate.outline_size=8
	n.add_child(nameplate)
static func build(id:String,lite:bool)->Node3D:
	var n:=Node3D.new()
	n.name="Deep_"+id
	var is_water:=id=="underroot_lumenwater"
	var is_accord:=id=="underroot_accord"
	var stone:=Hollow.tex("stone",Color("#74938e") if is_water else Color("#a5947d") if is_accord else Color("#8491a5"),Vector3(15,10,1))
	var rock:=P.material(Color("#283f40") if is_water else Color("#493e39") if is_accord else Color("#252c39"))
	var road:=Hollow.tex("stone",Color("#c6b596") if is_accord else Color("#a4b7b0"),Vector3(10,2,1))
	var glow:=P.material(Color("#84dfc9") if is_water else Color("#f2bb77"),.65)
	var brass:=P.material(Color("#ad8855"))
	var water:=P.material(Color("#306d79"),.19)
	L.solid(n,Vector3(0,-.35,0),Vector3(40,.7,26),stone)
	for side in [-1,1]:
		L.solid(n,Vector3(0,1.7,side*13.2),Vector3(41,3.4,.8),rock)
		L.solid(n,Vector3(side*20.2,1.7,0),Vector3(.8,3.4,26),rock)
		for i in 8:
			var x:float=-18+float(i)*5.1
			var b:=SphereMesh.new()
			b.radial_segments=7
			b.rings=3
			b.radius=1.0
			b.height=2.0
			var piece:=P.mesh(n,b,Vector3(x,1.4,side*12.4),rock)
			piece.scale=Vector3(2.4,1.6+float(i%3)*.5,1.0)
			if i%2==0:P.glowcap(n,Vector3(x,0,side*9.1),.8+float(i%3)*.2)
	P.box(n,Vector3(0,.035,0),Vector3(37,.07,3.7),road)
	P.box(n,Vector3(0,.035,0),Vector3(3.8,.07,23),road)
	if is_water:
		# Winding water panels flanking dry crossing, floor beneath for QA.
		for side in [-1,1]:
			for i in 6:
				var x:float=side*(3.6+float(i)*2.6)
				var z:float=6.2+sin(float(i)*.8)*1.3
				var pool:=P.box(n,Vector3(x,.045,z),Vector3(3.0,.06,4.0),water)
				pool.rotation.y=sin(float(i))*.15
				P.glowcap(n,Vector3(x,0,z+2.4),.9)
		P.cylinder(n,Vector3(0,.18,-4),1.65,1.9,.36,rock,12)
		P.cylinder(n,Vector3(0,.39,-4),1.35,1.35,.06,glow,12)
		for x in [-12.,12.]:P.root_arch(n,Vector3(x,0,0))
		var inlay:=P.material(Color("#9ed3b9"),.12)
		for key in Field.RECORDS:
			if key=="spring":continue
			var at:Vector3=Field.RECORDS[key].at
			var visible_site:bool=key in Field.PUBLIC
			var marker:=Node3D.new()
			marker.name="Field_"+key
			n.add_child(marker)
			marker.position=at
			if visible_site:
				P.cylinder(marker,Vector3(0,.07,0),.65,.72,.14,road,10)
				P.box(marker,Vector3(0,.16,0),Vector3(.40,.08,.40),inlay)
				label(marker,Vector3(0,1.9,0),Field.RECORDS[key].name)
				if key=="fungal_bank":P.glowcap(marker,Vector3(.8,0,.45),1.25)
				elif key=="survey_post":
					P.box(marker,Vector3(.6,.55,0),Vector3(.18,1.1,.18),brass)
					P.box(marker,Vector3(.6,.98,0),Vector3(.85,.23,.18),road)
				elif key=="stone_vista":P.cylinder(marker,Vector3(.7,.27,.4),.38,.60,.54,rock,7)
			else:
				P.box(marker,Vector3(0,.09,0),Vector3(.38,.12,.24),rock)
				P.box(marker,Vector3(0,.16,0),Vector3(.20,.025,.06),inlay)
	elif is_accord:
		var tile:=Hollow.tex("slate",Color("#caa783"),Vector3(2,2,1))
		var wood:=Hollow.tex("wood",Color("#bda58c"),Vector3(2,2,1))
		for x in [-10.,10.]:
			Hollow.house(n,x,-7.8,6.5,3.0,4.5,stone,wood,tile,glow,brass)
			P.lantern(n,Vector3(x+3.6,0,-3.0),lite)
		P.box(n,Vector3(0,.6,5.8),Vector3(3,1.2,1.5),wood)
		P.box(n,Vector3(0,1.26,5.8),Vector3(3.3,.15,1.7),brass)
		P.cylinder(n,Vector3(0,1.45,5.8),.4,.54,.35,rock,8)
		var marl:=Species.frame("species:salamander.shell.lily.lantern",0,0)
		sprite(n,"SalamanderMarl",C.SITES[id].marl.at,marl)
		sprite(n,"RatRook",C.SITES[id].rook.at,art("rat"))
	elif id=="underroot_annex":
		# Quiet index chamber: symmetrical shelves and a central lens, clear western exit.
		var ink:=P.material(Color("#494b65"))
		var crystal:=P.material(Color("#9ddfd5"),.8)
		for side in [-1,1]:
			for x in [-12.,-5.,2.,9.,16.]:
				L.solid(n,Vector3(x,1.35,side*9.2),Vector3(3.1,2.7,1.15),rock)
				for level in 3:
					P.box(n,Vector3(x,.55+level*.75,side*8.55),Vector3(3.0,.10,.35),brass)
					for slot in 4:
						P.box(n,Vector3(x-1.05+slot*.67,.8+level*.75,side*8.52),Vector3(.42,.38,.27),ink if slot%2==0 else crystal)
		P.cylinder(n,Vector3(0,.12,0),2.8,2.8,.24,brass,16)
		P.cylinder(n,Vector3(0,.27,0),2.45,2.45,.06,ink,16)
		for i in 12:
			var theta:float=float(i)*TAU/12
			var rune:=P.box(n,Vector3(cos(theta)*2.1,.32,sin(theta)*2.1),Vector3(.15,.04,.42),crystal)
			rune.rotation.y=-theta
		P.box(n,Vector3(8,.7,-3.7),Vector3(2.1,1.4,.7),rock)
		P.box(n,Vector3(8,1.08,-3.3),Vector3(1.65,.36,.1),crystal)
		for x in [-14.,14.]:P.lantern(n,Vector3(x,0,4),lite)
	else:
		# Broken machine gallery; unknown culture, no active machinery claim.
		for x in [-12.,-6.,6.,12.]:
			var pillar:=L.solid(n,Vector3(x,1.8,-7.0),Vector3(1.2,3.6,1.2),rock)
			P.cylinder(n,Vector3(x,3.65,-7.0),.55,.8,.4,brass,8)
			P.box(n,Vector3(x,1.9,-6.35),Vector3(.48,1.8,.1),glow)
		P.cylinder(n,Vector3(0,.3,-6.5),2.3,2.7,.6,rock,12)
		var gear:=P.cylinder(n,Vector3(0,1.9,-6.5),1.5,1.5,.45,brass,16)
		gear.rotation.x=PI*.5
		for i in 12:
			var theta:float=float(i)*TAU/12
			var tooth:=P.box(n,Vector3(cos(theta)*1.6,1.9+sin(theta)*1.6,-6.5),Vector3(.43,.45,.55),brass)
			tooth.rotation.z=theta
		P.cylinder(n,Vector3(0,1.9,-6.18),.62,.62,.23,glow,10).rotation.x=PI*.5
		navigator(n,C.SITES[id].machine.at)
		for i in 5:
			P.box(n,Vector3(7+float(i%3)*.7,.17,5+float(i/3)*.6),Vector3(.55,.34,.48),brass)
	# Survey landmarks and sealed exits are visible but not actual teleports.
	for key in C.SITES.get(id,{}):
		var site:Dictionary=C.SITES[id][key]
		if key!="machine":label(n,site.at+Vector3.UP*2.0,site.name)
	var future: String=C.FUTURE_EXITS.get(id,"")
	if future!="":
		P.box(n,Vector3(-7,1.35,10.7),Vector3(3.0,2.7,.6),rock)
		P.box(n,Vector3(-7,1.45,10.35),Vector3(2.0,1.8,.12),brass)
		label(n,Vector3(-7,3.1,10.7),future)
	if id in ["underroot_lumenwater","underroot_archive"]:
		preload("res://scripts/ch4_lumen_brass_depth.gd").decorate(n,id)
	if id in ["underroot_accord","underroot_annex"]:
		preload("res://scripts/ch4_annex_vault_accord_depth.gd").decorate(n,id)
	return n
