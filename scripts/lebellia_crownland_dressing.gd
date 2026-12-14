extends RefCounted
const P=preload("res://scripts/underroot/props.gd")
static func build(world:Node,lite:bool)->void:
	var root:=Node3D.new();root.name="RoyalCanopyRoutes";world.add_child(root)
	var bark:=P.material(Color("6b503c"));var gold:=P.material(Color("d9b66b"));var green:=P.material(Color("6f9652"))
	var ring=load("res://scripts/lebellia_ring.gd")
	var gates:Array=ring.CITY_GATES.values();gates.append(Vector3(489,0,0))
	for c:Vector3 in gates:
		var radial:Vector3=(c-Vector3(420,0,0)).normalized()
		var cross:=Vector3(-radial.z,0,radial.x)
		var pts:Array[Vector3]=[c+cross*3+Vector3.UP*3.4,c+cross*2+Vector3.UP*4.8,c+Vector3.UP*5.7,c-cross*2+Vector3.UP*4.8,c-cross*3+Vector3.UP*3.4]
		var rr:Array[float]=[.4,.35,.27,.35,.4]
		load("res://scripts/lebellia_landmarks.gd").tube(root,pts,rr,bark)
		for j in (3 if lite else 5):
			var t:float=-1.2+j*(1.2 if lite else .6)
			var p:Vector3=c+cross*t+Vector3.UP*(4.6-absf(t)*.15)
			P.cylinder(root,p,.09,.12,.36,gold,8)
			P.box(root,p+Vector3.UP*.28,Vector3(.35,.16,.25),green)
