extends RefCounted
## Original procedural preview kit. No external assets, no physics authority.
static func material(color:Color,emission:float=0.0)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=color
	m.roughness=0.9
	if emission>0.0:
		m.emission_enabled=true
		m.emission=color
		m.emission_energy_multiplier=emission
	return m

static func mesh(parent:Node3D,shape:Mesh,at:Vector3,mat:Material)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=shape
	n.material_override=mat
	n.position=at
	parent.add_child(n)
	return n

static func box(parent:Node3D,at:Vector3,size:Vector3,mat:Material)->MeshInstance3D:
	var shape:=BoxMesh.new()
	shape.size=size
	return mesh(parent,shape,at,mat)

static func cylinder(parent:Node3D,at:Vector3,top:float,bottom:float,height:float,mat:Material,sides:int=8)->MeshInstance3D:
	var shape:=CylinderMesh.new()
	shape.top_radius=top
	shape.bottom_radius=bottom
	shape.height=height
	shape.radial_segments=sides
	shape.rings=0
	return mesh(parent,shape,at,mat)

static func lantern(parent:Node3D,at:Vector3,lite:bool)->Node3D:
	var n:=Node3D.new()
	n.name="SurveyLantern"
	parent.add_child(n)
	n.position=at
	var wood:=material(Color("#50372b"))
	var brass:=material(Color("#a77743"))
	var glow:=material(Color("#ffc477"),1.0)
	cylinder(n,Vector3(0,0.70,0),0.12,0.18,1.4,wood)
	box(n,Vector3(0,1.49,0),Vector3(0.43,0.11,0.43),brass)
	box(n,Vector3(0,1.73,0),Vector3(0.32,0.4,0.32),glow)
	cylinder(n,Vector3(0,2.0,0),0.04,0.36,0.2,brass,4)
	if not lite:
		var light:=OmniLight3D.new()
		light.position=Vector3(0,1.75,0)
		light.light_color=Color("#ffc27b")
		light.light_energy=1.3
		light.omni_range=4.0
		light.shadow_enabled=false
		light.distance_fade_enabled=true
		light.distance_fade_begin=42.0
		light.distance_fade_length=16.0
		n.add_child(light)
	return n

static func glowcap(parent:Node3D,at:Vector3,scale_factor:float)->Node3D:
	var n:=Node3D.new()
	n.name="Glowcap"
	parent.add_child(n)
	n.position=at
	n.scale=Vector3.ONE*scale_factor
	cylinder(n,Vector3(0,.32,0),.09,.13,.64,material(Color("#c3ab81")))
	cylinder(n,Vector3(0,.69,0),.18,.48,.28,material(Color("#67c7ba"),.65),10)
	cylinder(n,Vector3(0,.54,0),.38,.28,.07,material(Color("#e2d1a0"),.2),10)
	return n

static func root_arch(parent:Node3D,at:Vector3)->Node3D:
	var n:=Node3D.new()
	n.name="RootArch"
	parent.add_child(n)
	n.position=at
	var bark:=material(Color("#674b3c"))
	for side in [-1,1]:
		var stem:=cylinder(n,Vector3(0,1.65,side*3.1),.35,.62,3.3,bark)
		stem.rotation.x=deg_to_rad(-side*12.0)
		var upper:=cylinder(n,Vector3(0,3.35,side*1.9),.34,.42,2.9,bark)
		upper.rotation.x=deg_to_rad(-side*63.0)
	box(n,Vector3(0,4.0,0),Vector3(.8,.65,2.1),bark)
	return n
