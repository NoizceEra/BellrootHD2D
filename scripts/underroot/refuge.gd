extends RefCounted
## Independent settlement blockout. No region or service registration.
const Props=preload("res://scripts/underroot/props.gd")
const Landing=preload("res://scripts/underroot/landing.gd")
const START:=Vector3(-16,.65,0)
const END:=Vector3(16,.65,0)
const SERVICES:={"rest_hall":Vector3(-10,0,-5),"provisions":Vector3(0,0,-5),"archive":Vector3(10,0,-5)}
const SERVICE_TITLES:={"rest_hall":"REST HALL","provisions":"PROVISIONS","archive":"ARCHIVE"}
const SERVICE_POINTS:={"rest":Vector3(-10,0,-7.1),"archive":Vector3(10,0,-7.1)}
static func at_service(id:String,local:Vector3)->bool:
	return local.is_finite() and SERVICE_POINTS.has(id) and local.distance_to(SERVICE_POINTS[id])<=1.3
static func interior(n:Node3D,a:Vector3,id:String,wall:Material,roof:Material,path:Material,brass:Material,lite:bool)->void:
	# Roof-free cutaway rooms, solid side and rear walls, open central doorway.
	var root:=Node3D.new()
	root.name="WalkIn_"+id
	n.add_child(root)
	root.position=a
	var fabric:=Props.material(Color("#805e78") if id=="archive" else Color("#8f7655"))
	Props.box(root,Vector3(0,.02,-2.3),Vector3(5.8,.04,3.8),path)
	for side in [-1,1]:
		Landing.solid(root,Vector3(side*2.9,1.05,-2.2),Vector3(.3,2.1,4.0),wall)
		Landing.solid(root,Vector3(side*2.05,.85,-.24),Vector3(1.65,1.7,.3),wall)
	Landing.solid(root,Vector3(0,1.1,-4.05),Vector3(6,2.2,.3),wall)
	Props.box(root,Vector3(0,.055,-2.1),Vector3(2.6,.06,2.5),fabric)
	Props.box(root,Vector3(0,2.0,-.24),Vector3(2.4,.35,.35),roof)
	if id=="rest":
		for side in [-1,1]:
			Props.box(root,Vector3(side*1.9,.3,-2.65),Vector3(.9,.6,1.8),roof)
			Props.box(root,Vector3(side*1.9,.64,-2.65),Vector3(.85,.12,1.7),fabric)
			Props.box(root,Vector3(side*1.9,.73,-3.1),Vector3(.7,.12,.5),path)
	else:
		for side in [-1,1]:
			for level in 3:
				Props.box(root,Vector3(side*2.3,.45+level*.48,-2.4),Vector3(.7,.10,2.7),roof)
				for slot in 4:
					Props.box(root,Vector3(side*2.3,.65+level*.48,-3.3+slot*.56),Vector3(.45,.3,.36),fabric if slot%2==0 else brass)
	Props.box(root,Vector3(0,.55,-3.75),Vector3(1.5,1.1,.5),roof)
	Props.box(root,Vector3(0,1.12,-3.75),Vector3(1.55,.12,.55),brass)
	var l:=Label3D.new()
	l.text="Rest at the hearth" if id=="rest" else "Read the survey archive"
	l.position=Vector3(0,1.8,-3.6)
	l.visibility_range_end=6.0
	l.font_size=32
	l.pixel_size=.009
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(l)
	Props.lantern(root,Vector3(2.1,0,-3.4),lite)
static func build(lite:bool=false)->Node3D:
	var n:=Node3D.new()
	n.name="RootsideRefugePrototype"
	var floor_mat:=preload("res://scripts/underroot/hushbell.gd").tex("stone",Color("#728477"),Vector3(14,10,1))
	var wall:=Props.material(Color("#3f3a36"))
	var timber:=preload("res://scripts/underroot/hushbell.gd").tex("wood",Color("#c5a17c"),Vector3(2,2,1))
	var roof:=preload("res://scripts/underroot/hushbell.gd").tex("slate",Color("#8da28b"),Vector3(2,2,1))
	var path:=preload("res://scripts/underroot/hushbell.gd").tex("stone",Color("#c3ad8d"),Vector3(5,2,1))
	var brass:=Props.material(Color("#e9be79"),.35)
	Landing.solid(n,Vector3(0,-.35,0),Vector3(40,.7,26),floor_mat)
	for side in [-1,1]:
		Landing.solid(n,Vector3(0,1.4,side*13.2),Vector3(41,2.8,.8),wall)
		Landing.solid(n,Vector3(side*20.2,1.4,0),Vector3(.8,2.8,26),wall)
	Props.box(n,Vector3(0,.035,0),Vector3(38,.07,4.2),path)
	for id in SERVICES:
		var a:Vector3=SERVICES[id]
		if id in ["rest_hall","archive"]:
			interior(n,a,"rest" if id=="rest_hall" else "archive",timber,roof,path,brass,lite)
		else:
			Landing.solid(n,a+Vector3(0,1.1,-2.2),Vector3(6,2.2,3.8),timber)
			var cap:=PrismMesh.new()
			cap.size=Vector3(6.8,1.5,4.6)
			Props.mesh(n,cap,a+Vector3(0,2.8,-2.2),roof)
			Props.box(n,a+Vector3(0,1.15,-.24),Vector3(1.2,1.8,.15),brass)
		Props.box(n,a+Vector3(0,.05,2.2),Vector3(2.4,.10,5.0),path)
		# Distinct visual inlays lead from the central road to each service.
		# These sit above the authored floor and add no navigation collision.
		var accent:=Props.material(Color("#d9a35f") if id=="rest_hall" else (Color("#88c5b2") if id=="provisions" else Color("#b8a6cf")),.12)
		for side in [-1,1]:
			Props.box(n,a+Vector3(side*1.05,.115,2.1),Vector3(.13,.025,3.5),accent)
		Props.box(n,a+Vector3(0,.12,.7),Vector3(1.6,.025,.25),accent)
		var label:=Label3D.new()
		label.name="Landmark_"+id
		label.text=SERVICE_TITLES[id]
		# Label visibility is measured from the elevated camera, not the frog.
		# Place service names above the front beam and prevent roof occlusion.
		label.position=a+Vector3(0,2.8,.8)
		label.modulate=Color("#fff4d9")
		label.outline_modulate=Color("#241a16")
		label.no_depth_test=true
		label.visibility_range_end=30.0
		label.outline_size=9
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size=44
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
	preload("res://scripts/regional_civic_dressing.gd").decorate(n,"underroot",lite)
	return n
