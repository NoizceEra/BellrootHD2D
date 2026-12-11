extends Sprite3D
## Small authored walking circuits. No per-frame pathfinder or physics bodies.
const Hero:=preload("res://scripts/hero.gd")
var sheet_id:=""
var anchor:=Vector3.ZERO
var route:Array[Vector3]=[]
var elapsed:=0.0
var tick:=0.0
var last_frame:=""
var player:Node3D
var sign:Label3D
var schedule_name:=""
const PERIOD:=24.0
static func position_at(points:Array[Vector3],seconds:float)->Vector3:
	if points.is_empty():
		return Vector3.ZERO
	if points.size()==1:
		return points[0]
	var interval:=PERIOD/float(points.size())
	var t:=fposmod(seconds,PERIOD)/interval
	var i:=int(t)
	# Dwell for 40% of each stop, walk the rest.
	return points[i].lerp(points[(i+1)%points.size()],clampf((fposmod(t,1.0)-.4)/.6,0.0,1.0))
func _process(delta:float)->void:
	if not is_instance_valid(player):
		return
	# Keep vendor stationary while someone is within talking distance.
	if schedule_name!="merchant" or global_position.distance_squared_to(player.global_position)>6.25:
		elapsed+=delta
	tick-=delta
	if tick>0.0:
		return
	tick=.25
	if global_position.distance_squared_to(player.global_position)>625.0:
		return
	var previous:=position
	position=position_at(route,elapsed) if not route.is_empty() else anchor
	var moving:=position-previous
	var dir:=Pixel.dir_from(Vector2(moving.x,moving.z)) if moving.length_squared()>.001 else 0
	var col:=4+int(elapsed*4.0)%6 if moving.length_squared()>.001 else int(elapsed*3.0)%4
	var key:="%d/%d"%[dir,col]
	if key!=last_frame:
		texture=Hero.sheet_frame(sheet_id,dir,col)
		last_frame=key
	if is_instance_valid(sign):
		sign.position=Vector3(0,2.1,0)
