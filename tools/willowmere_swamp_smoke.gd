extends SceneTree
## Swamp ambience: zone fog palette, mote colour, water shader, ring flora placement,
## mist cards, fireflies and lantern glows for both Willowmere regions.
const Swamp=preload("res://scripts/willowmere_swamp.gd")
const Weather=preload("res://scripts/weather.gd")
const Willow=preload("res://scripts/willowmere.gd")
const Fen=preload("res://scripts/willowmere_fen.gd")
const Grade=preload("res://scripts/visual_grade.gd")
const MainScript=preload("res://scripts/main.gd")
class W extends Node3D:
	var lamps:Array=[]
	var colliders:=0
	func _collider(_a:Vector3,_b:Vector3)->void:colliders+=1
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
	check(wm is ShaderMaterial and wm.shader!=null and wm.shader.resource_path=="res://shaders/water.gdshader","swamp water shader")
	check(wm.get_shader_parameter("wave_speed")==0.32 and wm.get_shader_parameter("deep_tone")==Color("0c2a22"),"swamp water parameters")
	var tex:=Swamp.soft_texture()
	check(tex!=null and tex.get_width()==48 and tex.get_height()==48,"soft sprite texture")
	# 3. Reedgate region: ring flora, mist, fireflies, lantern glow.
	for lite in [false,true]:
		var host:=W.new()
		root.add_child(host)
		Swamp.decorate(host as Node3D,"reedgate",lite)
		var flora:=0
		var mist:=0
		var flies:=0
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
			elif node is MultiMeshInstance3D:
				mist+=1
				check((node as MultiMeshInstance3D).multimesh.instance_count>0,"mist cards")
			elif node is GPUParticles3D:
				flies+=1
				check((node as GPUParticles3D).amount>0 and (node as GPUParticles3D).draw_pass_1 is QuadMesh,"firefly dots")
		check(flora>=8 if lite else flora>=24,"ring flora count %d"%flora)
		check(mist==3 and flies==3,"mist and firefly emitters")
		check(host.lamps.size()==4,"lantern glows")
		for lamp in host.lamps:
			check(lamp is OmniLight3D and lamp.light_energy>1.0 and lamp.omni_range>=6.0 and lamp.light_color==Color("ffc27a"),"warm lantern light")
		check(host.colliders==0,"ring decor adds no colliders")
		if not lite:
			set_meta("std_reed",flora)
		host.free()
	check(get_meta("std_reed",0)>=24,"standard ring placed")
	# 4. Fen region: ring around fen main, Sedgewater, annex and Quay.
	var fh:=W.new()
	root.add_child(fh)
	Swamp.decorate(fh as Node3D,"fen",false)
	var fflora:=0
	for node in fh.get_children():
		if node.has_meta("swamp_asset"):
			fflora+=1
			var p:Vector3=node.position
			check(not Swamp._blocked(Vector3(p.x,p.y,p.z)),"fen flora clear of districts: "+str(p))
			check(not Fen.holds(Vector3(p.x,p.y,p.z)),"fen flora outside fen holds")
			check(Swamp._in_water(Vector3(p.x,p.y,p.z),"fen"),"fen flora in fen water")
	check(fflora>=40,"fen ring flora count %d"%fflora)
	check(fh.lamps.size()==5,"fen lantern glows")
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
	print("SWAMP_AMBIENCE_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
