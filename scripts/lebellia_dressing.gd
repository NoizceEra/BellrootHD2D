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
	preload("res://scripts/lebellia_environment.gd").prop(w,"royal_bench",p,1.0,yaw,"royal_detail")
static func planter(w:Node,x:float,z:float,idx:int,stone:Material)->void:
	preload("res://scripts/lebellia_environment.gd").prop(w,"flower_planter",at(x,z,.02),1.0,float(idx%4)*PI/2)

static func lantern(w:Node,x:float,z:float,light:bool=false)->void:
	preload("res://scripts/lebellia_environment.gd").prop(w,"royal_lamp",at(x,z),1.0,0.0,"royal_detail")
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
	tree.scale=Vector3(.64,1.85,.64)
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
		crown.radius=6.0
		crown.height=7.8
		crown.radial_segments=9
		crown.rings=5
		w._mesh(crown,at(cos(angle)*8.4,sin(angle)*7.4,39.0+sin(angle*3)*2.6),leaf if i%3 else leaf2)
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
	# Street-facing sculpted facade uses the exact original width/height.
	var facade:=preload("res://scripts/lebellia_environment.gd").prop(w,"facade_"+str(b.district),at(x,front+.025),1.0,0.0,"royal_architecture")
	if facade!=null:
		facade.scale=Vector3(width/10.0,h/4.0,1.0)
		facade.set_meta("royal_facade",str(b.district))
	# Keep foundations, side elevations and the original independent door.
	w._box(at(x,z,.22),Vector3(width,.44,depth),stone)
	if not Lite.capital_compact():
		# The side elevations are visible along the broad streets as well.
		for side in [-1.0,1.0]:
			var sx:float=x+float(side)*(width/2+.04)
			w._box(at(sx,z,h*.46),Vector3(.12,.18,depth),wood)
			for off in [-.27,.27]:
				var pz:float=z+float(off)*depth
				w._box(at(sx,pz,1.5),Vector3(.10,.92,.74),w.mats.window)
				w._box(at(sx+float(side)*.07,pz,1.5),Vector3(.10,.96,.09),wood)
				w._box(at(sx+float(side)*.07,pz,1.5),Vector3(.10,.10,.8),wood)
	# Entry trim stays independent of facade scaling.
	for off in [-.84,.84]:
		w._cyl(at(x+off,front+.16,1.15),.10,.16,2.30,stone,8)
	w._box(at(x,front+.15,2.32),Vector3(2.12,.20,.32),gold)
	if not civic and not Lite.capital_compact():
		w._box(at(x+width*.28,z-.4,h+1.5),Vector3(.65,1.5,.62),w.mats.brick)
		w._box(at(x+width*.28,z-.4,h+2.28),Vector3(.8,.17,.78),stone)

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
	# Patch streaming (opt 2026-12-18 22:45): one batch per kind spanned
	# the whole capital (+/-54 m), so it drew whenever any flower was in
	# frustum. Split into quadrants recentred on their centroid (instance
	# world positions unchanged), range-culled at 58 m + quadrant spread.
	for kind in 2:
		var mat:=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.roughness=1.0
		for q in 4:
			var idx:Array[int]=[]
			for i in plants:
				var rel:Vector3=(poses[i] as Transform3D).origin-CENTER
				if (1 if rel.x>=0.0 else 0)+(2 if rel.z>=0.0 else 0)==q:
					idx.append(i)
			if idx.is_empty():
				continue
			var centroid:=Vector3.ZERO
			for i in idx:
				centroid+=(poses[i] as Transform3D).origin
			centroid/=idx.size()
			var spread:=0.0
			for i in idx:
				spread=maxf(spread,centroid.distance_to((poses[i] as Transform3D).origin))
			var mm:=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.use_colors=true
			mm.mesh=stem if kind==0 else petal
			mm.instance_count=idx.size()
			for j in idx.size():
				var i:=idx[j]
				var t:Transform3D=poses[i] if kind==0 else blossoms[i]
				mm.set_instance_transform(j,Transform3D(t.basis,t.origin-centroid))
				mm.set_instance_color(j,Color("6b9350") if kind==0 else shades[i])
			var node:=MultiMeshInstance3D.new()
			node.name=("LebelliaFlowerStems_Q%d" if kind==0 else "LebelliaFlowerCarpet_Q%d")%q
			node.position=centroid
			node.multimesh=mm
			node.material_override=mat
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.visibility_range_end=58.0+spread
			node.visibility_range_end_margin=6.0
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
		for z in ([-48.0,-9.0,28.0] if Lite.capital_compact() else [-48.0,-28.0,-9.0,9.0,28.0,48.0]):
			w._prop(TREES[i%3],at(x,z),.9)
			w._prop(FERN,at(x+signf(x)*1.6,z+1.6),.8)
			i+=1
	for x in [-24.0,24.0]:
		for z in ([-34.0,34.0,55.0] if Lite.capital_compact() else [-34.0,-2.0,34.0,55.0]):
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
	ground_cover(w,w.mats.leaf)

static func ground_cover(w:Node,leaf:Material)->void:
	# Low visual-only ground-cover instances: tiny, cheap, coherent clusters.
	# Patch streaming (opt 2026-12-18 22:45): the east/west strips spanned
	# z -61..61 in one batch; split by strip side + z sign into patches
	# recentred on their centroid (world positions unchanged), range-
	# culled at 58 m + patch spread.
	var mesh:=CylinderMesh.new()
	mesh.top_radius=0
	mesh.bottom_radius=.08
	mesh.height=.24
	mesh.radial_segments=4
	var rng:=RandomNumberGenerator.new()
	rng.seed=9303
	var count:=Lite.particles(340,100)
	var patches:Dictionary={}
	for j in count:
		var side:float=-1.0 if j%2==0 else 1.0
		var x:float=side*rng.randf_range(67.0,70.0)
		var z:float=rng.randf_range(-61.0,61.0)
		var key:=(1 if side>0.0 else 0)+(2 if z>=0.0 else 0)
		if not patches.has(key):
			patches[key]=[]
		patches[key].append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*rng.randf_range(.7,1.2)),at(x,z,.12)))
	for key in patches:
		var list:Array=patches[key]
		var centroid:=Vector3.ZERO
		for t:Transform3D in list:
			centroid+=t.origin
		centroid/=list.size()
		var spread:=0.0
		for t:Transform3D in list:
			spread=maxf(spread,centroid.distance_to(t.origin))
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=mesh
		mm.instance_count=list.size()
		for j in list.size():
			var t:Transform3D=list[j]
			mm.set_instance_transform(j,Transform3D(t.basis,t.origin-centroid))
		var inst:=MultiMeshInstance3D.new()
		inst.name="LebelliaGroundCover" if key==0 else "LebelliaGroundCover_P%d"%key
		inst.position=centroid
		inst.multimesh=mm
		inst.material_override=leaf
		inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		inst.visibility_range_end=58.0+spread
		inst.visibility_range_end_margin=6.0
		w.add_child(inst)
