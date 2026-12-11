extends RefCounted
## Independent settlement blockout. No region or service registration.
const Props=preload("res://scripts/underroot/props.gd")
const Landing=preload("res://scripts/underroot/landing.gd")
const START:=Vector3(-16,.65,0)
const END:=Vector3(16,.65,0)
const SERVICES:={"rest_hall":Vector3(-10,0,-5),"provisions":Vector3(0,0,-5),"archive":Vector3(10,0,-5)}
static func build(lite:bool=false)->Node3D:
	var n:=Node3D.new()
	n.name="RootsideRefugePrototype"
	var floor_mat:=Props.material(Color("#384d40"))
	var wall:=Props.material(Color("#3f3a36"))
	var timber:=Props.material(Color("#765441"))
	var roof:=Props.material(Color("#596e59"))
	var path:=Props.material(Color("#a88d65"))
	var brass:=Props.material(Color("#e9be79"),.35)
	Landing.solid(n,Vector3(0,-.35,0),Vector3(40,.7,26),floor_mat)
	for side in [-1,1]:
		Landing.solid(n,Vector3(0,1.4,side*13.2),Vector3(41,2.8,.8),wall)
		Landing.solid(n,Vector3(side*20.2,1.4,0),Vector3(.8,2.8,26),wall)
	Props.box(n,Vector3(0,.035,0),Vector3(38,.07,4.2),path)
	for id in SERVICES:
		var a:Vector3=SERVICES[id]
		Landing.solid(n,a+Vector3(0,1.1,-2.2),Vector3(6,2.2,3.8),timber)
		var cap:=PrismMesh.new()
		cap.size=Vector3(6.8,1.5,4.6)
		Props.mesh(n,cap,a+Vector3(0,2.8,-2.2),roof)
		Props.box(n,a+Vector3(0,.05,2.2),Vector3(2.4,.10,5.0),path)
		Props.box(n,a+Vector3(0,1.15,-.24),Vector3(1.2,1.8,.15),brass)
		var label:=Label3D.new()
		label.text=str(id).replace("_"," ").capitalize()
		label.position=a+Vector3(0,2.6,.2)
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size=40
		label.pixel_size=.009
		n.add_child(label)
		Props.lantern(n,a+Vector3(-2,0,1.0),lite)
		Props.lantern(n,a+Vector3(2,0,1.0),lite)
	for i in 7:
		var x:float=-16.0+i*5.2
		Props.glowcap(n,Vector3(x,0,8.7),1.1)
		Props.glowcap(n,Vector3(x+.7,0,9.5),.57)
		Props.box(n,Vector3(x,.23,6.5),Vector3(1.1,.45,1.7),roof)
	Props.root_arch(n,Vector3(-17,0,0))
	Props.root_arch(n,Vector3(17,0,0))
	return n
