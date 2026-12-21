extends Sprite3D
## Authored cosmetic circuits. Position is smooth, frame selection is bounded.
const Hero:=preload("res://scripts/hero.gd")
const Unit:=preload("res://scripts/unit.gd")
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
# Capital-only occupational routes use a local session clock, not save or server authority.
var occupation:=""
var occupation_profile:=Vector3.ZERO
var occupation_offset:=0.0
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

# Period (seconds), duty at first stop, rest at second stop.
static func profile_for(role:String)->Vector3:
	match role:
		"royal_watch":return Vector3(48.0,.34,.22)
		"merchant":return Vector3(84.0,.48,.20)
		"brewer":return Vector3(70.0,.42,.23)
		"farmer":return Vector3(64.0,.36,.22)
		"gatherer":return Vector3(56.0,.26,.26)
		"tinker":return Vector3(78.0,.46,.18)
		"turtle_bracken","turtle_talla":return Vector3(90.0,.35,.30)
		"owl_archivist":return Vector3(96.0,.50,.18)
		_:return Vector3(60.0,.32,.24)

# A continuous loop: duty, outbound walk, rest, return walk.
# Stay on the authored safe segment and keep both endpoints continuous across wrap.
static func occupation_position_at(points:Array[Vector3],seconds:float,profile:Vector3)->Vector3:
	if points.size()!=2:return position_at(points,seconds)
	var period:=maxf(profile.x,1.0)
	var duty:=clampf(profile.y,0.0,.75)
	var rest:=clampf(profile.z,0.0,.85-duty)
	var travel:=(1.0-duty-rest)*.5
	var t:=fposmod(seconds,period)/period
	if t<duty:return points[0]
	if t<duty+travel:
		return points[0].lerp(points[1],smoothstep(0.0,1.0,(t-duty)/travel))
	if t<duty+travel+rest:return points[1]
	return points[1].lerp(points[0],smoothstep(0.0,1.0,(t-duty-travel-rest)/travel))

func configure_ecosystem(index:int,role:String="")->void:
	ecosystem=true
	# Local residents have differing work and rest rhythms rather than marching in unison.
	cadence=18.0+float(posmod(index*7,17))
	dwell=.28+float(posmod(index*3,5))*.08
	elapsed=float(index)*3.17
	occupation=role
	if not occupation.is_empty():
		occupation_profile=profile_for(occupation)
		occupation_offset=float(posmod(index*19,97))
		elapsed=float(Time.get_ticks_msec())/1000.0+occupation_offset
		position=occupation_position_at(route,elapsed,occupation_profile)
	else:
		position=position_at(route,elapsed,cadence,dwell)

func _process(delta:float)->void:
	if not is_instance_valid(player):return
	# Draw ratchet (wave 44): residents kept the authored default
	# cast_shadow=ON at any distance — the last world-root sprite
	# family casting into both sun splits at 24-50 m (2 orchard /
	# 5 roots census casters). Same 24 m actor profile as enemies/
	# town NPCs/chorlings; applied before the 25 m animation early
	# return below so far residents still drop out of the shadow
	# pass. Near residents keep double-sided grounding.
	Unit.apply_shadow_profile(self,global_position.distance_squared_to(player.global_position))
	# Keep vendor stationary while someone is within talking distance.
	if not occupation.is_empty():
		elapsed=float(Time.get_ticks_msec())/1000.0+occupation_offset
	elif schedule_name!="merchant" or global_position.distance_squared_to(player.global_position)>6.25:
		elapsed+=delta
	# Don't animate or sample sprites outside view range. Resume on the authored circuit.
	if global_position.distance_squared_to(player.global_position)>625.0 and anchor.distance_squared_to(player.global_position)>625.0:
		return
	var previous:=position
	if not occupation.is_empty():
		position=occupation_position_at(route,elapsed,occupation_profile)
	else:
		position=position_at(route,elapsed,cadence,dwell) if not route.is_empty() else anchor
	var moving:=position-previous
	var walking:=moving.length_squared()>.000001
	if walking:facing=Pixel.dir_from(Vector2(moving.x,moving.z))
	tick-=delta
	if tick>0.0:return
	tick=.12 if ecosystem else .20
	var col:=4+int(elapsed*7.0)%6 if walking else int(elapsed*3.0)%4
	var reduced:=false
	if has_meta("capital_model_id"):
		var g:Node=player.get("game")
		if is_instance_valid(g):reduced=bool(g.options.get("reduced_motion",false))
	var selected:=0 if reduced else col
	var key:="%d/%d/%s"%[facing,selected,str(reduced)]
	if key!=last_frame:
		if not preload("res://scripts/capital_species_3d.gd").select_frame(self,facing,selected):
			texture=Hero.sheet_frame(sheet_id,facing,selected)
		last_frame=key

	if is_instance_valid(sign):sign.position=Vector3(0,2.1,0)
