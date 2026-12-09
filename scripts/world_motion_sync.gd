extends RefCounted
## Predict immediately, compare server snapshots with the corresponding local time.
## The server never trusts client position or client time.
const MAX_SPEED := 4.0
const MIN_INPUT_INTERVAL := 0.08
const MOVING_INTERVAL := 0.125
const IDLE_INTERVAL := 0.50
const HISTORY_CAP := 32
const TRAIL_CAP := 180
var history := {}
var trail: Array[Dictionary] = []
var last_direction := Vector2.ZERO
var elapsed := 0.5
var last_seq := -1
var last_snapshot_time := -1
var rtt_ms := -1.0
var correction := Vector2.ZERO
var applied := Vector2.ZERO
var correction_count := 0
var max_error := 0.0

func reset() -> void:
	history.clear()
	trail.clear()
	last_direction=Vector2.ZERO
	elapsed=IDLE_INTERVAL
	last_seq=-1
	last_snapshot_time=-1
	rtt_ms=-1.0
	correction=Vector2.ZERO
	applied=Vector2.ZERO
	correction_count=0
	max_error=0.0

func should_send(delta: float,direction: Vector2) -> bool:
	elapsed+=delta
	var changed:=direction.distance_to(last_direction)>0.12
	var interval:=IDLE_INTERVAL if direction.length()<0.01 else MOVING_INTERVAL
	return elapsed>=interval or (changed and elapsed>=MIN_INPUT_INTERVAL)

func record(at: int,position: Vector2) -> void:
	var sample: Dictionary={"at":at,"position":position,"applied":applied}
	if not trail.is_empty() and int(trail.back().at)==at:
		trail[trail.size()-1]=sample
	else:
		trail.append(sample)
	while trail.size()>TRAIL_CAP or (trail.size()>2 and at-int(trail[0].at)>3000):
		trail.pop_front()

func sent(seq: int,at: int,local_position: Vector2,direction: Vector2) -> void:
	elapsed=0.0
	last_direction=direction
	history[seq]={"at":at,"direction":direction}
	record(at,local_position)
	while history.size()>HISTORY_CAP:
		history.erase(history.keys().front())

func sample_at(at: int) -> Dictionary:
	if trail.is_empty() or at<int(trail[0].at) or at>int(trail.back().at):
		return {}
	for i in range(trail.size()-1,-1,-1):
		var a: Dictionary=trail[i]
		if int(a.at)<=at:
			if i==trail.size()-1:
				return a
			var b: Dictionary=trail[i+1]
			var f:=float(at-int(a.at))/maxf(1.0,float(int(b.at)-int(a.at)))
			return {"position":Vector2(a.position).lerp(b.position,f),"applied":Vector2(a.applied).lerp(b.applied,f)}
	return {}

func acknowledge(seq: int,at: int,server_position: Vector2,current: Vector2,moving: bool,input_age_ms: int=-1) -> bool:
	if seq<last_seq:
		return false
	var fresh:=seq>last_seq
	last_seq=seq
	record(at,current)
	if not history.has(seq):
		return true
	var sent_sample: Dictionary=history[seq]
	var age:=input_age_ms
	# Old servers do not include input age. Estimate the first tick delay,
	# and ignore repeated moving ACKs whose sample time cannot be recovered.
	if age<0:
		if not fresh and (moving or last_direction.length()>0.01):
			return true
		age=mini(25,maxi(0,at-int(sent_sample.at)))
	if age>3000 or int(sent_sample.at)+age>at:
		return true
	if fresh:
		var measured:=float(maxi(0,at-int(sent_sample.at)-age))
		rtt_ms=measured if rtt_ms<0.0 else lerpf(rtt_ms,measured,0.20)
	var sample_time:=int(sent_sample.at)+age
	if sample_time<=last_snapshot_time:
		return true
	last_snapshot_time=sample_time
	var sample:=sample_at(sample_time)
	if sample.is_empty():
		return true
	var idle:=not moving and last_direction.length()<0.01 and Vector2(sent_sample.direction).length()<0.01
	var error:=server_position-Vector2(sample.position)-(applied-Vector2(sample.applied))
	var tolerance:=0.10 if idle else clampf(0.22+MAX_SPEED*maxf(0.0,rtt_ms)*0.00035,0.22,0.65)
	if error.length()<=tolerance:
		correction=Vector2.ZERO
	else:
		correction=error
		correction_count+=1
		max_error=maxf(max_error,error.length())
	return true

func step(delta: float) -> Vector2:
	if correction.length()<0.02:
		correction=Vector2.ZERO
		return Vector2.ZERO
	# No hard teleport during routine movement; cap at 2 world units/s.
	return (correction*minf(1.0,delta*7.0)).limit_length(maxf(0.0,delta)*2.0)

func commit(requested: Vector2,actual: Vector2) -> void:
	applied+=actual
	correction-=actual
	# Native collider disagrees with server; never force through a wall.
	if requested.distance_to(actual)>0.01:
		correction=Vector2.ZERO
