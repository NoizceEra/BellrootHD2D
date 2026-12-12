extends RefCounted
## Cosmetic navigator only. No body, combat stats, party slot, or rewards.
const Deep=preload("res://scripts/underroot/deep_regions.gd")
var mode:="archive"
var actor:Node3D
var region:=""
var wait_region:=""
var wait_at:=Vector3.ZERO
var trail:Array[Vector3]=[]
var last:=Vector3.INF
func clear_actor()->void:
	if is_instance_valid(actor):
		if actor.get_parent()!=null:actor.get_parent().remove_child(actor)
		actor.queue_free()
	actor=null
	region=""
	trail.clear()
	last=Vector3.INF
func reset()->void:
	clear_actor()
	mode="archive"
	wait_region=""
func command(action:String,zone:String,pos:Vector3)->bool:
	if zone=="" or not pos.is_finite():return false
	match action:
		"follow","recall":
			if action=="recall" and mode!="wait":return false
			mode="follow"
			wait_region=""
			clear_actor()
		"wait":
			if mode!="follow":return false
			mode="wait"
			wait_region=zone
			wait_at=actor.global_position if is_instance_valid(actor) else pos
		"archive":
			reset()
		_:return false
	return true
func _create(world:Node3D,zone:String,pos:Vector3)->void:
	actor=Node3D.new()
	actor.name="UNAA_Traveller"
	world.add_child(actor)
	actor.global_position=pos
	Deep.navigator(actor,Vector3.ZERO)
	var s:AnimatedSprite3D=actor.get_node("UNAA_XII")
	s.modulate=Color.WHITE
	var atlas:=Deep.art("unaa_travel")
	if atlas!=null:
		s.sprite_frames.add_animation("travel")
		s.sprite_frames.set_animation_speed("travel",8.0)
		for i in 8:
			var frame:=AtlasTexture.new()
			frame.atlas=atlas
			frame.region=Rect2(i*128,0,128,128)
			s.sprite_frames.add_frame("travel",frame)
	s.play("awake")
	var label:Label3D=actor.get_node("UNAA_Name")
	label.text="UNAA-XII"
	label.visibility_range_end=9.0
	region=zone
func tick(world:Node3D,zone:String,pos:Vector3,allowed:bool,delta:float=.1,reduced:bool=false)->void:
	if not allowed or mode=="archive" or zone=="" or not pos.is_finite() or (mode=="wait" and zone!=wait_region):
		clear_actor()
		return
	if not is_instance_valid(actor) or region!=zone:
		clear_actor()
		_create(world,zone,wait_at if mode=="wait" else pos)
	var sprite:AnimatedSprite3D=actor.get_node("UNAA_XII")
	if mode=="wait":
		if sprite.animation!="awake":sprite.play("awake")
		actor.global_position=wait_at
		return
	# Follow successive sampled points with bounded motion instead of jumping
	# to the oldest breadcrumb on each sample. Not an obstacle-aware agent.
	if not last.is_finite() or last.distance_to(pos)>4.0 or actor.global_position.distance_to(pos)>4.0:
		trail.clear()
		actor.global_position=pos
		last=pos
		trail.append(pos)
	elif last.distance_to(pos)>=.35:
		last=pos
		trail.append(pos)
		if trail.size()>16:
			trail.clear()
			actor.global_position=pos
			trail.append(pos)
	var moving:=false
	if trail.size()>4:
		var before:=actor.global_position
		actor.global_position=before.move_toward(trail[0],clampf(delta,0.0,.15)*5.0)
		moving=before.distance_to(actor.global_position)>.001
		if actor.global_position.distance_to(trail[0])<.01:trail.pop_front()
	var animation:="travel" if moving and not reduced and sprite.sprite_frames.has_animation("travel") else "awake"
	if sprite.animation!=animation:sprite.play(animation)
	if reduced:sprite.pause()
	elif not sprite.is_playing():sprite.play(animation)
