extends RefCounted
const B=preload("res://scripts/bark_caverns.gd")
const P=preload("res://scripts/underroot/props.gd")
static func label(world:Node,at:Vector3,title:String)->void:
	var n:=Label3D.new()
	n.text=title
	n.position=at+Vector3(0,1.45,0)
	n.font_size=28
	n.pixel_size=.005
	n.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	world.add_child(n)
## Code dressing joins into one mesh per material (C04.8, civic #773 /
## ecology #756 pattern): parts maps Material -> [[Mesh, Transform3D]].
## Colliders, labels, trader host and habitat stay separate nodes.
static func box(parts:Dictionary,at:Vector3,s:Vector3,m:Material)->void:
	var shape:=BoxMesh.new();shape.size=s
	if not parts.has(m):parts[m]=[]
	parts[m].append([shape,Transform3D(Basis.IDENTITY,at)])
static func cyl(parts:Dictionary,at:Vector3,a:float,b:float,h:float,m:Material,sides:int,tilt_z:float=0.0)->void:
	var shape:=CylinderMesh.new();shape.top_radius=a;shape.bottom_radius=b;shape.height=h;shape.radial_segments=sides;shape.rings=1
	if not parts.has(m):parts[m]=[]
	parts[m].append([shape,Transform3D(Basis(Vector3(0,0,1),tilt_z),at)])
static func entrance(world:Node,at:Vector3,title:String)->void:
	# External portal marker (interiors hinterland rooms): same 3 boxes,
	# joined to 2 meshes by material.
	var parts:Dictionary={}
	box(parts,at+Vector3(0,.04,0),Vector3(1.3,.08,.85),P.material(Color("715c4d")))
	var glow:=P.material(Color("c4b58a"),.2)
	for x in [-.45,.45]:
		box(parts,at+Vector3(x,.09,0),Vector3(.12,.07,.7),glow)
	commit_parts(world,"entrance",parts)
	label(world,at,title)
static func commit_parts(world:Node,id:String,parts:Dictionary)->void:
	var host:=Node3D.new();host.name="BarkCavernArt_"+id;world.add_child(host)
	var i:=0
	for m in parts:
		var st:=SurfaceTool.new()
		for part in parts[m]:st.append_from(part[0],0,part[1])
		var joined:=P.mesh(host,st.commit(),Vector3.ZERO,m)
		joined.name="BarkDressing_"+str(i);i+=1
		joined.visibility_range_end=58.0
static func build(world:Node,id:String,c:Vector3)->void:
	var r:Dictionary=B.ROOMS[id]
	var stone:=P.material(Color(r.palette[0]))
	var light:=P.material(Color(r.palette[1]),.28)
	var earth:=P.material(Color(r.palette[0]).darkened(.32))
	var parts:Dictionary={}
	box(parts,c+Vector3(0,-.5,0),Vector3(12,1,9),earth)
	box(parts,c+Vector3(0,1.25,-4.75),Vector3(12,2.5,.5),stone)
	world._collider(c+Vector3(0,1.25,-4.75),Vector3(12,2.5,.5))
	for x in [-6.25,6.25]:
		box(parts,c+Vector3(x,1,0),Vector3(.5,2,9),stone)
		world._collider(c+Vector3(x,1,0),Vector3(.5,2,9))
	world._collider(c+Vector3(0,1,4.7),Vector3(12,2,.4))
	for x in [-4.75,4.75]:
		for z in [-3.3,-.3,2.1]:
			match id:
				"seedroot_burrow":
					cyl(parts,c+Vector3(x,.85,z),.15,.4,1.7,stone,7)
					cyl(parts,c+Vector3(x,1.78,z),.08,.65,.35,light,6)
				"starweft_crypt":
					cyl(parts,c+Vector3(x,.75,z),.035,.43,1.5,light,5)
					box(parts,c+Vector3(x,.08,z),Vector3(.8,.16,.8),stone)
				"shellsong_grotto":
					cyl(parts,c+Vector3(x,.18,z),.38,.43,.36,stone,10)
					cyl(parts,c+Vector3(x,.45,z),.13,.48,.24,light,9)
	if r.get("form","")=="archive":
		for x in [-4.4,4.4]:
			for z in [-3.2,-1.8,2.0]:
				box(parts,c+Vector3(x,.72,z),Vector3(.8,1.44,.45),stone)
				for y in [.45,1.02]:box(parts,c+Vector3(x,y,z+.26),Vector3(.65,.16,.12),light)
		match id:
			"bramble_archive":
				# Seed weights on a low carved root press.
				box(parts,c+Vector3(0,.32,-1.4),Vector3(1.45,.64,.78),stone)
				for x in [-.48,0.0,.48]:
					cyl(parts,c+Vector3(x,.76,-1.4),.11,.20,.24,light,7)
			"starweft_orrery":
				cyl(parts,c+Vector3(0,.26,-1.4),.12,.40,.52,stone,8)
				for j in 3:
					cyl(parts,c+Vector3(0,.70+j*.27,-1.4),.57-j*.14,.57-j*.14,.065,light,12,.2*j)
			"shellsong_cistern":
				cyl(parts,c+Vector3(0,.15,-1.4),.80,.9,.30,stone,12)
				cyl(parts,c+Vector3(0,.32,-1.4),.70,.70,.04,light,12)
				for x in [-.60,.60]:
					cyl(parts,c+Vector3(x,.53,-1.4),.07,.17,.42,stone,7)
	elif r.get("form","")=="sanctuary":
		for x in [-4.0,4.0]:
			for z in [-2.8,1.0]:
				cyl(parts,c+Vector3(x,.14,z),.68,.8,.28,stone,10)
				cyl(parts,c+Vector3(x,.4,z),.25,.48,.24,light,8)
		box(parts,c+Vector3(-2.8,.03,-1.3),Vector3(1.8,.06,1.3),light)
		match id:
			"wickbun_nest":
				for x in [-3.5,-2.1]:
					cyl(parts,c+Vector3(x,.17,-2.0),.13,.28,.34,stone,7)
			"starpip_nest":
				for x in [-3.5,-2.1]:
					cyl(parts,c+Vector3(x,.53,-2.0),.04,.20,1.06,light,5)
			"inknewt_nest":
				cyl(parts,c+Vector3(-2.8,.08,-2.15),.64,.71,.16,stone,12)
				cyl(parts,c+Vector3(-2.8,.18,-2.15),.56,.56,.04,light,12)
		var habitat=load("res://scripts/hinterland_chorling_habitats.gd").new()
		habitat.name="NestHabitat_"+id
		habitat.world=world as Node3D
		world.add_child(habitat)
		habitat.add_sighting(r.chorling,c+Vector3(-2.8,0,-1.3))
	if B.TRADERS.has(id):
		var trader:Dictionary=B.TRADERS[id]
		var pos:=B.trade_spot(c)
		var host:=Node3D.new()
		host.position=pos
		world.add_child(host)
		var sheet:=load("res://art/heroes/"+trader.art+".png") as Texture2D
		if sheet!=null:
			var sprite:=preload("res://scripts/hinterland_resident_idle.gd").new()
			sprite.configure(sheet,world as Node3D)
			host.add_child(sprite)
		label(world,pos,trader.name)
		box(parts,pos+Vector3(.75,.25,0),Vector3(.75,.5,.65),stone)
		cyl(parts,pos+Vector3(.75,.62,0),.17,.23,.24,light,8)
	var entrance_stone:=P.material(Color("715c4d"))
	var entrance_glow:=P.material(Color("c4b58a"),.2)
	for n in r.links.size():
		var at:=B.exit_spot(c,n)
		var target:String=r.links[n]
		box(parts,at+Vector3(0,.04,0),Vector3(1.3,.08,.85),entrance_stone)
		for x in [-.45,.45]:
			box(parts,at+Vector3(x,.09,0),Vector3(.12,.07,.7),entrance_glow)
		label(world,at,B.ROOMS[target].name if B.ROOMS.has(target) else target.replace("_"," ").capitalize())
	var cache:=B.cache(c)
	box(parts,cache+Vector3(0,.21,-.65),Vector3(1,.42,.64),stone)
	box(parts,cache+Vector3(0,.46,-.65),Vector3(1.04,.10,.69),light)
	label(world,cache,"Quiet discovery" if r.foes.is_empty() else "Guarded root cache")
	# Narrow shallow visual inlays, not collision barriers; leave two open combat approaches.
	for x in [-2.1,2.1]:
		box(parts,c+Vector3(x,.022,0),Vector3(.10,.035,5.2),light)
	commit_parts(world,id,parts)

	preload("res://scripts/bark_room_ecology.gd").attach(world as Node3D,id,c,preload("res://scripts/lite.gd").on())
