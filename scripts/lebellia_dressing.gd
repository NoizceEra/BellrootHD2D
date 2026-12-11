extends RefCounted
## Capital art direction: compact, authored clusters, not random street clutter.
const CENTER:=Vector3(420,0,0)
const Lite:=preload("res://scripts/lite.gd")
const TRUNK:=preload("res://art/models/great_trunk.glb")
const TREES:=[preload("res://art/models/blossom_tree.glb"),preload("res://art/models/fruit_tree.glb"),preload("res://art/models/gold_tree.glb")]
const FLOWERS:=[preload("res://art/models/flowers_blue.glb"),preload("res://art/models/flowers_gold.glb"),preload("res://art/models/flowers_pink.glb")]
const STALL:=preload("res://art/models/stall.glb")
const ARCH:=preload("res://art/models/arch.glb")
const BELL:=preload("res://art/models/bell_post.glb")
const LANTERNS:=preload("res://art/models/lantern_string.glb")
const FERN:=preload("res://art/models/fern.glb")
const BOARD:=preload("res://art/models/noticeboard.glb")
const ROCK:=preload("res://art/models/mossy_rock.glb")
static func at(x:float,z:float,y:float=0)->Vector3:
	return CENTER+Vector3(x,y,z)
static func tag(node:Node,id:String)->void:node.name=id
static func bench(w:Node,p:Vector3,yaw:float)->void:
	var group:=Node3D.new()
	group.position=p
	group.rotation.y=yaw
	w.add_child(group)
	var wood:Material=w.mats.wood
	for spec in [[Vector3(0,.44,0),Vector3(1.8,.16,.55)],[Vector3(0,.83,-.22),Vector3(1.8,.36,.12)],[Vector3(-.65,.22,0),Vector3(.17,.44,.46)],[Vector3(.65,.22,0),Vector3(.17,.44,.46)]]:
		var mesh:=BoxMesh.new()
		mesh.size=spec[1]
		w._mesh(mesh,spec[0],wood,group)
static func planter(w:Node,x:float,z:float,idx:int,stone:Material)->void:
	w._cyl(at(x,z,.15),.91,1.04,.30,stone,10)
	w._cyl(at(x,z,.31),.79,.79,.05,w.mats.grass,10)
	w._prop(FLOWERS[idx%FLOWERS.size()],at(x,z,.34),.83)
static func lantern(w:Node,x:float,z:float,light:bool=false)->void:
	w._cyl(at(x,z,1.05),.07,.12,2.1,w.mats.wood,7)
	w._box(at(x,z,2.22),Vector3(.34,.42,.34),w.mats.window)
	w._cyl(at(x,z,2.53),.04,.32,.24,w.mats.roof_blue,6)
	if light and not Lite.on():w._light(at(x,z,2.15),Color("ffd091"),.8,4.0,false)
static func bark_texture(base:Color,seed_value:int)->ImageTexture:
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	var img:=Image.create(64,64,false,Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var bend:=sin(float(y)*.12)*1.9+sin(float(y)*.27+float(x)*.2)*.8
			var grain:=fposmod(float(x)+bend,9.0)
			var shade:=.12+rng.randf_range(0,.15)
			if grain<1.4:shade+=.36
			elif grain<2.8:shade-=.09
			img.set_pixel(x,y,base.darkened(clampf(shade,0.0,.75)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
static func heart(w:Node,wall:Material,gold:Material)->void:
	# One matching reserved 12×12 footprint; roots remain within or above it.
	w._collider(at(0,0,1.0),Vector3(12,2,12))
	var tree:Node3D=w._prop(TRUNK,at(0,0),1.0)
	tree.name="LebelliaHeartroot"
	tree.scale=Vector3(.64,1.18,.64)
	var bark:Material=w._mat(bark_texture(Color("79563d"),831),.32)
	var dark_bark:Material=w._mat(bark_texture(Color("503d2c"),832),.36)
	for mesh_node in tree.find_children("*","MeshInstance3D",true,false):
		var m:MeshInstance3D=mesh_node
		if m.mesh!=null and m.mesh.get_surface_count()>=2:
			m.set_surface_override_material(0,bark)
			m.set_surface_override_material(1,dark_bark)
	# High foliage crown, deliberately above the normal player camera.
	var leaf:Material=w._mat(Pixel.noise_tex(Color("57743d"),"",721),.65)
	var leaf2:Material=w._mat(Pixel.noise_tex(Color("9a9b49"),"",722),.65)
	for i in 9:
		var angle:=float(i)*TAU/9
		var crown:=SphereMesh.new()
		crown.radius=3.9
		crown.height=5.2
		crown.radial_segments=9
		crown.rings=5
		w._mesh(crown,at(cos(angle)*5.0,sin(angle)*4.4,25.0+sin(angle*3)*1.8),leaf if i%3 else leaf2)
	# Old masonry foundation, lantern niches and civic bells in the ring.
	w._cyl(at(0,0,.18),6.0,6.0,.36,wall,16)
	for i in 8:
		var angle:=float(i)*TAU/8
		var x:=cos(angle)*7.5
		var z:=sin(angle)*7.5
		lantern(w,x,z,i%2==0)
	for x in [-10.0,10.0]:
		w._prop(BELL,at(x,-8),.65)
	# Planted root pockets leave the cardinal walks open; old stones, ferns and
	# flowers give the historic tree a lived-in base rather than a bare disk.
	for i in 8:
		var a:=float(i)*TAU/8+.39
		var px:=cos(a)*5.2
		var pz:=sin(a)*5.2
		w._prop(FERN,at(px,pz,.2),1.2,a)
		w._prop(ROCK,at(px*.91,pz*.91,.2),.6,a)
		w._prop(FLOWERS[i%3],at(px*1.07,pz*1.07,.2),.95,a)
	for r in [[-5.2,11.8],[5.2,11.8],[-5.2,-11.8],[5.2,-11.8],[-11.8,5.2],[11.8,5.2],[-11.8,-5.2],[11.8,-5.2]]:
		planter(w,float(r[0]),float(r[1]),int(absf(float(r[0]))+float(r[1]))%3,wall)
	# Social seating faces inward without covering the guide or plaza routes.
	for r in [[-10,0,PI/2],[10,0,-PI/2],[-9,10,0],[9,10,0],[-9,-10,PI],[9,-10,PI]]:
		bench(w,at(r[0],r[1]),r[2])
static func facades(w:Node,b:Dictionary,roof:Material,stone:Material,gold:Material)->void:
	var x:=float(b.x)
	var z:=float(b.z)
	var width:=float(b.w)
	var depth:=float(b.d)
	var h:=float(b.h)
	var front:=z+depth/2
	var wood:Material=w.mats.wood
	var civic:bool=str(b.district) in ["archive","crown","guild","embassy","watch"]
	# Window mullions, stone footings, horizontal timber bands and roof cornices.
	w._box(at(x,z,.22),Vector3(width,.44,depth),stone)
	for side in [-1.0,1.0]:
		for yy in [1.45,h*.62]:
			var wx:float=x+float(side)*width*.29
			w._box(at(wx,front+.065,yy),Vector3(.8,.95,.10),w.mats.window)
			w._box(at(wx,front+.12,yy),Vector3(.10,1.0,.09),wood)
			w._box(at(wx,front+.12,yy),Vector3(.90,.10,.09),wood)
			w._box(at(wx,front+.15,yy-.52),Vector3(1.05,.13,.28),stone)
		w._box(at(x+side*(width/2-.25),front+.05,h/2),Vector3(.26,h,.15),wood)
		w._box(at(x+side*(width/2-.45),z,h-.15),Vector3(.28,.3,depth),gold)
	w._box(at(x,front+.08,h*.46),Vector3(width,.17,.19),wood)
	w._box(at(x,front+.08,h-.12),Vector3(width,.19,.19),wood)
	w._box(at(x,front+.1,1.12),Vector3(1.55,2.2,.16),wood)
	w._box(at(x,front+.19,2.26),Vector3(1.82,.16,.25),gold)
	# The side elevations are visible along the broad streets as well.
	for side in [-1.0,1.0]:
		var sx:float=x+float(side)*(width/2+.04)
		w._box(at(sx,z,h*.46),Vector3(.12,.18,depth),wood)
		for off in [-.27,.27]:
			var pz:float=z+float(off)*depth
			w._box(at(sx,pz,1.5),Vector3(.10,.92,.74),w.mats.window)
			w._box(at(sx+float(side)*.07,pz,1.5),Vector3(.10,.96,.09),wood)
			w._box(at(sx+float(side)*.07,pz,1.5),Vector3(.10,.10,.8),wood)
	if civic:
		for off in [-1.15,1.15]:
			w._cyl(at(x+off,front+.2,1.28),.15,.20,2.55,stone,8)
			w._box(at(x+off,front+.2,2.62),Vector3(.48,.22,.42),gold)
		w._box(at(x,front+.16,2.76),Vector3(3.0,.25,.45),stone)
	else:
		w._box(at(x+width*.28,z-.4,h+1.5),Vector3(.65,1.5,.62),w.mats.brick)
		w._box(at(x+width*.28,z-.4,h+2.28),Vector3(.8,.17,.78),stone)
		var awning:MeshInstance3D=w._box(at(x,front+.42,2.65),Vector3(2.7,.14,1.3),roof)
		awning.rotation.x=-.16
static func flower_carpet(w:Node)->void:
	# Two shared meshes, colored per instance, no individual nodes or collision.
	var stem:=CylinderMesh.new()
	stem.top_radius=0.0
	stem.bottom_radius=.055
	stem.height=.18
	stem.radial_segments=4
	var petal:=SphereMesh.new()
	petal.radius=.09
	petal.height=.06
	petal.radial_segments=5
	petal.rings=2
	var rng:=RandomNumberGenerator.new()
	rng.seed=91404
	var centers:Array[Vector2]=[]
	for x in [-1.0,1.0]:
		for z in [-1.0,1.0]:
			centers.append(Vector2(x*13.8,z*13.8))
			centers.append(Vector2(x*5.2,z*11.8))
			centers.append(Vector2(x*11.8,z*5.2))
	for x in [-54.0,54.0,-24.0,24.0]:
		for z in [-44.0,-26.0,-7.0,7.0,26.0,44.0]:
			centers.append(Vector2(x,z))
	var plants:=Lite.particles(16,5)*centers.size()
	var poses:Array[Transform3D]=[]
	var blossoms:Array[Transform3D]=[]
	var shades:Array[Color]=[]
	for c in centers:
		for i in Lite.particles(16,5):
			var dx:=rng.randf_range(-1.45,1.45)
			var dz:=rng.randf_range(-1.0,1.0)
			var y:=.23 if absf(c.x)<15.0 and absf(c.y)<15.0 else .08
			var h:=rng.randf_range(.6,1.1)
			poses.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*h),at(c.x+dx,c.y+dz,y+.08)))
			blossoms.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*h),at(c.x+dx,c.y+dz,y+.19*h)))
			shades.append([Color("f5bfda"),Color("f2d58b"),Color("b6d9ed"),Color("fff4dc")][rng.randi_range(0,3)])
	for kind in 2:
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=stem if kind==0 else petal
		mm.instance_count=plants
		for i in plants:
			mm.set_instance_transform(i,poses[i] if kind==0 else blossoms[i])
			mm.set_instance_color(i,Color("6b9350") if kind==0 else shades[i])
		var mat:=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.roughness=1.0
		var node:=MultiMeshInstance3D.new()
		node.name="LebelliaFlowerStems" if kind==0 else "LebelliaFlowerCarpet"
		node.multimesh=mm
		node.material_override=mat
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(node)
static func streets(w:Node,stone:Material)->void:
	# Dense, deliberate clusters at walking scale, rather than filling every tile.
	flower_carpet(w)
	var i:=0
	for x in [-13.5,13.5]:
		for z in [-13.5,13.5,-24.0,24.0]:
			w._prop(TREES[i%3],at(x,z),.82)
			planter(w,x+signf(x)*2,z+1.2,i,stone)
			i+=1
	for x in [-54.0,54.0]:
		for z in [-48.0,-28.0,-9.0,9.0,28.0,48.0]:
			w._prop(TREES[i%3],at(x,z),.9)
			w._prop(FERN,at(x+signf(x)*1.6,z+1.6),.8)
			i+=1
	for x in [-24.0,24.0]:
		for z in [-34.0,-2.0,34.0,55.0]:
			lantern(w,x,z)
			planter(w,x,z+2,i,stone)
			i+=1
	for x in [-43.0,-33.0]:
		for z in [-4.5,4.5]:
			w._prop(STALL,at(x,z),.80,0 if z<0 else PI)
	for x in [32.0,44.0]:
		w._prop(BOARD,at(x,4),.75)
	for z in [-24.0,24.0]:
		for x in [-7.5,7.5]:
			w._prop(ARCH,at(x,z),.8,PI/2)
	for x in [-12.0,12.0]:
		w._prop(LANTERNS,at(x,49,3.4),.9)
		w._prop(BOARD,at(x,42),.75)
		bench(w,at(x,56),PI)
	for x in [-43.0,-33.0]:
		for z in [30.0,40.0]:
			w._prop(FLOWERS[i%3],at(x,z),1.1)
			w._prop(ROCK,at(x+1.2,z+1.1),.65)
			i+=1
	# Low visual-only ground-cover instances: tiny, cheap, coherent clusters.
	var mesh:=CylinderMesh.new()
	mesh.top_radius=0
	mesh.bottom_radius=.08
	mesh.height=.24
	mesh.radial_segments=4
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	var rng:=RandomNumberGenerator.new()
	rng.seed=9303
	var count:=Lite.particles(340,100)
	mm.instance_count=count
	for j in count:
		var side:float=-1.0 if j%2==0 else 1.0
		var x:float=side*rng.randf_range(67.0,70.0)
		var z:float=rng.randf_range(-61.0,61.0)
		mm.set_instance_transform(j,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*rng.randf_range(.7,1.2)),at(x,z,.12)))
	var inst:=MultiMeshInstance3D.new()
	inst.name="LebelliaGroundCover"
	inst.multimesh=mm
	inst.material_override=w.mats.leaf
	inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(inst)
