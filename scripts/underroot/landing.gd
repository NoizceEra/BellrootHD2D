extends RefCounted
## Standalone local-coordinate prototype. Never registered as a game region.
const Props=preload("res://scripts/underroot/props.gd")
const START:=Vector3(-16.0,0.65,0.0)
const END:=Vector3(16.0,0.65,0.0)
const HALF_X:=20.0
const HALF_Z:=11.0

static func solid(parent:Node3D,at:Vector3,size:Vector3,mat:Material)->StaticBody3D:
	var body:=StaticBody3D.new()
	parent.add_child(body)
	body.position=at
	var shape:=BoxShape3D.new()
	shape.size=size
	var hit:=CollisionShape3D.new()
	hit.shape=shape
	body.add_child(hit)
	Props.box(body,Vector3.ZERO,size,mat)
	return body

static func build(lite:bool=false)->Node3D:
	var world:=Node3D.new()
	world.name="UnderrootLandingPrototype"
	var floor_mat:=Props.material(Color("#334c43"))
	var wall_mat:=Props.material(Color("#3c3835"))
	var path_mat:=Props.material(Color("#a58b67"))
	var water_mat:=Props.material(Color("#247579"),.16)
	var stone:=Props.material(Color("#61756a"))
	solid(world,Vector3(0,-.35,0),Vector3(40,.7,22),floor_mat)
	for side in [-1,1]:
		solid(world,Vector3(0,1.4,side*11.2),Vector3(41,2.8,.8),wall_mat)
		solid(world,Vector3(side*20.2,1.4,0),Vector3(.8,2.8,22),wall_mat)
	Props.box(world,Vector3(0,.025,0),Vector3(38,.05,4.2),path_mat)
	for side in [-1,1]:
		Props.box(world,Vector3(1,.04,side*5.8),Vector3(13,.06,5.2),water_mat)
		for i in 6:
			var x:float=-16.0+float(i)*6.4
			Props.lantern(world,Vector3(x,0,side*3.05),lite)
			Props.glowcap(world,Vector3(x+1.4,0,side*8.0),.7+float(i%3)*.23)
			Props.glowcap(world,Vector3(x+2.15,0,side*8.7),.48)
			Props.box(world,Vector3(x,.25,side*9.7),Vector3(1.8,.5,.7),stone)
	# Small, bounded dressing pass: alternating flagstones, irregular bank rocks,
	# and flat water glints. These are visuals only, not navigation or hazards.
	var tile_a:=Props.material(Color("#b79c76"))
	var tile_b:=Props.material(Color("#927b5e"))
	var bank:=Props.material(Color("#435b50"))
	var ripple:=Props.material(Color("#76b8ad"),.18)
	for i in 16:
		var x:float=-14.4+float(i)*1.92
		var tile:=Props.box(world,Vector3(x,.065,0),Vector3(1.78,.025,3.65),tile_a if i%3!=0 else tile_b)
		tile.rotation.y=deg_to_rad(float(i%3-1)*.7)
	for side in [-1,1]:
		for i in 5:
			var x:float=-15.0+float(i)*7.3
			var rock:=Props.cylinder(world,Vector3(x,.25,side*9.0),.36,.72,.50,bank,5)
			rock.rotation.y=float(i)*.77
		for i in 4:
			Props.box(world,Vector3(-3.5+float(i)*2.5,.078,side*(4.7+float(i%2)*.6)),Vector3(1.3,.012,.045),ripple)
	for x in [-11.0,11.0]:
		Props.root_arch(world,Vector3(x,0,0))
	for side in [-1,1]:
		Props.box(world,Vector3(side*16.0,.10,0),Vector3(3.6,.16,5.1),stone)
		Props.box(world,Vector3(side*16.0,.22,2.1),Vector3(.9,.35,.9),Props.material(Color("#deb278"),.3))
	return world

static func decorate_view(root:Node3D,lite:bool)->Camera3D:
	var env:=WorldEnvironment.new()
	var e:=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("#172e32")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("#c0d3c1")
	e.ambient_light_energy=.75
	env.environment=e
	root.add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-55,-30,0)
	sun.light_color=Color("#efd5b5")
	sun.light_energy=1.05
	sun.shadow_enabled=not lite
	root.add_child(sun)
	var cam:=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=32
	root.add_child(cam)
	cam.position=Vector3(0,29,26)
	cam.look_at(Vector3(0,0,0))
	cam.current=true
	return cam
