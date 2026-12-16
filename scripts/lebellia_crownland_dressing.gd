extends RefCounted
const P=preload("res://scripts/underroot/props.gd")
static func build(world:Node,lite:bool)->void:
	var root:=Node3D.new();root.name="RoyalCanopyRoutes";world.add_child(root)
	var bark:=P.material(Color("6b503c"));var gold:=P.material(Color("d9b66b"));var green:=P.material(Color("6f9652"))
	var ring=load("res://scripts/lebellia_ring.gd")
	var recipes=load("res://scripts/lebellia_outer_recipes.gd")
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
		# Footings, foliage on the crown of the arch and planting at its feet.
		for side in [-1.0,1.0]:
			# On the east and west gates the southern footing would stand in front of the hero.
			if cross.z*side>.5:continue
			var foot:Array[Vector3]=[c+cross*side*3.5,c+cross*side*3.25+Vector3.UP*1.7,c+cross*side*3.0+Vector3.UP*3.4]
			var thick:Array[float]=[.55,.44,.4]
			load("res://scripts/lebellia_landmarks.gd").tube(root,foot,thick,bark)
		var rng:=RandomNumberGenerator.new();rng.seed=hash(c)
		var leaves:Array[Transform3D]=[];var shrubs:Array[Transform3D]=[];var vines:Array[Transform3D]=[]
		for j in (8 if lite else 22):
			var t:float=rng.randf_range(-3.0,3.0)
			var high:float=5.8-.27*t*t
			leaves.append(recipes.xf(c.x+cross.x*t+rng.randf_range(-.3,.3),high+rng.randf_range(0,.35),c.z+cross.z*t+rng.randf_range(-.3,.3),rng.randf_range(-PI,PI),Vector3.ONE*rng.randf_range(.7,1.2)))
			if j%3==0:vines.append(recipes.xf(c.x+cross.x*t,high-.55,c.z+cross.z*t,0,Vector3(1,rng.randf_range(.6,1.2),1)))
		for side in [-1.0,1.0]:
			for j in (2 if lite else 5):
				var at:Vector3=c+cross*side*rng.randf_range(3.3,4.4)+radial*rng.randf_range(-1.2,1.2)
				shrubs.append(recipes.xf(at.x,0,at.z,rng.randf_range(-PI,PI),Vector3.ONE*rng.randf_range(1.0,1.5)))
		recipes.many(root,recipes.ball(.52,.62),green,leaves)
		recipes.many(root,recipes.block(Vector3(.07,.8,.07)),green,vines)
		recipes.art(root,"frontier_polish","cover_meadow",shrubs)
	preload("res://scripts/static_batch.gd").merge(root)
