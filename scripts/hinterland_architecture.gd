extends RefCounted
const Sites=preload("res://scripts/hinterland_sites.gd")
const P=preload("res://scripts/underroot/props.gd")
const StaticBatch=preload("res://scripts/static_batch.gd")
static func _label(parent:Node3D,value:String,at:Vector3)->void:
	var n:=Label3D.new()
	n.text=value
	n.position=at
	n.font_size=30
	n.pixel_size=.0055
	n.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	n.visibility_range_end=17
	parent.add_child(n)
static func exterior(parent:Node3D,id:String,site:Dictionary,lite:bool)->Node3D:
	var n:=Node3D.new()
	n.name="Domicile_"+id
	n.position=site.door
	parent.add_child(n)
	var wood:=P.material(Color("7b573e"))
	var reed:=P.material(Color("b9a776"))
	var leaf:=P.material(Color("779462"))
	var stone:=P.material(Color("8b9f9c"))
	var sky:=P.material(Color("b6cde0"))
	var gold:=P.material(Color("dbb875"),.12)
	var dark:=P.material(Color("433a43"))
	# All fronts face the +Z approach. Different roof and wall geometry, not tinted duplicates.
	match site.style:
		"log_cabin":
			for j in 5:
				P.box(n,Vector3(0,.23+j*.32,-1.9),Vector3(3.0,.28,2.4),wood)
			for side in [-1,1]:
				var roof:=P.box(n,Vector3(side*.79,1.96,-1.9),Vector3(1.91,.15,2.85),leaf)
				roof.rotation.z=-side*.42
			P.cylinder(n,Vector3(1,2.18,-2.5),.22,.28,1.05,stone,6)
			P.box(n,Vector3(-.95,1.12,-.66),Vector3(.58,.58,.10),gold)
		"petal_tent":
			P.cylinder(n,Vector3(0,.12,-1.8),1.45,1.45,.24,wood,8)
			for side in [-1,1]:
				var sail:=P.box(n,Vector3(side*.7,1.04,-1.8),Vector3(1.92,.12,2.7),reed if side==1 else leaf)
				sail.rotation.z=side*.78
			P.cylinder(n,Vector3(0,1.28,-1.85),.055,.055,2.56,wood,6)
			for side in [-1,1]:P.cylinder(n,Vector3(side*1.34,.45,-.45),.04,.07,.9,wood,6)
		"root_shrine":
			P.box(n,Vector3(0,.22,-1.55),Vector3(3.1,.44,2.5),stone)
			for side in [-1,1]:
				var trunk:=P.cylinder(n,Vector3(side*1.03,1.25,-1.7),.20,.42,2.5,wood,7)
				trunk.rotation.z=side*.20
			P.cylinder(n,Vector3(0,2.49,-1.7),.12,1.65,.63,leaf,7)
			P.cylinder(n,Vector3(0,1.54,-1.35),.17,.45,.52,gold,8)
		"sail_house":
			P.box(n,Vector3(0,.25,-1.8),Vector3(3.25,.5,2.7),stone)
			for side in [-1,1]:
				P.cylinder(n,Vector3(side*1.25,1.18,-1.7),.09,.12,2.36,wood,7)
				var sail:=P.box(n,Vector3(side*.63,1.94,-1.8),Vector3(1.7,.09,2.95),sky)
				sail.rotation.z=side*.48
			P.box(n,Vector3(0,1.04,-2.76),Vector3(2.2,1.55,.18),sky)
		"lens_tower":
			P.cylinder(n,Vector3(0,.82,-1.9),.91,1.22,1.64,stone,8)
			P.cylinder(n,Vector3(0,1.85,-1.9),1.02,.82,.42,sky,8)
			P.cylinder(n,Vector3(0,2.34,-1.9),.30,1.08,.62,sky,10)
			var lens:=P.cylinder(n,Vector3(0,2.01,-.83),.43,.43,.18,gold,10)
			lens.rotation.x=PI*.5
			P.cylinder(n,Vector3(0,2.9,-1.9),.075,.11,.65,gold,6)
		"canopy_tent":
			P.cylinder(n,Vector3(0,.12,-1.7),1.4,1.4,.24,wood,8)
			P.cylinder(n,Vector3(0,1.44,-1.7),.13,1.58,.95,sky,8)
			for j in 4:
				var a:=float(j)*TAU/4.0+.78
				P.cylinder(n,Vector3(cos(a)*1.08,.67,-1.7+sin(a)*1.08),.06,.09,1.34,wood,6)
			P.box(n,Vector3(0,.33,-2.24),Vector3(1.64,.36,.65),reed)
		"reed_hut":
			P.cylinder(n,Vector3(0,.74,-1.8),1.12,1.25,1.48,reed,10)
			P.cylinder(n,Vector3(0,1.77,-1.8),.09,1.43,.95,leaf,10)
			for j in (4 if lite else 8):
				var a:=float(j)*TAU/8.0
				P.cylinder(n,Vector3(cos(a)*1.13,.7,-1.8+sin(a)*1.13),.035,.055,1.4,wood,6)
		"shell_dome":
			P.cylinder(n,Vector3(0,.26,-1.8),1.44,1.5,.52,stone,10)
			var dome:=SphereMesh.new()
			dome.radius=1.25
			dome.height=1.65
			dome.radial_segments=12
			dome.rings=5
			P.mesh(n,dome,Vector3(0,.96,-1.8),leaf)
			for j in 3:
				P.cylinder(n,Vector3(0,.90+j*.35,-1.8),1.26-j*.22,1.30-j*.22,.085,reed,10)
		"stilt_house":
			for x in [-1.12,1.12]:
				for z in [-2.7,-.8]:P.cylinder(n,Vector3(x,.39,z),.09,.12,.78,wood,6)
			P.box(n,Vector3(0,.81,-1.75),Vector3(3,.19,2.7),wood)
			P.box(n,Vector3(0,1.42,-1.85),Vector3(2.55,1.03,2.18),reed)
			for side in [-1,1]:
				var roof:=P.box(n,Vector3(side*.72,2.11,-1.85),Vector3(1.7,.14,2.65),leaf)
				roof.rotation.z=-side*.37
			for j in 3:P.box(n,Vector3(0,.1+j*.13,-.12-j*.22),Vector3(.95,.13,.25),wood)
	# Approach threshold, dark entry inset and matching lamp. Exterior is solid, entry via existing interaction.
	P.box(n,Vector3(0,.05,.05),Vector3(1.45,.08,.8),gold)
	P.box(n,Vector3(0,.62,-.55),Vector3(.70,1.15,.10),dark)
	P.cylinder(n,Vector3(.83,.75,-.36),.09,.12,.20,gold,6)
	_label(n,site.name,Vector3(0,2.9,-.45))
	# Only building footprint, no collider over the interaction point.
	var body:=StaticBody3D.new()
	var shape:=CollisionShape3D.new()
	var box:=BoxShape3D.new()
	box.size=Vector3(2.4,1.7,2.15)
	shape.shape=box
	body.position=Vector3(0,.85,-1.8)
	body.add_child(shape)
	n.add_child(body)
	# Range-cull the whole domicile (91 meshes over 9 sites): ~3m buildings
	# are not far silhouettes, so they must not draw across the region.
	# Settlement-attach distances; collider and 17m label untouched.
	for m in n.find_children("*","MeshInstance3D",true,false):
		m.visibility_range_end=40.0 if lite else 62.0
		m.visibility_range_end_margin=6.0
	# Draw-call ratchet (opt wave 36): static domicile prims join per
	# material (shadow mode preserved by the join); collider body and
	# 17m label are not MeshInstances and stay untouched.
	StaticBatch.join_kit_landmarks(n,0,true,40.0 if lite else 62.0,6.0)
	return n
static func build_region(world:Node3D,region:String,lite:bool)->Node3D:
	var n:=Node3D.new()
	n.name="HiddenDomiciles_"+region
	world.add_child(n)
	for id in Sites.SITES:
		var site:Dictionary=Sites.SITES[id]
		if site.region==region:exterior(n,id,site,lite)
	return n
static func room_details(world:Node,id:String,c:Vector3)->void:
	var wood:=P.material(Color("725c49"))
	var root:=P.material(Color("5d7359"))
	var glow:=P.material(Color("a9d7bb"),.35)
	var brass:=P.material(Color("c8a465"))
	if Sites.PASSAGES.has(id):
		for x in [-4.5,4.5]:
			for z in [-2.6,0.0,2.0]:
				world._cyl(c+Vector3(x,1.1,z),.21,.44,2.2,root,7)
				world._cyl(c+Vector3(x,2.25,z),.08,.65,.32,glow,7)
		world._box(c+Vector3(0,.045,-1.8),Vector3(3.5,.07,2.1),root)
		for j in 2:
			var x:float=-3.7 if j==0 else 3.7
			world._box(c+Vector3(x,.05,2.7),Vector3(1.25,.08,.82),glow)
			var sign:=Label3D.new()
			sign.text=Sites.SITES[Sites.PASSAGES[id][j]].name
			sign.position=c+Vector3(x,1.25,2.7)
			sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			sign.font_size=26
			sign.pixel_size=.005
			world.add_child(sign)
	else:
		# Distinct regional furniture accent and tangible clue pedestal.
		var site:Dictionary=Sites.SITES[id]
		var mat:Material=wood if site.region=="chimecross" else brass if site.region=="cloudgrove" else root
		world._box(c+Vector3(0,.04,-1.3),Vector3(1.1,.06,.8),mat)
		world._box(c+Vector3(0,.49,-2.1),Vector3(.72,.9,.52),mat)
		world._box(c+Vector3(0,.99,-2.1),Vector3(.49,.10,.31),glow)
		for key in Sites.PASSAGES:
			if id in Sites.PASSAGES[key]:
				# Small floor grate, not a mandatory main-story door.
				world._box(c+Vector3(3,.06,2.15),Vector3(.86,.08,.82),wood)
				for j in 3:world._box(c+Vector3(2.7+j*.3,.12,2.15),Vector3(.08,.04,.74),brass)
