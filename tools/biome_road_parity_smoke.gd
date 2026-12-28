extends SceneTree
## Independent linear knot/road reference retained for numerical regression.
const B=preload("res://scripts/biome.gd")
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(a:float,b:float,label:String)->void:
	checks+=1
	if not (is_nan(a) and is_nan(b)) and PackedFloat64Array([a]).to_byte_array()!=PackedFloat64Array([b]).to_byte_array():
		failures+=1
		if failures<8:print("MISMATCH ",label," ",a," vs ",b)
func old__bump(v: float, knots: Array) -> float:
	for i in knots.size() - 1:
		if v >= knots[i] and v <= knots[i + 1]:
			var s := sin(PI * (v - knots[i]) / (knots[i + 1] - knots[i]))
			return s * s
	return 0.0

## The two long roads; side is -1 (north) or 1 (south). They bend south only, away from the waystones.
func old_road_z(x: float, side: float) -> float:
	return side * 36.0 + 2.8 * old__bump(x, B.LONG_KNOTS)

## The village road to the tower gate.
func old_middle_z(x: float) -> float:
	return 1.2 - 1.8 * old__bump(x, [7.5, 22.0, 42.0])

## A road running north to south.
func old_cross_x(base: float, z: float) -> float:
	if base == 22.0:
		return base + 2.0 * old__bump(z, [-36.0, -22.0, 1.2, 24.5, 36.0])
	if base == 80.0:
		return base + 2.5 * old__bump(z, [-36.0, 1.2, 36.0])
	return base + 6.0 * sin(PI * clampf(z, -36.0, 36.0) / 36.0)

func old_road_distance(p: Vector2) -> float:
	var d := minf(absf(p.y - old_road_z(p.x, -1.0)), absf(p.y - old_road_z(p.x, 1.0)))
	if p.x < -9.0 or p.x > 289.0:
		d = 99.0
	if p.x >= 8.0 and p.x <= 43.0:
		d = minf(d, absf(p.y - old_middle_z(p.x)))
	if p.y > -37.0 and p.y < 38.0:
		for base in B.CROSS:
			if absf(p.x - base) < 12.0:
				d = minf(d, absf(p.x - old_cross_x(base, p.y)))
	for door in B.DOORS:
		if absf(p.x - door.x) < 8.0:
			var from := Vector2(door.x, old_road_z(door.x, signf(door.y)))
			d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, from, door)))
	return d


func road(p:Vector2)->void:check(old_road_distance(p),B.road_distance(p),str(p))
func _run()->void:
	var all_knots:Array=[B.LONG_KNOTS,[7.5,22.0,42.0],[-36.0,-22.0,1.2,24.5,36.0],[-36.0,1.2,36.0],[],[1.0]]
	for knots in all_knots:
		for v in [INF,-INF,NAN,-10000.0,10000.0,0.0]:
			check(old__bump(v,knots),B._bump(v,knots),"special knot")
		for v in knots:
			for eps in [0.0,-0.00000001,0.00000001,-0.0001,0.0001]:
				check(old__bump(v+eps,knots),B._bump(v+eps,knots),"knot endpoint")
		for i in range(maxi(0,knots.size()-1)):
			for j in range(1,31):
				var v:float=lerpf(knots[i],knots[i+1],j/31.0)
				check(old__bump(v,knots),B._bump(v,knots),"knot interior")
	for x in [-INF,INF,NAN,-9.0,8.0,43.0,289.0]:
		for z in [-INF,INF,NAN,-37.0,38.0,0.0]:
			road(Vector2(x,z))
	var edges:Array=[-9.0,8.0,43.0,289.0]
	edges.append_array(B.LONG_KNOTS)
	for x in edges:
		for dx in [-0.0001,0.0,0.0001]:
			for z in [-37.0001,-37.0,-36.9999,-36.0,1.2,36.0,37.9999,38.0,38.0001]:
				road(Vector2(x+dx,z))
	for door in B.DOORS:
		for dx in [-8.0001,-8.0,-7.9999,0.0,7.9999,8.0,8.0001]:
			for dz in [-8.0,-0.0001,0.0,0.0001,8.0]:
				road(Vector2(door.x+dx,door.y+dz))
	for base in B.CROSS:
		for dx in [-12.0001,-12.0,-11.9999,0.0,11.9999,12.0,12.0001]:
			for z in [-37.0,-36.0,1.2,36.0,38.0]:
				road(Vector2(base+dx,z))
	var random:=RandomNumberGenerator.new();random.seed=901
	var points:Array[Vector2]=[]
	for i in 50000:
		var p:=Vector2(random.randf_range(-35.0,305.0),random.randf_range(-65.0,65.0))
		points.append(p);road(p)
		check(old_road_z(p.x,-1.0),B.road_z(p.x,-1.0),"north road")
		check(old_road_z(p.x,1.0),B.road_z(p.x,1.0),"south road")
		check(old_middle_z(p.x),B.middle_z(p.x),"middle road")
		var base:float=B.CROSS[i%B.CROSS.size()]
		check(old_cross_x(base,p.y),B.cross_x(base,p.y),"cross road")
	var timings:Array=[]
	for trial in 5:
		var t:=Time.get_ticks_usec(); var checksum_a:=0.0;var checksum_b:=0.0
		for p in points:checksum_a+=old_road_distance(p)
		var old_us:=Time.get_ticks_usec()-t;t=Time.get_ticks_usec()
		for p in points:checksum_b+=B.road_distance(p)
		timings.append([old_us,Time.get_ticks_usec()-t])
		check(checksum_a,checksum_b,"performance checksum")
	print("BIOME_ROAD_PARITY ",checks-failures,"/",checks," failures=",failures," time_pairs_us=",timings)
	quit(0 if failures==0 else 1)
