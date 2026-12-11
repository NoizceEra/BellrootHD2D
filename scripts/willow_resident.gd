extends Sprite3D
## Authored cosmetic circuits. Position is smooth, frame selection is bounded.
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
var cadence:=24.0
var dwell:=.4
var facing:=0
var ecosystem:=false
const PERIOD:=24.0

static func position_at(points:Array[Vector3],seconds:float,period:float=PERIOD,rest:float=.4)->Vector3:
	if points.is_empty():return Vector3.ZERO
	if points.size()==1:return points[0]
	var interval:=maxf(period,1.0)/float(points.size())
	var t:=fposmod(seconds,maxf(period,1.0))/interval
	var i:=mini(int(t),points.size()-1)
	var pause:=clampf(rest,0.0,.85)
	var progress:=clampf((fposmod(t,1.0)-pause)/(1.0-pause),0.0,1.0)
	return points[i].lerp(points[(i+1)%points.size()],smoothstep(0.0,1.0,progress))

func configure_ecosystem(index:int)->void:
	ecosystem=true
	# Local residents have differing work and rest rhythms rather than marching in unison.
	cadence=18.0+float(posmod(index*7,17))
	dwell=.28+float(posmod(index*3,5))*.08
	elapsed=float(index)*3.17
	position=position_at(route,elapsed,cadence,dwell)

func _process(delta:float)->void:
	if not is_instance_valid(player):return
	# Keep vendor stationary while someone is within talking distance.
	if schedule_name!="merchant" or global_position.distance_squared_to(player.global_position)>6.25:
		elapsed+=delta
	# Don't animate or sample sprites outside view range. Resume on the authored circuit.
	if global_position.distance_squared_to(player.global_position)>625.0 and anchor.distance_squared_to(player.global_position)>625.0:
		return
	var previous:=position
	position=position_at(route,elapsed,cadence,dwell) if not route.is_empty() else anchor
	var moving:=position-previous
	var walking:=moving.length_squared()>.000001
	if walking:facing=Pixel.dir_from(Vector2(moving.x,moving.z))
	tick-=delta
	if tick>0.0:return
	tick=.12 if ecosystem else .20
	var col:=4+int(elapsed*7.0)%6 if walking else int(elapsed*3.0)%4
	var key:="%d/%d"%[facing,col]
	if key!=last_frame:
		texture=Hero.sheet_frame(sheet_id,facing,col)
		last_frame=key
	if is_instance_valid(sign):sign.position=Vector3(0,2.1,0)
