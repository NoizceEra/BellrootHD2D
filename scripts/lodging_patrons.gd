extends Node3D
## Room-stream-owned, cosmetic visitors. Never quest actors, shopkeepers or network peers.
const Hero=preload("res://scripts/hero.gd")
const Pose=preload("res://scripts/civic_performance.gd")
const Lite=preload("res://scripts/lite.gd")
const VISITORS={
 "inn":["farmer","gatherer"],"perch":["owl_wayfinder","owl_archivist"],
 "willow_reedmarket":["turtle_orra_work","turtle_hesh_work"],
 "lebellia_hearth":["owl_archivist","turtle_bracken"],
 "lodge_marsh":["turtle_talla","gatherer"],"lodge_amber":["merchant","farmer"],
 "lodge_glass":["brewer","turtle_bracken"],"lodge_ember":["smith","merchant"],
 "lodge_star":["sage","owl_wayfinder"],"lodge_root":["lamplighter","npc_underroot_fen"]
}
var viewer:Node3D
var hud:Node
var actors:Array[Sprite3D]=[]
var phase:=0.0
var accumulator:=0.0
static func attach(world:Node3D,id:String,c:Vector3,lite:bool)->Node3D:
	if not VISITORS.has(id):return null
	var n=load("res://scripts/lodging_patrons.gd").new()
	n.name="LodgingPatrons"
	n.position=c+Vector3(2.6,0,1.2)
	n.phase=float(VISITORS.keys().find(id))*2.3
	if is_instance_valid(world.get("game")):
		n.viewer=world.game.player
		n.hud=world.game.hud
	world.add_child(n)
	for i in (1 if lite else 2):
		var actor:=Sprite3D.new()
		actor.name="Patron_"+str(i)
		actor.position=Vector3(1.18 if i==0 else -1.18,0,0)
		actor.pixel_size=Hero.PIXEL
		actor.offset=Vector2(0,Hero.CELL/2.0-Hero.FEET)
		actor.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		actor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sheet:String=VISITORS[id][i]
		actor.set_meta("patron_sheet",sheet)
		actor.texture=Hero.sheet_frame(sheet,6 if i==0 else 2,0)
		n.add_child(actor)
		n.actors.append(actor)
		if id=="lebellia_hearth":
			preload("res://scripts/capital_species_3d.gd").attach(actor,"roam_"+sheet)
	n.tick(n.phase,true)
	n.set_process(is_instance_valid(n.viewer))
	return n
func tick(seconds:float,reduced:bool)->void:
	for i in actors.size():
		var a:=actors[i]
		var sample:=Vector3i(6 if i==0 else 2,0,0) if reduced else Pose.conversation(seconds,0,i,actors.size()==2)
		Pose.apply(a,str(a.get_meta("patron_sheet")),sample)
func _process(delta:float)->void:
	phase+=delta;accumulator+=delta
	if accumulator<.25:return
	accumulator=0
	if not is_instance_valid(viewer) or viewer.global_position.distance_squared_to(global_position)>225.0:return
	tick(phase,is_instance_valid(hud) and bool(hud.get("access_motion")))
