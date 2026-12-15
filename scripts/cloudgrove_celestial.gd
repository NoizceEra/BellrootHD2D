extends Node3D
## Authored sky architecture and local cosmetic citizens. No interaction authority.
const Kit=preload("res://scripts/lebellia_environment.gd")
const Models=preload("res://scripts/capital_species_3d.gd")
const Pose=preload("res://scripts/civic_performance.gd")
const RESIDENTS=[
	["Nursery keeper","roam_var_owl_barn",Vector3(-55,0,-.35)],
	["Seed apprentice","roam_var_frog_moss",Vector3(-45,0,-.35)],
	["Bell attendant","roam_owl_archivist",Vector3(44.5,0,.45)],
	["Sky pilgrim","roam_var_turtle_ivory",Vector3(55.5,0,.45)],
	["Silverwind gardener","roam_var_owl_russet",Vector3(93.3,0,5.5)],
	["Visiting archivist","roam_owl_wayfinder",Vector3(103.8,0,5.5)],
	["Larkglass sage","roam_var_turtle_ivory",Vector3(123.1,0,1.2)],
	["Chart apprentice","roam_var_owl_barn",Vector3(131.1,0,1.2)]
]
var source:WeakRef
var actors:Array[Sprite3D]=[]
var lite_mode:=false
var elapsed:=0.0
var accumulator:=0.0
static func prop(parent:Node3D,kind:String,at:Vector3,scale_vector:Vector3=Vector3.ONE)->Node3D:
	var n:=Kit.prop(parent,"celestial_"+kind,at,1.0,0.0,"celestial_kingdom")
	if n!=null:
		n.scale=scale_vector
		n.remove_meta("capital_environment_id")
		n.set_meta("celestial_architecture",kind)
	return n
static func populate(world:Node3D,center:Vector3,lite:bool)->Node3D:
	var n=load("res://scripts/cloudgrove_celestial.gd").new()
	n.name="CelestialCitizens"
	n.source=weakref(world);n.lite_mode=lite
	world.add_child(n)
	for i in RESIDENTS.size():
		if lite and i%2==1:continue
		var row:Array=RESIDENTS[i]
		var actor:=Sprite3D.new()
		actor.name="SkyCitizen_"+str(i)
		actor.position=center+row[2]
		n.add_child(actor)
		Models.attach(actor,str(row[1]))
		actor.pixel_size=.0195
		actor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		actor.set_meta("sky_resident_role",row[0])
		n.actors.append(actor)
	n.tick(0.0,true)
	return n
func tick(seconds:float,reduced:bool)->void:
	for i in actors.size():
		var actor:=actors[i]
		var sample:=Vector3i(0,0,0) if reduced else Pose.work(seconds,i,2 if i%2==0 else 6)
		Models.select_frame(actor,sample.x,sample.y)
		actor.set_meta("civic_activity",sample.z)
func _process(delta:float)->void:
	accumulator+=delta
	if accumulator<(.25 if lite_mode else .15):return
	elapsed+=accumulator;accumulator=0.0
	var w:Variant=source.get_ref() if source!=null else null
	if not is_instance_valid(w):return
	var g:Variant=w.get("game")
	if not is_instance_valid(g):return
	tick(elapsed,bool(g.options.get("reduced_motion",false)))
