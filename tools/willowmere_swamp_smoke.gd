extends SceneTree
## Swamp ambience: zone fog palette, mote colour, water shader, ring flora placement,
## mist cards, fireflies, lantern glows and the deep-marsh pass (background forest wall,
## mud islets, lily rafts, dragonflies) for both Willowmere regions, plus ceiling vines.
const Swamp=preload("res://scripts/willowmere_swamp.gd")
const Deep=preload("res://scripts/swamp_deep.gd")
const Weather=preload("res://scripts/weather.gd")
const Willow=preload("res://scripts/willowmere.gd")
const Fen=preload("res://scripts/willowmere_fen.gd")
const Grade=preload("res://scripts/visual_grade.gd")
const MainScript=preload("res://scripts/main.gd")
class W extends Node3D:
	var lamps:Array=[]
	var colliders:=0
	var cyls:=0
	func _collider(_a:Vector3,_b:Vector3)->void:colliders+=1
	func _mat(_tex:Texture2D)->Material:return StandardMaterial3D.new()
	func _cyl(_pos:Vector3,_top:float,_bottom:float,_h:float,_mat:Material,_sides:int=10)->void:cyls+=1
	func _light(pos:Vector3,color:Color,energy:float,reach:float,shadows:bool)->OmniLight3D:
		var l:=OmniLight3D.new()
		l.position=pos
		l.light_color=color
		l.light_energy=energy
		l.omni_range=reach
		l.shadow_enabled=shadows
		add_child(l)
		return l
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("run")
func run()->void:
	# 1. Weather palette: Willowmere's fog is graded greener and murkier; other zones unchanged.
	check(Weather.look("fog","Willowmere")==Weather.ZONE_LOOKS["Willowmere|fog"],"willowmere fog palette")
	check(Weather.look("fog","Fogwood")==Weather.LOOKS["fog"],"upland fog untouched")
	check(Weather.look("clear","Willowmere")==Weather.LOOKS["clear"],"only fog graded")
	var swell:Array=Weather.look("fog","Willowmere")
	var base:Array=Weather.look("fog","Fogwood")
	check(swell[4]>base[4],"fog thicker")
	check(swell[0].g>swell[0].b and base[0].b>base[0].g,"ambient shifted toward green")
	check(MainScript.MOTES.get("Willowmere",Color.BLACK)==Color("d6ef8a"),"willowmere firefly motes")
	check(Grade.target("Willowmere",false)==Vector2(1.06,1.09) and Grade.target("Willowmere",true)==Vector2.ONE,"zone grade")
	# 2. Murky animated water material replaces the flat teal fill in both regions.
	var wm:=Swamp.water_mat()
	check(wm is ShaderMaterial and wm.shader!=null and str(wm.shader.get_meta("source_path",wm.shader.resource_path))=="res://shaders/water.gdshader","swamp water shader")
	check(wm.get_shader_parameter("wave_speed")==0.32 and wm.get_shader_parameter("deep_tone")==Color("0c2a22"),"swamp water parameters")
	var tex:=Swamp.soft_texture()
	check(tex!=null and tex.get_width()==48 and tex.get_height()==48,"soft sprite texture")
	# 3. Reedgate region: ring flora, mist, fireflies, dragonflies, backdrop forest, glow.
	for lite in [false,true]:
		var host:=W.new()
		root.add_child(host)
		Swamp.decorate(host as Node3D,"reedgate",lite)
		var flora:=0
		var mist:=0
		var flies:=0
		var dragons:=0
		var deep:=0
		var land:=0
		var giants:=0
		for node in host.get_children():
			if node.has_meta("swamp_asset"):
				flora+=1
				var id:String=node.get_meta("swamp_asset")
				check(id in ["cypress","mangrove","knees","reeds","lilies","log","heron","fungus"],"known swamp prop")
				var p:Vector3=node.position
				check(p.y>-1.75 and p.y<-0.3,"flora at water level: "+id+" "+str(p.y))
				var surface:=Vector3(p.x,p.y,p.z)
				check(not Swamp._blocked(surface),"flora clear of ground and rails: "+id+" "+str(p))
				check(Swamp._in_water(surface,"reedgate"),"flora inside Reedgate water: "+str(p))
				var meshes:=node.find_children("*","MeshInstance3D",true,false)
				check(meshes.size()==1 and meshes[0].mesh.get_surface_count()==1,"imported GLB "+id)
			elif node.has_meta("deep_asset"):
				deep+=1
				var did:String=node.get_meta("deep_asset")
				if did=="giant":
					giants+=1
				check(did in ["giant","snag","fern","bush","vine_curtain","moss_curtain","lilybed","stump","frog","tortoise"],"known deep prop")
				var dp:Vector3=node.position
				check(not Swamp._blocked(Vector3(dp.x,0,dp.z)),"deep prop clear of ground: "+did+" "+str(dp))
				check(Swamp._in_water(Vector3(dp.x,0,dp.z),"reedgate"),"deep prop in Reedgate water: "+did+" "+str(dp))
				check(dp.y>-1.3 and dp.y<-0.3,"deep prop at water level: "+did+" "+str(dp.y))
				var dm:=node.find_children("*","MeshInstance3D",true,false)
				check(dm.size()==1 and dm[0].mesh.get_surface_count()==1,"imported deep GLB "+did)
			elif node.has_meta("land_asset"):
				land+=1
				var lid:String=node.get_meta("land_asset")
				check(lid in ["garland","stone_lantern","flower","boulder","bench","rug","crate","barrel","jars","herb_bundle"],"known land prop "+lid)
				var lp:Vector3=node.position
				check(Swamp._blocked(Vector3(lp.x,0,lp.z)),"land prop on island ground: "+lid+" "+str(lp))
				var lm:=node.find_children("*","MeshInstance3D",true,false)
				check(lm.size()==1 and lm[0].mesh.get_surface_count()==1,"imported land GLB "+lid)
			elif node is MultiMeshInstance3D:
				mist+=1
				check((node as MultiMeshInstance3D).multimesh.instance_count>0,"mist cards")
			elif node is GPUParticles3D:
				if String(node.get_meta("swamp_fx",""))=="dragonflies":
					dragons+=1
				else:
					flies+=1
				check((node as GPUParticles3D).amount>0 and (node as GPUParticles3D).draw_pass_1 is QuadMesh,"particle dots")
		check(flora>=8 if lite else flora>=24,"ring flora count %d"%flora)
		check(deep>=25 if lite else deep>=60,"deep props count %d"%deep)
		check(giants>=2 if lite else giants>=6,"backdrop giants %d"%giants)
		check(host.cyls>=3 if lite else host.cyls==6,"mud islets %d"%host.cyls)
		check(mist==3 and flies==3 and dragons==3,"ambience emitters")
		check(land>=10 if lite else land>=25,"land props count %d"%land)
		check(host.lamps.size()==8,"lantern glows")
		for lamp in host.lamps:
			check(lamp is OmniLight3D and lamp.light_energy>=1.2 and lamp.omni_range>=6.0 and lamp.light_color in [Color("ffc27a"),Color("ffe0a0")],"warm lantern light")
		check(host.colliders==0,"ring decor adds no colliders")
		if not lite:
			set_meta("std_reed",flora)
		host.free()
	check(get_meta("std_reed",0)>=24,"standard ring placed")
	# 4. Fen region: ring around fen main, Sedgewater, annex and Quay plus deep pass.
	var fh:=W.new()
	root.add_child(fh)
	Swamp.decorate(fh as Node3D,"fen",false)
	var fflora:=0
	var fdeep:=0
	var fflies:=0
	var fdragons:=0
	var fmist:=0
	var fland:=0
	for node in fh.get_children():
		if node.has_meta("swamp_asset"):
			fflora+=1
			var p:Vector3=node.position
			check(not Swamp._blocked(Vector3(p.x,p.y,p.z)),"fen flora clear of districts: "+str(p))
			check(not Fen.holds(Vector3(p.x,p.y,p.z)),"fen flora outside fen holds")
			check(Swamp._in_water(Vector3(p.x,p.y,p.z),"fen"),"fen flora in fen water")
		elif node.has_meta("deep_asset"):
			fdeep+=1
			var dp:Vector3=node.position
			check(not Swamp._blocked(Vector3(dp.x,0,dp.z)),"fen deep prop clear of districts: "+str(dp))
			check(Swamp._in_water(Vector3(dp.x,0,dp.z),"fen"),"fen deep prop in fen water: "+str(dp))
		elif node.has_meta("land_asset"):
			fland+=1
			var lp2:Vector3=node.position
			check(Swamp._blocked(Vector3(lp2.x,0,lp2.z)),"fen land prop on district ground: "+str(lp2))
		elif node is GPUParticles3D:
			if String(node.get_meta("swamp_fx",""))=="dragonflies":
				fdragons+=1
			else:
				fflies+=1
		elif node is MultiMeshInstance3D:
			fmist+=1
	check(fflora>=40,"fen ring flora count %d"%fflora)
	check(fdeep>=110,"fen deep props count %d"%fdeep)
	check(fh.cyls==7,"fen mud islets %d"%fh.cyls)
	check(fmist==3 and fflies==4 and fdragons==4,"fen ambience emitters")
	check(fland>=20,"fen land props count %d"%fland)
	check(fh.lamps.size()==7,"fen lantern glows")
	check(fh.colliders==0,"fen decor adds no colliders")
	fh.free()
	# 5. Guards used by the scatter really reject walkable/blocked spots.
	check(Swamp._blocked(Vector3(-100,0,-75)),"reedgate centre blocked")
	check(Swamp._blocked(Vector3(-140,0,-75)),"row blocked")
	check(Swamp._blocked(Vector3(-124,0,-75)),"row bridge blocked")
	check(Swamp._blocked(Vector3(-65,0,-76)),"garden blocked")
	check(Swamp._blocked(Vector3(-78,0,-76)),"garden bridge blocked")
	check(Swamp._blocked(Vector3(-100,0,-140)),"fen main blocked")
	check(Swamp._blocked(Vector3(-100,0,-110)),"quay blocked")
	check(Swamp._blocked(Vector3(-61,0,-129)),"sedgewater blocked")
	check(not Swamp._blocked(Vector3(-129,0,-150)),"outer water free")
	# 6. Hanging vine/moss curtains for streamed interiors: four, above head height, no colliders.
	var ih:=W.new()
	root.add_child(ih)
	Deep.ceiling_vines(ih as Node3D,Vector3.ZERO)
	check(ih.get_child_count()==4,"ceiling vine curtains")
	var curtains:=0
	for node in ih.get_children():
		if node.has_meta("deep_asset") and String(node.get_meta("deep_asset")) in ["vine_curtain","moss_curtain"]:
			curtains+=1
			check(node.position.y>2.4,"vine hangs from ceiling height")
	check(curtains==4 and ih.colliders==0,"vine curtains decorative")
	ih.free()
	print("SWAMP_AMBIENCE_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
