extends AudioStreamPlayer3D
## One pooled local occupational voice. Purely presentation; never a game event.
const CUES={"books":"paper","parcels":"paper","survey":"metal","seed":"wood","oven":"wood","glass":"glass","shell":"wood","weave":"cloth","sail":"cloth","tea":"tea","lantern":"metal","fungi":"wood"}
const PERFORMANCES=["performance_woodland","performance_royal","performance_sky","performance_marsh","performance_root"]
const RADIUS:=7.0
const INTERVAL:=.25
var cooldown:=0.0
var accumulator:=0.0
var active_source:Node3D
var cache:Dictionary={}
var emitted:=0
func _ready()->void:
	name="CivicSoundscape"
	bus="Ambience"
	unit_size=8.0
	max_distance=24.0
	attenuation_model=AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	max_polyphony=1
	autoplay=false
static func choose(pos:Vector3,candidates:Array)->Node3D:
	var nearest:Node3D
	var best:=RADIUS*RADIUS
	for n in candidates:
		if not is_instance_valid(n) or not n.is_inside_tree() or not n.is_visible_in_tree():continue
		var style:=str(n.get_meta("civic_sound_style",""))
		if style in PERFORMANCES:
			if not bool(n.get_meta("performance_active",false)):continue
		elif style=="dining":
			if not bool(n.get_meta("dining_active",false)):continue
		else:
			var worker:=n.get_node_or_null("Worker") as Sprite3D
			if worker==null or int(worker.get_meta("civic_activity",0))!=1:continue
			if not CUES.has(style):continue

		var d:float=n.global_position.distance_squared_to(pos)
		if d<best:nearest=n;best=d
	return nearest
func silence()->void:
	stop()
	stream=null
	active_source=null
func update_voice(pos:Vector3,dt:float,enabled:bool,master:float,candidates:Array)->void:
	cooldown=maxf(0.0,cooldown-dt)
	if not enabled or master<=0.0:
		if active_source!=null or playing:silence()
		return
	if is_instance_valid(active_source):
		if not active_source.is_inside_tree() or not active_source.is_visible_in_tree() or active_source.global_position.distance_squared_to(pos)>=RADIUS*RADIUS:
			silence()
		elif str(active_source.get_meta("civic_sound_style","")) in PERFORMANCES and not bool(active_source.get_meta("performance_active",false)):
			silence()
	elif playing or stream!=null:silence()
	volume_db=linear_to_db(maxf(.0001,master*.38))
	if cooldown>0.0 or playing:return
	var source:=choose(pos,candidates)
	if source==null:return
	var style:=str(source.get_meta("civic_sound_style"))
	var cue:String=style if style in PERFORMANCES or style=="dining" else CUES[style]
	if not cache.has(cue):
		cache[cue]=load("res://art/civic_audio/"+cue+".wav")
	if cache[cue]==null:return
	active_source=source
	global_position=source.global_position+(Vector3(.48,.55,.40) if style in PERFORMANCES else Vector3(-.42,.65,0))
	stream=cache[cue]
	cooldown=10.0 if style in PERFORMANCES else (7.0 if style=="dining" else 4.5)
	emitted+=1
	play()
func _process(delta:float)->void:
	accumulator+=delta
	if accumulator<INTERVAL:return
	var dt:=accumulator;accumulator=0.0
	var sfx:=get_parent()
	var game:=sfx.get_parent()
	if not is_instance_valid(game) or not game.has_method("in_combat"):return
	var player:Node3D=game.get("player")
	var enabled:bool=is_instance_valid(player) and bool(game.get("started")) and bool(sfx.get("music_on")) and not bool(sfx.get("finale_music")) and str(sfx.get("festival_region"))=="" and not get_tree().paused
	if enabled:
		enabled=bool(player.get("alive")) and not game.in_combat()
		var shared:Variant=game.get("shared_presence")
		if is_instance_valid(shared) and bool(shared.get("qa_expedition")):enabled=false
	update_voice(player.global_position if is_instance_valid(player) else Vector3.ZERO,dt,enabled,float(sfx.get("volume")),get_tree().get_nodes_in_group("civic_sound_source") if enabled else [])
