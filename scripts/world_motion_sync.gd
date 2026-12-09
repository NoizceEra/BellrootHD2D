extends RefCounted
## Client prediction bookkeeping. Server positions remain authoritative.
const MAX_SPEED := 4.0
const MIN_INPUT_INTERVAL := 0.125
const MOVING_INTERVAL := 0.18
const IDLE_INTERVAL := 0.50
const HISTORY_CAP := 32
var history := {}
var last_direction := Vector2.ZERO
var elapsed := 0.5
var last_seq := -1
var rtt_ms := -1.0
var correction := Vector2.ZERO

func reset() -> void:
	history.clear()
	last_direction=Vector2.ZERO
	elapsed=IDLE_INTERVAL
	last_seq=-1
	rtt_ms=-1.0
	correction=Vector2.ZERO

func should_send(delta: float,direction: Vector2) -> bool:
	elapsed+=delta
	var changed:=direction.distance_to(last_direction)>0.12
	var interval:=IDLE_INTERVAL if direction.length()<0.01 else MOVING_INTERVAL
	return elapsed>=interval or (changed and elapsed>=MIN_INPUT_INTERVAL)

func sent(seq: int,at: int,local_position: Vector2,direction: Vector2) -> void:
	elapsed=0.0
	last_direction=direction
	history[seq]={"at":at,"position":local_position}
	while history.size()>HISTORY_CAP:
		history.erase(history.keys().front())

func acknowledge(seq: int,at: int,server_position: Vector2,current: Vector2,moving: bool) -> bool:
	if seq<last_seq:
		return false
	var fresh:=seq>last_seq
	last_seq=seq
	if history.has(seq):
		var sample: Dictionary=history[seq]
		var measured:=float(maxi(0,at-int(sample.at)))
		rtt_ms=measured if rtt_ms<0.0 else lerpf(rtt_ms,measured,0.20)
		# Compare against the position associated with the acknowledged input,
		# not the current predicted position (which includes later inputs).
		var error: Vector2=server_position-(sample.position if moving else current)
		var tolerance:=clampf(0.15+MAX_SPEED*maxf(0.0,rtt_ms)*0.0005,0.15,0.85) if moving else 0.08
		correction=Vector2.ZERO if error.length()<=tolerance else error
		for key in history.keys():
			if int(key)<=seq:
				history.erase(key)
	elif not moving:
		var error:=server_position-current
		correction=Vector2.ZERO if error.length()<=0.08 else error
	elif fresh and current.distance_to(server_position)>5.0:
		correction=server_position-current
	# Never repeatedly chase the same old acknowledgement during movement.
	return true

func step(delta: float) -> Vector2:
	if correction.length()>2.5:
		var jump:=correction
		correction=Vector2.ZERO
		return jump
	if correction.length()<0.02:
		correction=Vector2.ZERO
		return Vector2.ZERO
	var amount:=correction*minf(1.0,delta*8.0)
	correction-=amount
	return amount
