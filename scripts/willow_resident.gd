extends Sprite3D
const Hero:=preload("res://scripts/hero.gd")
var sheet_id:=""
var anchor:=Vector3.ZERO
var elapsed:=0.0
var tick:=0.0
var last_frame:=""
var player:Node3D
func _process(delta:float)->void:
	if not is_instance_valid(player) or global_position.distance_squared_to(player.global_position)>625.0:
		return
	elapsed+=delta
	tick-=delta
	if tick>0.0:
		return
	tick=.25
	var cycle:=fmod(elapsed,16.0)
	var shift:=sin(cycle*TAU/16.0)*.45
	position=anchor+Vector3(shift,0,0)
	var dir:=2 if cos(cycle*TAU/16.0)>0 else 6
	var col:=4+int(elapsed*4.0)%6 if absf(cos(cycle*TAU/16.0))>.55 else int(elapsed*3.0)%4
	var key:="%d/%d"%[dir,col]
	if key!=last_frame:
		texture=Hero.sheet_frame(sheet_id,dir,col)
		last_frame=key
