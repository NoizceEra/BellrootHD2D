extends SceneTree
const D=preload("res://scripts/hinterland_data.gd")
const A=preload("res://scripts/realm_atlas.gd")
const S=preload("res://scripts/hinterland_scenery.gd")
const C=preload("res://scripts/cloudgrove.gd")
const F=preload("res://scripts/willowmere_fen.gd")
const M=preload("res://scripts/region_module.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:
	check(not M.read("res://content/regions/willowmere_lilyglass.json").is_empty(),"Fen canonical layout valid")
	for id in ["chimecross","cloudgrove","willowmere"]:
		var rows:Array=D.HOME if id=="chimecross" else D.SKY if id=="cloudgrove" else D.FEN
		var off:=Vector3.ZERO if id=="chimecross" else C.CENTRE if id=="cloudgrove" else F.CENTRE
		for i in rows.size():
			var r:Rect2=rows[i][1]
			for j in range(i+1,rows.size()):check(not r.intersects(rows[j][1]),"no overlap")
			# Dense interior sample covers the full breadth, not a path.
			for x in range(2,int(r.size.x)-1,3):
				for z in range(2,int(r.size.y)-1,3):
					var p:=off+Vector3(r.position.x+x,0,r.position.y+z)
					check(D.home_holds(p) if id=="chimecross" else C.walkable(p.x,p.z) if id=="cloudgrove" else F.holds(p),"interior land")
					check(A.realm(p)==id,"map classification")
					check(D.local_only(p),"server guard")
			for viewport in [Vector2(900,287),Vector2(400,300),Vector2(287,400)]:
				var c:=r.get_center()
				check(A.fit(id,viewport).has_point(A.project(id,off+Vector3(c.x,0,c.y),viewport)),"chart contains district")
		for lite in [false,true]:
			var host:=Node3D.new()
			var group:=S.districts(host,id,off,lite)
			check(group.get_child_count()==3,"three decorated districts")
			# District join ratchet (placement 2026-12-22): cluster
			# primitives join per material/cell at exact range;
			# desktop direct meshes fen 72->15, cloudgrove
			# 36->20, chimecross 54->24 (heritage nested, kept
			# unjoined below), prims identical.
			var mesh_cap:={"chimecross":24,"cloudgrove":20,"willowmere":15}
			if lite:mesh_cap={"chimecross":18,"cloudgrove":10,"willowmere":10}
			var total_meshes:=0
			for patch in group.get_children():
				check(patch.get_child_count()<=14,"prop budget")
				check(patch.find_children("*","CollisionObject3D",true,false).is_empty(),"scenery no collision")
				check(patch.find_children("*","Label3D",true,false).size()==1,"district label kept")
				for m in patch.get_children():
					if m is MeshInstance3D:
						total_meshes+=1
						check(m.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"district shadow off")
						check(is_equal_approx(m.visibility_range_end,40.0 if lite else 62.0),"district range exact")
						check(is_equal_approx(m.visibility_range_end_margin,0.0),"district margin exact")
				if id!="willowmere":
					var heritage:=0
					for n in patch.get_children():
						if n.has_meta("hinterland_environment_id"):heritage+=1
					check(heritage==1,"heritage centrepiece kept unjoined")
			check(total_meshes<=mesh_cap[id],"district meshes joined")
			host.free()
	# Two alternative connections in each realm, sampled across their width.
	for z in [-17,-10,8,17]:
		for x in range(-82,-24,2):check(D.home_holds(Vector3(x,0,z)),"home broad route")
	for x in range(125,131):
		for z in range(-24,-10):check(C.walkable(C.CENTRE.x+x,C.CENTRE.z+z),"north island approach")
	for z in range(-10,6):
		for x in range(134,170):check(C.walkable(C.CENTRE.x+x,C.CENTRE.z+z),"east island approach")
	for z in range(-12,-7):
		for x in range(22,73):check(F.holds(F.CENTRE+Vector3(x,0,z)),"north fen path")
	for z in range(10,13):
		for x in range(22,73):check(F.holds(F.CENTRE+Vector3(x,0,z)),"south fen path")
	check(not F.holds(F.CENTRE+Vector3(27,0,0)),"water between boardwalks")
	check(not C.walkable(C.CENTRE.x+120,C.CENTRE.z-16),"sky void retained")
	# Seam lock (QA 2026-12-22): touching Cloudgrove rects are
	# connections; shape carving must never punch a hole in a
	# seam cell (Larkglass east edge lost 5 cells to bays).
	var areas:Array=C.ISLES+C.WILDS
	for i in C.ISLES.size():
		var r:Rect2=C.ISLES[i]
		for x in range(int(r.position.x),int(r.end.x)):
			for z in range(int(r.position.y),int(r.end.y)):
				for st in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					var n:=Vector2(x+st.x+0.5,z+st.y+0.5)
					for j in areas.size():
						if j!=i and (areas[j] as Rect2).has_point(n):
							check(C.walkable(C.CENTRE.x+x,C.CENTRE.z+z),"seam cell walkable")
	for row in D.HOME_FOES:check((D.HOME[row[3]][1] as Rect2).grow(-1).has_point(Vector2(row[1].x,row[1].z)),"home spawn bounded")
	for row in D.SKY_FOES:check((D.SKY[row[4]][1] as Rect2).grow(-1).has_point(Vector2(row[1],row[2])),"sky spawn bounded")
	for row in D.FEN_FOES:check((D.FEN[row[4]][1] as Rect2).grow(-1).has_point(Vector2(row[1],row[2])),"fen spawn bounded")
	print("HINTERLANDS ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
