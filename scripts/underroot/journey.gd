extends Node3D
## Isolated native expedition preview; no live registry, save writes or networking.
const Landing=preload("res://scripts/underroot/landing.gd")
const Refuge=preload("res://scripts/underroot/refuge.gd")
const Life=preload("res://scripts/underroot/refuge_life.gd")
const Props=preload("res://scripts/underroot/props.gd")
const Charter=preload("res://scripts/underroot/charter.gd")
const Story=preload("res://scripts/lebellia_story.gd")
const AREAS:=["landing","refuge","lumenwater"]
const TITLES:={"landing":"Lower Survey Landing","refuge":"Rootside Refuge","lumenwater":"Lumenwater Trail"}
const WEST:=Vector3(-16,.65,0)
const EAST:=Vector3(16,.65,0)
const MARKERS:={"waterline":Vector3(-9,.65,3.0),"survey_post":Vector3(0,.65,3.0),"root_inscription":Vector3(9,.65,3.0)}
const NOTES:={"waterline":"Waterline: the stream has worn shallow channels into the stone.","survey_post":"Survey post: markings disagree about the direction of an older path.","root_inscription":"Root inscription: weathered marks remain unreadable."}
var area:=""
var revision:=0
var lite:=false
var shift:=0
var world:Node3D
var actor:CharacterBody3D
var sound:AudioStreamPlayer
var muted:=false
var journal:Array[String]=[]
var field_notes:Array[String]=[]
var active:=false

func start(flags:Dictionary,low_detail:bool=false)->bool:
	if active or Charter.state(flags)!="accepted" or not Story.underroot_briefing_status(flags).briefing_available:return false
	lite=low_detail
	actor=CharacterBody3D.new()
	actor.name="SurveyWalker"
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.30
	capsule.height=1.2
	var hit:=CollisionShape3D.new()
	hit.shape=capsule
	actor.add_child(hit)
	var skin:=CapsuleMesh.new()
	skin.radius=.30
	skin.height=1.2
	Props.mesh(actor,skin,Vector3.ZERO,Props.material(Color("#d5c278")))
	add_child(actor)
	sound=AudioStreamPlayer.new()
	preload("res://scripts/sfx.gd").ensure_buses()
	sound.bus="Music"
	var stream:=_music_stream()
	if stream!=null:
		sound.stream=stream
		sound.volume_db=-8.0
	add_child(sound)
	if sound.stream!=null and DisplayServer.get_name()!="headless":sound.play()
	active=true
	_install("landing",WEST)
	return true

# ResourceLoader, not a raw filesystem load: raw loads break in
# exported builds (C02). Duplicate before looping so the shared
# cached stream keeps its imported loop=false for other users.
static func _music_stream()->AudioStreamOggVorbis:
	var loaded:=ResourceLoader.load("res://art/underroot/quiet_roots.ogg") as AudioStreamOggVorbis
	if loaded==null:return null
	var stream:=loaded.duplicate() as AudioStreamOggVorbis
	stream.loop=true
	return stream

func _trail()->Node3D:
	var n:=Node3D.new()
	n.name="LumenwaterPrototype"
	var moss:=Props.material(Color("#304e48"))
	var rock:=Props.material(Color("#46564c"))
	var water:=Props.material(Color("#317b83"),.26)
	var path:=Props.material(Color("#ad956c"))
	Landing.solid(n,Vector3(0,-.35,0),Vector3(40,.7,26),moss)
	for side in [-1,1]:
		Landing.solid(n,Vector3(0,1.4,side*13.2),Vector3(41,2.8,.8),rock)
		Landing.solid(n,Vector3(side*20.2,1.4,0),Vector3(.8,2.8,26),rock)
		Props.box(n,Vector3(0,.025,side*6.2),Vector3(37,.05,6.5),water)
		for i in 8:
			var x:float=-17+i*4.8
			Props.glowcap(n,Vector3(x,0,side*(9.8+.25*cos(i))),.65+float(i%3)*.25)
			Props.cylinder(n,Vector3(x,1.0,side*11.4),.22,.9,2.1+float(i%3)*.6,rock,5)
			Props.box(n,Vector3(x,.055,side*6.0),Vector3(1.6,.015,.05),Props.material(Color("#8dc6b9"),.16))
	Props.box(n,Vector3(0,.035,0),Vector3(38,.07,4.2),path)
	for x in [-11.,0.,11.]:
		Props.root_arch(n,Vector3(x,0,0))
		Props.lantern(n,Vector3(x,0,3.1),lite)
	return n

func _dress(parent:Node3D,id:String)->void:
	var stone:=Props.material(Color("#344842"))
	var stone_light:=Props.material(Color("#53675b"))
	var bark:=Props.material(Color("#4b3933"))
	var edge:float=10.1 if id=="landing" else 12.0
	for side in [-1,1]:
		for i in 10:
			var x:float=-18.0+float(i)*4.0
			var b:=SphereMesh.new()
			b.radial_segments=7
			b.rings=3
			b.radius=.8
			b.height=1.6
			var rock:=Props.mesh(parent,b,Vector3(x,.65,side*edge),stone if i%2==0 else stone_light)
			rock.scale=Vector3(1.4+float(i%3)*.35,1.0+float(i%4)*.27,1.0)
			rock.rotation.y=float(i)*.71
			if i%2==0:
				var root:=Props.cylinder(parent,Vector3(x,2.1,side*(edge-.35)),.22,.6,3.8,bark,6)
				root.rotation.z=deg_to_rad(float(i%3-1)*16.0)
	if id=="lumenwater":
		var mat:=Props.material(Color("#cbac70"),.28)
		for key in MARKERS:
			var a:Vector3=MARKERS[key]
			Props.cylinder(parent,Vector3(a.x,.4,a.z),.25,.45,.8,mat,6)
			var label:=Label3D.new()
			label.text=str(key).replace("_"," ").capitalize()
			label.font_size=32
			label.pixel_size=.010
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			label.position=Vector3(a.x,1.65,a.z)
			parent.add_child(label)

func inspect_marker()->String:
	if not active or area!="lumenwater" or not actor.position.is_finite():return ""
	for id in MARKERS:
		if actor.position.distance_to(MARKERS[id])<=1.7:
			if not id in field_notes:field_notes.append(id)
			return NOTES[id]
	return ""

func _gate_marker(parent:Node3D,at:Vector3,label_text:String)->void:
	var label:=Label3D.new()
	label.text=label_text
	label.font_size=40
	label.pixel_size=.012
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.position=Vector3(at.x,2.3,at.z)
	parent.add_child(label)
	Props.box(parent,Vector3(at.x,.09,at.z),Vector3(2.8,.04,3.8),Props.material(Color("#d4bb7c"),.25))

func close_preview()->void:
	active=false
	if is_instance_valid(sound):
		sound.stop()
		sound.stream=null

func _exit_tree()->void:
	close_preview()

func _install(id:String,arrival:Vector3)->void:
	var next:Node3D
	match id:
		"landing":next=Landing.build(lite)
		"refuge":
			next=Refuge.build(lite)
			Life.decorate(next,shift,lite)
		"lumenwater":next=_trail()
		_:return
	_dress(next,id)
	var index:=AREAS.find(id)
	if index>0:_gate_marker(next,WEST,"To "+TITLES[AREAS[index-1]])
	if index<AREAS.size()-1:_gate_marker(next,EAST,"To "+TITLES[AREAS[index+1]])
	# New map built before detaching old; no physics overlap or stale scene.
	if is_instance_valid(world):
		remove_child(world)
		world.queue_free()
	world=next
	add_child(world)
	area=id
	actor.position=arrival
	actor.velocity=Vector3.ZERO
	revision+=1
	if not TITLES[id] in journal:journal.append(TITLES[id])

func travel(source:String,target:String,expected_revision:int)->bool:
	if not active or source!=area or expected_revision!=revision or not AREAS.has(target) or not actor.position.is_finite():return false
	var i:=AREAS.find(area)
	var j:=AREAS.find(target)
	if absi(i-j)!=1:return false
	var gate:=EAST if j>i else WEST
	if actor.position.distance_to(gate)>1.5:return false
	_install(target,WEST if j>i else EAST)
	return true

func available_route()->String:
	if not active:return ""
	var i:=AREAS.find(area)
	if i<AREAS.size()-1 and actor.position.distance_to(EAST)<=1.5:return AREAS[i+1]
	if i>0 and actor.position.distance_to(WEST)<=1.5:return AREAS[i-1]
	return ""

func walk(direction:Vector2,seconds:float)->void:
	if not active or not direction.is_finite() or not is_finite(seconds):return
	var d:=direction.limit_length(1.0)
	actor.move_and_collide(Vector3(d.x,0,d.y)*4.5*clampf(seconds,0.0,.1))

func talk()->String:
	if not active or area!="refuge":return ""
	var id:=Life.nearby(actor.position,shift)
	return Life.dialogue(id)

func set_muted(value:bool)->void:
	muted=value
	if is_instance_valid(sound):
		sound.volume_db=-80.0 if value else -8.0
		if sound.playing:sound.stream_paused=value

func change_shift()->bool:
	if not active or area!="refuge":return false
	shift=1-shift
	var old:=actor.position
	_install(area,old)
	return true
