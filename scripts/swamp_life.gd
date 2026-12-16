extends Node3D
## Gentle living motion for Willowmere's marsh dressing: sways ring flora, bobs lily
## rafts and drifts glowing wisps over the water. Built as a child of the region group,
## so it is freed with the region and never processes outside it.
var t:=0.0
var items:Array=[]
var wisps:Array=[]
const SWAY:=["cypress","mangrove","reeds","fungus","giant","fern","bush","moss_curtain","vine_curtain"]
func register(n:Node3D,id:String)->void:
	var sway:=id in SWAY
	var bob:=id=="lilies"
	if not sway and not bob:
		return
	var amp:=.012 if id=="giant" else randf_range(.018,.05)
	items.append({"node":n,"y0":n.position.y,"phase":randf()*TAU,"speed":randf_range(.55,1.05),"amp":amp if sway else 0.0,"bob":.022 if bob else 0.0})
func add_wisp(centre:Vector3,radius:float,height:float,speed:float,size:float,tex:Texture2D)->void:
	var q:=QuadMesh.new()
	q.size=Vector2(size,size)
	var m:=StandardMaterial3D.new()
	m.albedo_texture=tex
	m.albedo_color=Color("e6f7a8")
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	m.emission_enabled=true
	m.emission=Color("d6f08a")
	m.emission_energy_multiplier=2.0
	q.material=m
	var mi:=MeshInstance3D.new()
	mi.mesh=q
	mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	wisps.append({"node":mi,"centre":Vector3(centre.x,height,centre.z),"radius":radius,"speed":speed,"phase":randf()*TAU})
func _process(delta:float)->void:
	t+=delta
	for it in items:
		var n=it.node
		if not is_instance_valid(n):
			continue
		n.rotation.z=sin(t*float(it.speed)+float(it.phase))*float(it.amp)
		if float(it.bob)>0.0:
			n.position.y=float(it.y0)+sin(t*1.3+float(it.phase))*float(it.bob)
	for w in wisps:
		var node=w.node
		if not is_instance_valid(node):
			continue
		var a:=t*float(w.speed)+float(w.phase)
		var c:Vector3=w.centre
		node.position=Vector3(c.x+cos(a)*float(w.radius),c.y+sin(t*.8+float(w.phase))*.22,c.z+sin(a)*float(w.radius))
