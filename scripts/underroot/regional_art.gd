extends RefCounted
## Deterministic, decorative-only regional dressing. Existing collision and ports are unchanged.
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/underroot/hushbell.gd")
const PALETTES={
 "underroot_landing":["#547d72","#9b8666","#88dccc"],"underroot_refuge":["#4e674b","#ad885e","#f4cc8a"],
 "underroot_hushbell":["#3e3e54","#8f7b9a","#a6d7cf"],"underroot_accord":["#796252","#ba9465","#f3d49b"],
 "underroot_lumenwater":["#375c62","#729c92","#8ce7d8"],"underroot_archive":["#495166","#a28762","#8fd5c8"],
 "underroot_annex":["#53506a","#a6a0be","#a1e3d9"],"underroot_vault":["#4a435b","#a78d6e","#e4c88c"]}
static func dress(parent:Node3D,id:String,lite:bool)->void:
	var n:=Node3D.new()
	n.name="RegionalArt"
	parent.add_child(n)
	var c:Array=PALETTES[id]
	var rock:=H.tex("stone",Color(c[0]),Vector3(2,2,1))
	var trim:=H.tex("wood",Color(c[1]),Vector3(2,2,1))
	var shine:=P.material(Color(c[2]),.45)
	var rng:=RandomNumberGenerator.new()
	rng.seed=abs(id.hash())
	# Backdrop outside collision; avoids paths, sites, and camera foreground.
	for i in (4 if lite else 7):
		var x:float=-18+36.0*float(i)/float(3 if lite else 6)
		var z:float=-11.4 if id=="underroot_landing" else -13.5
		var b:=SphereMesh.new()
		b.radial_segments=7
		b.rings=3
		b.radius=1.0
		b.height=2.0
		var m:=P.mesh(n,b,Vector3(x,1.7,z),rock)
		m.scale=Vector3(rng.randf_range(2.0,3.2),rng.randf_range(2.5,4.2),1.2)
		m.rotation.z=rng.randf_range(-.24,.24)
		if i%2==0:
			var root:=P.cylinder(n,Vector3(x,2.5,z+.35),.20,.55,4.7,trim,7)
			root.rotation.z=rng.randf_range(-.3,.3)
	# Small inset survey paving, all visual, laid below existing marker surfaces.
	for i in (8 if lite else 14):
		var x:float=-14+28.0*float(i)/float(7 if lite else 13)
		var tile:=P.box(n,Vector3(x,.081,1.5*sin(x*.26)),Vector3(.9,.035,.65),trim)
		tile.rotation.y=.15*sin(x)
	# Replace identical survey studs with locally authored Blender instruments.
	for i in (3 if lite else 5):
		var x:float=-14+28.0*float(i)/float(2 if lite else 4)
		if absf(x)<2.0:continue
		var prop:=preload("res://scripts/lebellia_environment.gd").prop(n,"machine_"+id.trim_prefix("underroot_"),Vector3(x,0,-10.3),.85,0.0,"outer_environment")
		if prop!=null:
			prop.remove_meta("capital_environment_id")
			prop.set_meta("outer_heritage_id",id)
