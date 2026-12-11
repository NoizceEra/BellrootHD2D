extends RefCounted
const P=preload("res://scripts/underroot/props.gd")
const L=preload("res://scripts/underroot/landing.gd")
const C=preload("res://scripts/underroot/deep_catalog.gd")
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
	var im:=Image.load_from_file(ProjectSettings.globalize_path("res://art/underroot/deep/"+id+".png"))
	return ImageTexture.create_from_image(im) if im!=null else null
static func build(id:String,lite:bool)->Node3D:
	var n:=Node3D.new()
	n.name="Deep_"+id
	var is_water:=id=="underroot_lumenwater"
	var is_accord:=id=="underroot_accord"
	var stone:=P.material(Color("#3d5554") if is_water else Color("#635449") if is_accord else Color("#38434f"))
	var rock:=P.material(Color("#283f40") if is_water else Color("#493e39") if is_accord else Color("#252c39"))
	var road:=P.material(Color("#9b927b") if is_accord else Color("#829b96"))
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
	else:
		# Broken machine gallery; unknown culture, no active machinery claim.
		for x in [-12.,-6.,6.,12.]:
			var pillar:=L.solid(n,Vector3(x,1.8,-7.0),Vector3(1.2,3.6,1.2),rock)
			P.cylinder(n,Vector3(x,3.65,-7.0),.55,.8,.4,brass,8)
			P.box(n,Vector3(x,1.9,-6.35),Vector3(.48,1.8,.1),glow)
		P.cylinder(n,Vector3(0,.3,-4),2.3,2.7,.6,rock,12)
		var gear:=P.cylinder(n,Vector3(0,1.9,-4),1.5,1.5,.45,brass,16)
		gear.rotation.x=PI*.5
		for i in 12:
			var theta:float=float(i)*TAU/12
			var tooth:=P.box(n,Vector3(cos(theta)*1.6,1.9+sin(theta)*1.6,-4),Vector3(.43,.45,.55),brass)
			tooth.rotation.z=theta
		P.cylinder(n,Vector3(0,1.9,-3.68),.62,.62,.23,glow,10).rotation.x=PI*.5
		for i in 5:
			P.box(n,Vector3(7+float(i%3)*.7,.17,5+float(i/3)*.6),Vector3(.55,.34,.48),brass)
	# Survey landmarks and sealed exits are visible but not actual teleports.
	for key in C.SITES.get(id,{}):
		var site:Dictionary=C.SITES[id][key]
		label(n,site.at+Vector3.UP*2.0,site.name)
	var future: String=C.FUTURE_EXITS.get(id,"")
	if future!="":
		P.box(n,Vector3(-7,1.35,10.7),Vector3(3.0,2.7,.6),rock)
		P.box(n,Vector3(-7,1.45,10.35),Vector3(2.0,1.8,.12),brass)
		label(n,Vector3(-7,3.1,10.7),future)
	return n
