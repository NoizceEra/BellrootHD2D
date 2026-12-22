extends RefCounted
## Bespoke capital silhouettes. Existing building bases and collision are retained.
const Model=preload("res://scripts/lebellia_environment.gd")
const P=preload("res://scripts/underroot/props.gd")
const C:=Vector3(420,0,0)
# one named architectural landmark per ward, placed on an existing building
const LANDMARKS={
 "crown":[0,-44,"Hall of the Crown","crown"],
 "archive":[-48,-45,"Rootsong Library","archive"],
 "guild":[28,-45,"Charter Academy","guild"],
 "market":[-48,-9,"Saffron Exchange","market"],
 "artisan":[48,-9,"Glassbell Foundry","artisan"],
 "garden":[-49,44,"Petalglass Conservatory","garden"],
 "transit":[-13,44,"Wayfarer Posthouse","transit"],
 "lodge":[28,27,"Hearthroot Inn","lodge"],
 "embassy":[-66,-18,"House of Many Banners","embassy"],
 "exchange":[66,-18,"Golden Freight Hall","exchange"],
 "watch":[-27,-60,"Northwatch Observatory","watch"],
 "commons":[27,60,"Storytellers' Hall","commons"]
}
static func landmark(b:Dictionary)->bool:
	var r:Array=LANDMARKS.get(str(b.district),[])
	return not r.is_empty() and float(b.x)==float(r[0]) and float(b.z)==float(r[1])
static func box(p:Node3D,at:Vector3,size:Vector3,m:Material)->MeshInstance3D:
	var n:=P.box(p,at,size,m);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
static func cyl(p:Node3D,at:Vector3,a:float,b:float,h:float,m:Material,sides:int=10)->MeshInstance3D:
	var n:=P.cylinder(p,at,a,b,h,m,sides);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
static func gable(p:Node3D,at:Vector3,w:float,d:float,h:float,m:Material)->void:
	var r:=PrismMesh.new();r.size=Vector3(d,h,w)
	var n:=P.mesh(p,r,at,m);n.rotation.y=PI/2
## Four thin strips round a deck edge; a full gold slab reads as bare tan from the game camera.
static func rim(p:Node3D,y:float,w:float,d:float,h:float,m:Material)->void:
	var parts:Array=[]
	for i in [-1,1]:
		parts.append([Vector3(0,y,i*(d*.5-.09)),Vector3(w,h,.18)])
		parts.append([Vector3(i*(w*.5-.09),y,0),Vector3(.18,h,d-.36)])
	joined(p,parts,m)
## One mesh for a set of same-material trim boxes [centre, size, optional z tilt]: one node, one draw.
static func joined(p:Node3D,parts:Array,m:Material)->void:
	var st:=SurfaceTool.new()
	for part in parts:
		var shape:=BoxMesh.new();shape.size=part[1]
		st.append_from(shape,0,Transform3D(Basis(Vector3.BACK,part[2] if part.size()>2 else 0.0),part[0]))
	var n:=P.mesh(p,st.commit(),Vector3.ZERO,m);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
## Closed half-ellipse end of the conservatory vault, seen from either side.
static func arch_end(p:Node3D,arc:Array[Vector2],z:float,m:Material)->void:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hub:=Vector3(0,.24,z)
	for j in arc.size()-1:
		for v in [hub,Vector3(arc[j].x,arc[j].y,z),Vector3(arc[j+1].x,arc[j+1].y,z)]:st.add_vertex(v)
	st.generate_normals()
	var n:=P.mesh(p,st.commit(),Vector3.ZERO,m);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
static func roof(w:Node,b:Dictionary,mat:Material,stone:Material,gold:Material)->void:
	var id:String=b.district
	var x:float=b.x;var z:float=b.z;var width:float=b.w;var depth:float=b.d;var h:float=b.h
	var p:=Node3D.new()
	p.name="Landmark_"+id;p.position=C+Vector3(x,h,z)
	w.add_child(p)
	var dark:=P.material(Color("59473a"))
	var glass:=P.material(Color("91b9bb"))
	# Tiled deck with a thin gilded eave, so the roof never reads as a bare slab.
	box(p,Vector3(0,.12,0),Vector3(width,.24,depth),mat)
	rim(p,.27,width,depth,.12,gold)
	match id:
		"crown":
			for j in 3:
				var a:float=1.0-float(j)*.23
				box(p,Vector3(0,.55+j*.62,0),Vector3(width*a,.62,depth*a),mat)
				rim(p,.89+j*.62,width*a+.08,depth*a+.08,.09,gold)
			cyl(p,Vector3(0,2.60,0),.14,1.0,1.02,gold,8)
		"archive":
			gable(p,Vector3(0,1.35,0),width,depth,2.7,mat)
			for i in [-1,1]:
				cyl(p,Vector3(i*width*.29,1.9,0),.8,.8,3.8,stone,8)
				cyl(p,Vector3(i*width*.29,4.40,0),.07,1.04,1.4,mat,8)
		"guild":
			for i in [-1,1]:
				gable(p,Vector3(i*width*.25,1.3,0),width*.48,depth,2.6,mat)
				box(p,Vector3(i*width*.25,2.70,0),Vector3(.16,.18,depth),gold)
			box(p,Vector3(0,2.85,0),Vector3(.8,.60,.8),stone)
			cyl(p,Vector3(0,3.57,0),.08,.66,.84,gold,6)
		"market":
			var seams:Array=[]
			for j in 4:
				var slope:float=.14 if j%2==0 else -.14
				var n:=box(p,Vector3(-width*.375+j*width*.25,1.20,0),Vector3(width*.254,.22,depth),mat)
				n.rotation.z=slope
				# Gilded seams give the awning stripes without leaving a flat panel.
				for k in [-1,1]:
					seams.append([n.position+Vector3(k*width*.06,k*width*.06*tan(slope)+.13,0),Vector3(.16,.05,depth+.04),slope])
			joined(p,seams,gold)
			joined(p,[[Vector3(-width*.25,1.20+width*.0177+.13,0),Vector3(.24,.12,depth+.12)],[Vector3(width*.25,1.20+width*.0177+.13,0),Vector3(.24,.12,depth+.12)]],stone)
			for xx in [-width*.47,0.0,width*.47]:
				for zz in [-depth*.44,depth*.44]:cyl(p,Vector3(xx,.62,zz),.075,.11,1.0,stone,6)
		"artisan":
			gable(p,Vector3(0,1.15,0),width,depth,2.3,mat)
			for i in [-1,1]:
				box(p,Vector3(i*width*.32,2.3,-depth*.20),Vector3(.95,2.7,.95),dark)
				box(p,Vector3(i*width*.32,3.72,-depth*.20),Vector3(1.25,.19,1.25),gold)
		"garden":
			# A closed barrel vault: each pane spans its own chord, with gilded seams.
			var arc:Array[Vector2]=[]
			for j in 7:
				var a:float=-PI*.5+j*PI/6
				arc.append(Vector2(sin(a)*width*.45,cos(a)*2.3+.28))
			for j in 6:
				var from:Vector2=arc[j];var to:Vector2=arc[j+1]
				var mid:Vector2=(from+to)*.5
				var pane:=box(p,Vector3(mid.x,mid.y,0),Vector3(from.distance_to(to)+.06,.14,depth*.94),glass)
				pane.rotation.z=(to-from).angle()
			var gilt:Array=[]
			for j in range(1,6):gilt.append([Vector3(arc[j].x,arc[j].y+.07,0),Vector3(.14,.14,depth*.97)])
			var pane_end:=P.material(Color("7fa7ad"))
			pane_end.cull_mode=BaseMaterial3D.CULL_DISABLED
			for i in [-1,1]:
				arch_end(p,arc,i*depth*.45,pane_end)
				for j in range(1,6):gilt.append([Vector3(arc[j].x,(arc[j].y+.24)*.5,i*depth*.46),Vector3(.1,arc[j].y-.24,.08)])
			joined(p,gilt,gold)
		"transit":
			gable(p,Vector3(0,1.5,0),width,depth,3.0,mat)
			box(p,Vector3(0,2.65,0),Vector3(1.4,1.3,1.4),stone)
			cyl(p,Vector3(0,3.65,0),.08,1.12,.8,mat,8)
			box(p,Vector3(0,2.66,.72),Vector3(.92,.92,.10),gold)
		"lodge":
			gable(p,Vector3(0,1.15,0),width,depth,2.3,mat)
			for i in [-1,1]:
				var dormer:=PrismMesh.new();dormer.size=Vector3(1.9,1.4,2.0)
				P.mesh(p,dormer,Vector3(i*width*.25,1.5,depth*.22),mat)
				box(p,Vector3(i*width*.25,1.18,depth*.36),Vector3(1.0,.88,.1),glass)
			box(p,Vector3(width*.35,2.15,-depth*.28),Vector3(.6,2.0,.65),dark)
		"embassy":
			cyl(p,Vector3(0,.9,0),width*.37,width*.46,1.8,mat,8)
			cyl(p,Vector3(0,2.25,0),.10,width*.38,1.3,gold,8)
			for i in [-1,1]:
				cyl(p,Vector3(i*width*.34,1.9,depth*.26),.045,.065,2.5,stone)
				box(p,Vector3(i*width*.34,.0+2.4,depth*.26),Vector3(.8,.85,.07),mat if i<0 else gold)
		"exchange":
			for i in [-1,0,1]:
				gable(p,Vector3(i*width*.31,1.19,0),width*.33,depth,1.9,mat)
			box(p,Vector3(0,2.19,0),Vector3(width*.9,.12,.25),gold)
		"watch":
			cyl(p,Vector3(0,1.2,0),1.65,1.85,2.4,stone,12)
			cyl(p,Vector3(0,2.95,0),.95,1.78,1.1,mat,12)
			var tube:=cyl(p,Vector3(0,3.45,0),.32,.38,2.3,gold,10);tube.rotation.z=-.92
			# Crenellated parapet around the observatory deck.
			var parapet:Array=[]
			for i in [-1,1]:
				parapet.append([Vector3(0,.48,i*(depth*.5-.12)),Vector3(width,.48,.24)])
				parapet.append([Vector3(i*(width*.5-.12),.48,0),Vector3(.24,.48,depth-.48)])
				for k in 5:parapet.append([Vector3((k-2)*(width-.5)*.25,.86,i*(depth*.5-.12)),Vector3(.5,.28,.26)])
			joined(p,parapet,stone)
		"commons":
			gable(p,Vector3(0,1.1,0),width,depth,2.2,mat)
			for i in [-1,1]:
				cyl(p,Vector3(i*width*.32,1.2,depth*.25),.45,.62,2.4,stone)
				cyl(p,Vector3(i*width*.32,2.9,depth*.25),.05,.75,1.1,mat,8)
			box(p,Vector3(0,2.4,depth*.45),Vector3(1.3,.65,.15),gold)

## A tapered curved tube, faceted to match the storybook style. Mesh nodes are batched by path.
static func tube(parent:Node3D,points:Array[Vector3],radii:Array[float],mat:Material,sides:int=7)->MeshInstance3D:
	var n:=P.mesh(parent,tube_mesh(points,radii,sides),Vector3.ZERO,mat);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
static func tube_mesh(points:Array[Vector3],radii:Array[float],sides:int=7)->Mesh:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in points.size()-1:
		var dir:Vector3=(points[i+1]-points[i]).normalized()
		var ref:=Vector3.UP if absf(dir.dot(Vector3.UP))<.95 else Vector3.RIGHT
		var u:=dir.cross(ref).normalized()
		var v:=dir.cross(u).normalized()
		for j in sides:
			var a:float=float(j)*TAU/sides;var b:float=float(j+1)*TAU/sides
			var da:=u*cos(a)+v*sin(a);var db:=u*cos(b)+v*sin(b)
			var p0:=points[i]+da*radii[i];var p1:=points[i]+db*radii[i]
			var p2:=points[i+1]+da*radii[i+1];var p3:=points[i+1]+db*radii[i+1]
			for p in [p0,p2,p1,p1,p2,p3]:st.add_vertex(p)
	st.generate_normals()
	return st.commit()
## Baked single-surface branch mesh; eight radial copies join in greenery().
static func canopy_mesh(lite:bool)->Mesh:
	var path:="res://art/heartroot_canopy/heartroot_branch"+("_lite" if lite else "")+".glb"
	if not ResourceLoader.exists(path,"PackedScene"):return null
	var scene:=load(path) as PackedScene
	if scene==null:return null
	var temp:=scene.instantiate()
	var meshes:=temp.find_children("*","MeshInstance3D",true,false)
	var mesh:Mesh=null
	if meshes.size()==1 and meshes[0].transform==Transform3D.IDENTITY:
		mesh=meshes[0].mesh
	temp.free()
	return mesh

static func greenery(w:Node,layout:Dictionary,lite:bool)->void:
	var root:=Node3D.new();root.name="CapitalLivingRoots";root.position=C;w.add_child(root)
	var bark:=P.material(Color("74563d"))
	var vine:=P.material(Color("517647"))
	var leaf:=P.material(Color("87a65b"))
	var canopy:=canopy_mesh(lite)
	var canopy_material:=ShaderMaterial.new()
	canopy_material.shader=Model.SHADER
	# Eight elevated branch-roots and eight ground-inlaid radial tendrils.
	# Perf (placement 2026-12-21): the 94 living-root meshes (8 high
	# roots + 8 inlays + 78 facade vines) sat range-0/shadow-off with
	# city-wide AABBs, so joining by material into 3 single-surface
	# meshes loses no culling and saves 91 draws whenever Lebellia
	# streams (~52 in Lite). Prims/positions/materials identical;
	# counts ride root meta (high_root_count/inlay_count/vine_count).
	var high_st:=SurfaceTool.new()
	var inlay_st:=SurfaceTool.new()
	var vine_st:=SurfaceTool.new()
	for i in 8:
		var a:float=TAU*float(i)/8+.36
		var d:=Vector3(cos(a),0,sin(a))
		var cross:=Vector3(-d.z,0,d.x)
		var pts:Array[Vector3]=[d*2+Vector3.UP*13.5,d*6+Vector3.UP*13.2,d*13+cross*2+Vector3.UP*12.5,d*22+cross*3+Vector3.UP*12.0,d*31+cross*6+Vector3.UP*12.5]
		var rr:Array[float]=[1.3,1.05,.67,.40,.10]
		if canopy!=null:
			high_st.append_from(canopy,0,Transform3D(Basis(Vector3.UP,-a),Vector3.ZERO))
		else:high_st.append_from(tube_mesh(pts,rr),0,Transform3D.IDENTITY)
		# ground roots outside the central reserved footprint are recessed below walk surface
		var ground:Array[Vector3]=[d*5+Vector3(0,.04,0),d*10+cross*.5+Vector3(0,-.12,0),d*17+cross*1.6+Vector3(0,-.10,0),d*25+cross*3.2+Vector3(0,-.04,0),d*32+cross*3+Vector3(0,.01,0)]
		var gr:Array[float]=[.25,.19,.16,.09,.03]
		inlay_st.append_from(tube_mesh(ground,gr),0,Transform3D.IDENTITY)
	var high:=P.mesh(root,high_st.commit(),Vector3.ZERO,canopy_material if canopy!=null else bark)
	high.name="HighRoots";high.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if canopy!=null:high.set_meta("authored_canopy",true)
	var inlays:=P.mesh(root,inlay_st.commit(),Vector3.ZERO,bark)
	inlays.name="RootInlays";inlays.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.set_meta("high_root_count",8)
	root.set_meta("inlay_count",8)
	var leaf_groups:Dictionary={}
	var vine_count:=0
	var building_index:=0
	for b in layout.buildings:
		building_index+=1
		if preload("res://scripts/lite.gd").capital_compact() and building_index%2==0:continue
		var x:float=b.x;var z:float=b.z;var width:float=b.w;var depth:float=b.d;var h:float=b.h
		var sides:Array=[-1,1] if not lite else [-1]
		for side in sides:
			var sx:float=x+side*(width*.5-.45)
			var pts:Array[Vector3]=[]
			var radii:Array[float]=[]
			for j in 7:
				var f:float=float(j)/6
				pts.append(Vector3(sx+sin(j*1.2)*.19,.3+f*(h-.3),z+depth*.5+.16))
				radii.append(lerpf(.09,.035,f))
			vine_st.append_from(tube_mesh(pts,radii,5),0,Transform3D.IDENTITY)
			vine_count+=1
			for j in range(1,7,2 if lite else 1):
				var at:Vector3=pts[j]+Vector3(.17 if j%2==0 else -.17,0,.06)
				var key:=Vector2i(floori(x/24.0),floori(z/24.0))
				if not leaf_groups.has(key):leaf_groups[key]=[]
				leaf_groups[key].append(Transform3D(Basis(Vector3.BACK,.55 if j%2==0 else -.55),at))
	if vine_count>0:
		var vines:=P.mesh(root,vine_st.commit(),Vector3.ZERO,vine)
		vines.name="FacadeVines";vines.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var leaf_mesh:=BoxMesh.new();leaf_mesh.size=Vector3(.32,.18,.075)
	var count:=0
	for key in leaf_groups:
		# 24 m cells already group the leaves; recentre each batch on its
		# cell so a visibility range can cull far cells (draw-call ratchet).
		# Instance world positions are unchanged (origin offset only).
		var centre:=Vector3(key.x*24.0+12.0,0,key.y*24.0+12.0)
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=leaf_mesh
		mm.instance_count=leaf_groups[key].size()
		for j in mm.instance_count:
			var xf:Transform3D=leaf_groups[key][j]
			xf.origin-=centre
			mm.set_instance_transform(j,xf)
		var batch:=MultiMeshInstance3D.new()
		batch.name="VineLeaves_%s_%s"%[key.x,key.y]
		batch.position=centre
		batch.multimesh=mm;batch.material_override=leaf
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Cell half-diagonal ~17 m: nearest leaf stays visible to ~58 m.
		batch.visibility_range_end=75.0
		batch.visibility_range_end_margin=6.0
		root.add_child(batch);count+=mm.instance_count
	root.set_meta("vine_count",vine_count)
	root.set_meta("leaf_instances",count)
