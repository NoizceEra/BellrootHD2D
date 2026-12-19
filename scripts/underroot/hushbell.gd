extends RefCounted
## Original memorial district. Native preview only; collision authored independently of decorative art.
const P=preload("res://scripts/underroot/props.gd")
const L=preload("res://scripts/underroot/landing.gd")
const NAME:="Hushbell Hollow"
const KEEPERS:={"keeper":{"name":"The Lantern Keeper","at":Vector3(-10,0,-2.9),"speech":"I leave a lamp for the travellers who have not found their way home."},"weaver":{"name":"Veil Weaver","at":Vector3(9,0,-2.9),"speech":"The roots remember footsteps. Or so the old weavers say."},"echo":{"name":"The Quiet Echo","at":Vector3(0,0,5.2),"speech":"Some call me a memory. Others call me a trick of the lantern light."}}
static func resident(at:Vector3)->String:
	if not at.is_finite():return ""
	for id in KEEPERS:
		if at.distance_to(KEEPERS[id].at)<=1.8:return id
	return ""
static func tex(name:String,tint:Color,scale:Vector3)->StandardMaterial3D:
	var m:=P.material(tint)
	# ResourceLoader, not a raw Image file load via globalize_path: raw
	# filesystem loads break in exported builds (C02 web gate); the imported
	# texture ships in the bundle and resolves the same on native and web.
	var texture:=ResourceLoader.load("res://art/underroot/hushbell/"+name+".png") as Texture2D
	if texture!=null:
		m.albedo_texture=texture
		m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.uv1_scale=scale
	return m
static func label(n:Node3D,at:Vector3,txt:String)->void:
	var l:=Label3D.new()
	l.text=txt
	l.position=at
	l.font_size=34
	l.pixel_size=.009
	l.modulate=Color("#f5dfb3")
	l.outline_size=8
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	n.add_child(l)
static func branch(n:Node3D,a:Vector3,b:Vector3,r1:float,r2:float,m:Material)->void:
	var v:=b-a
	var mesh:=P.cylinder(n,(a+b)*.5,r2,r1,v.length(),m,7)
	mesh.quaternion=Quaternion(Vector3.UP,v.normalized())
static func crooked_root(n:Node3D,at:Vector3,side:float,m:Material)->void:
	var a:=at
	var b:=a+Vector3(side*.6,2.4,.35)
	var c:=b+Vector3(-side*.85,2.0,-.45)
	var d:=c+Vector3(side*1.9,1.35,.1)
	branch(n,a,b,.75,.48,m)
	branch(n,b,c,.48,.30,m)
	branch(n,c,d,.30,.09,m)
	branch(n,b,b+Vector3(-side*1.3,1.4,.9),.30,.06,m)
	branch(n,a+Vector3(0,.18,0),a+Vector3(side*1.9,.1,1.2),.45,.07,m)
static func window(n:Node3D,at:Vector3,w:float,frame:Material,glow:Material)->void:
	P.box(n,at,Vector3(w+.14,1.0,.13),frame)
	P.box(n,at+Vector3(0,0,.09),Vector3(w,.80,.07),glow)
	P.box(n,at+Vector3(0,0,.15),Vector3(.065,.84,.08),frame)
	P.box(n,at+Vector3(0,0,.15),Vector3(w,.065,.08),frame)
static func house(n:Node3D,x:float,z:float,w:float,h:float,depth:float,stone:Material,wood:Material,slate:Material,glow:Material,trim:Material)->void:
	L.solid(n,Vector3(x,h*.5,z),Vector3(w,h,depth),stone)
	var front:=z+depth*.5
	# Original crooked pitched roof, broad overhang, ridge and chimney.
	var run:=w*.5+.35
	var rise:=h*.53
	var length:=sqrt(run*run+rise*rise)
	for side in [-1,1]:
		var roof:=P.box(n,Vector3(x+side*run*.5,h+rise*.5,z),Vector3(length,.17,depth+.65),slate)
		roof.rotation.z=-side*atan2(rise,run)
		P.box(n,Vector3(x+side*(w*.5-.12),h*.5,front+.12),Vector3(.18,h,.22),wood)
		var beam:=P.box(n,Vector3(x+side*run*.5,h+rise*.5,front+.34),Vector3(length,.17,.20),wood)
		beam.rotation.z=-side*atan2(rise,run)
		window(n,Vector3(x+side*w*.28,h*.54,front+.13),.73,wood,glow)
	P.box(n,Vector3(x,h+rise,z),Vector3(.25,.26,depth+.72),wood)
	P.box(n,Vector3(x+w*.29,h+rise*.67,z-.5),Vector3(.62,1.5,.64),stone)
	P.box(n,Vector3(x+w*.29,h+rise*.67+.78,z-.5),Vector3(.8,.18,.82),trim)
	P.box(n,Vector3(x,.87,front+.14),Vector3(1.03,1.74,.18),wood)
	P.cylinder(n,Vector3(x,1.73,front+.23),.51,.51,.13,wood,12).rotation.x=PI*.5
	P.box(n,Vector3(x+.26,.91,front+.26),Vector3(.1,.1,.1),glow)
	P.box(n,Vector3(x,.10,front+.55),Vector3(1.6,.2,.8),trim)
	P.box(n,Vector3(x,h*.22,front+.11),Vector3(w,.11,.13),wood)
static func build(lite:bool)->Node3D:
	var n:=Node3D.new()
	n.name="HushbellHollow"
	var ground:=tex("stone",Color("#8890a1"),Vector3(16,12,1))
	var stone:=tex("stone",Color("#b9b1c9"),Vector3(2,2,1))
	var slate:=tex("slate",Color("#b5accf"),Vector3(2,3,1))
	var wood:=tex("wood",Color("#c8b6a0"),Vector3(2,2,1))
	var rock:=P.material(Color("#303340"))
	var bark:=P.material(Color("#453540"))
	var path:=tex("stone",Color("#c4b1a6"),Vector3(15,2,1))
	var trim:=P.material(Color("#938896"))
	var brass:=P.material(Color("#b28a52"))
	var glow:=P.material(Color("#ffc77e"),1.1)
	var cold:=P.material(Color("#8bd9cb"),.65)
	L.solid(n,Vector3(0,-.35,0),Vector3(40,.7,26),ground)
	for side in [-1,1]:
		L.solid(n,Vector3(0,1.7,side*13.2),Vector3(41,3.4,.8),rock)
		L.solid(n,Vector3(side*20.2,1.7,0),Vector3(.8,3.4,26),rock)
	# Mask rectangular collision boundaries with uneven original rock formations.
	for side in [-1,1]:
		for i in 12:
			var x:float=-18.6+float(i)*3.4
			var shape:=SphereMesh.new()
			shape.radial_segments=6
			shape.rings=3
			shape.radius=1.0
			shape.height=2.0
			var boulder:=P.mesh(n,shape,Vector3(x,1.3,side*12.55),rock)
			boulder.scale=Vector3(2.2+float(i%3)*.25,1.5+float(i%4)*.35,1.1)
			boulder.rotation.z=float(i%3-1)*.22
	P.box(n,Vector3(0,.035,0),Vector3(38,.07,4.2),path)
	for i in 19:
		var x:float=-18+2.0*i
		for side in [-1,1]:
			var curb:=P.box(n,Vector3(x,.12,side*2.2),Vector3(1.88,.21,.33),trim)
			curb.rotation.y=deg_to_rad(float(i%3-1)*2)
	for i in 4:
		var x:float=-14.0+i*9.3
		house(n,x,-7.2,5.0+float(i%2)*.6,2.5+float(i%3)*.32,5.2,stone,wood,slate,glow,trim)
		P.box(n,Vector3(x,.04,-3.7),Vector3(2.2,.08,3.0),path)
		P.lantern(n,Vector3(x-3.0,0,-3.1),lite)
	# District landmarks: archive cupola and a narrow memorial-house gable.
	P.box(n,Vector3(-4.7,4.18,-7.2),Vector3(1.35,1.4,1.5),stone)
	P.cylinder(n,Vector3(-4.7,5.55,-7.2),.06,.97,1.5,slate,6)
	P.box(n,Vector3(-4.7,4.4,-6.41),Vector3(.48,.72,.08),cold)
	P.box(n,Vector3(4.6,3.75,-4.8),Vector3(1.5,1.0,.5),wood)
	P.cylinder(n,Vector3(4.6,4.65,-4.8),.03,1.0,1.1,slate,4)
	P.box(n,Vector3(4.6,3.9,-4.51),Vector3(.56,.55,.08),glow)
	# Moss is restricted to the verges, keeping the walking route readable.
	var moss:=P.material(Color("#3d5149"))
	for i in 16:
		var x:float=-17.0+i*2.15
		var z:float=8.8+float(i%3)*.7
		var patch:=P.cylinder(n,Vector3(x,.015,z),.52+float(i%3)*.18,.68,.03,moss,7)
		patch.scale.z=.65+float(i%4)*.13
	for i in 6:
		var x:float=-17.0+i*6.8
		crooked_root(n,Vector3(x,0,11.1),-1.0 if i%2==0 else 1.0,bark)
		crooked_root(n,Vector3(x,0,-11.8),1.0 if i%2==0 else -1.0,bark)
		if i%2==0:P.lantern(n,Vector3(x,0,3.3),lite)
		for j in 2:
			var cap:=P.glowcap(n,Vector3(x+float(j)*.8,0,9.0+float(j)*.6),.64+float((i+j)%3)*.15)
			cap.rotation.y=float(i)*.8
	# Memorial grove: irregular stone tablets, no copied iconography.
	for i in 10:
		var x:float=-15.0+float(i)*3.35
		var z:float=7.4+float(i%3)*.65
		if absf(x)<2.2:continue
		var slab:=P.box(n,Vector3(x,.67,z),Vector3(.72,1.27,.3),stone)
		slab.rotation.z=deg_to_rad(float(i%5-2)*5)
		P.cylinder(n,Vector3(x,1.32,z),.35,.35,.28,stone,10).rotation.x=PI*.5
		P.box(n,Vector3(x,.65,z+.18),Vector3(.29,.055,.06),cold)
		P.box(n,Vector3(x,.11,z),Vector3(1.05,.22,.74),trim)
	# Central remembrance bell, visible from the road.
	P.cylinder(n,Vector3(0,.15,6.0),1.65,1.9,.3,stone,10)
	for side in [-1,1]:
		branch(n,Vector3(side*1.35,.3,6),Vector3(side*1.35,3.1,6),.22,.16,wood)
	branch(n,Vector3(-1.6,3.1,6),Vector3(1.6,3.1,6),.16,.16,wood)
	P.cylinder(n,Vector3(0,2.14,6),.42,.8,1.03,brass,12)
	P.cylinder(n,Vector3(0,1.62,6),.8,.83,.15,brass,12)
	P.cylinder(n,Vector3(0,1.43,6),.15,.12,.36,cold,8)
	label(n,Vector3(0,3.65,6),"Remembrance Bell")
	var sprite_texture:=ResourceLoader.load("res://art/underroot/hushbell/echo.png") as Texture2D
	for id in KEEPERS:
		var data:Dictionary=KEEPERS[id]
		var sprite:=Sprite3D.new()
		sprite.name="HushbellResident_"+id
		sprite.texture=sprite_texture
		sprite.pixel_size=.028 if id=="echo" else .030
		sprite.modulate=Color("#e3c69f") if id=="keeper" else Color("#c4abd9") if id=="weaver" else Color("#b9ede2")
		sprite.position=data.at+Vector3.UP*.95
		sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
		sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		n.add_child(sprite)
		label(n,data.at+Vector3.UP*1.9,data.name)
	return n
