extends Node3D
## Inhabited waysides in the nine local-only hinterland districts.
## Scenic inhabitants, not online peers, quest vendors, or combat targets.
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/hero.gd")
const S=preload("res://scripts/hinterland_sites.gd")
# [stable id, title, local x,z, worker sheet, occupation, visual style]
const CAMPS={
 "chimecross":[["bramble_watch","Bramble Watch",-79,0,"hermit","Woodland watcher","timber"],["clover_packing","Clover Packing Yard",-49,-9,"farmer","Seed packer","basket"],["oldroot_rest","Oldroot Rest",-50,10,"gatherer","Wayfarer","cloth"]],
 "cloudgrove":[["aether_rig","Aether Rigging Rest",124,-27,"owl_wayfinder","Rigging keeper","sail"],["starweft_log","Starweft Survey Post",145,-28,"owl_archivist","Star surveyor","chart"],["nimbus_post","Nimbus Parcel Stop",143,3,"merchant","Parcel keeper","parcel"]],
 "willowmere":[["moonreed_dry","Moonreed Drying Rack",33,0,"turtle_orra_work","Reed dryer","reed"],["shellsong_bench","Shellsong Repair Post",52,-2,"turtle_hesh_work","Shell repairer","shell"],["tideglass_rest","Tideglass Rest Landing",72,5,"turtle_talla","Marsh host","tea"]]
}
const PALETTES={"chimecross":["71533d","b38b5a","91aa69","edcb92","cf9b96"],"cloudgrove":["576d91","c9ad78","9bc8df","eee2c3","bfa6d6"],"willowmere":["705742","b89b70","75a893","e4d5a0","c9a5c6"]}
var world:Node3D
var region:=""
var lite_mode:=false
var mats:Array[StandardMaterial3D]=[]
var actors:Array[Sprite3D]=[]
var poses:Array=[]
var cloth:Array[Node3D]=[]
var rest_angles:Array[float]=[]
var clock:=0.0
var elapsed:=0.0
static func attach(parent:Node3D,id:String,offset:Vector3,lite:bool)->Node3D:
	if not CAMPS.has(id):return null
	var key:="HinterlandWaystations_"+id
	var old:=parent.get_node_or_null(key) as Node3D
	if old!=null:return old
	var n=load("res://scripts/hinterland_waystations.gd").new()
	n.name=key
	n.position=offset
	n.world=parent
	n.region=id
	n.lite_mode=lite
	parent.add_child(n)
	n.build()
	return n
func box(p:Node3D,at:Vector3,size:Vector3,i:int)->MeshInstance3D:
	var n:=P.box(p,at,size,mats[i])
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	return n
func cyl(p:Node3D,at:Vector3,a:float,b:float,h:float,i:int)->MeshInstance3D:
	var n:=P.cylinder(p,at,a,b,h,mats[i],7)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	return n
func shelter(p:Node3D,style:String)->void:
	box(p,Vector3(0,.025,0),Vector3(2.2,.045,1.6),1)
	for x in [-.87,.87]:
		cyl(p,Vector3(x,.75,-.55),.055,.07,1.5,0)
	box(p,Vector3(0,1.51,-.53),Vector3(1.95,.09,.15),0)
	var awning:=box(p,Vector3(0,1.46,-.17),Vector3(2.0,.07,.92),2)
	awning.rotation.x=.13
	if style in ["sail","cloth","reed"]:
		for i in (1 if lite_mode else 3):
			var flag:=box(p,Vector3(-.45+i*.45,1.18,-.55),Vector3(.31,.49,.035),4 if i%2==0 else 3)
			cloth.append(flag);rest_angles.append(flag.rotation.z)
	box(p,Vector3(-.34,.34,-.24),Vector3(.92,.13,.5),0)
	for x in [-.66,-.06]:box(p,Vector3(x,.14,-.24),Vector3(.14,.28,.42),0)
	match style:
		"timber":
			for i in 3:cyl(p,Vector3(-.6+i*.24,.49,-.24),.11,.12,.17,1).rotation.z=PI*.5
		"basket","parcel":
			for x in [-.6,-.17]:
				cyl(p,Vector3(x,.54,-.24),.17,.15,.26,1) if style=="basket" else box(p,Vector3(x,.54,-.24),Vector3(.31,.27,.34),1)
				box(p,Vector3(x,.69,-.24),Vector3(.075,.035,.29),3)
		"cloth","reed":
			for i in 3:box(p,Vector3(-.61+i*.25,.49,-.24),Vector3(.19,.14,.37),4 if i%2==0 else 2)
		"sail","chart":
			box(p,Vector3(-.34,.44,-.24),Vector3(.73,.04,.4),3)
			for i in 3:box(p,Vector3(-.56+i*.22,.48,-.24),Vector3(.035,.04,.3),2)
		"shell":
			for x in [-.6,-.17]:
				cyl(p,Vector3(x,.48,-.24),.04,.15,.17,4)
				cyl(p,Vector3(x,.6,-.24),.04,.11,.09,3)
		"tea":
			cyl(p,Vector3(-.32,.60,-.24),.10,.17,.35,2)
			for x in [-.65,.02]:cyl(p,Vector3(x,.49,-.24),.085,.06,.16,3)
	if not lite_mode:
		cyl(p,Vector3(-.88,.16,.42),.18,.16,.32,0)
		cyl(p,Vector3(-.88,.36,.42),.13,.18,.08,2)
func citizen(p:Node3D,id:String)->void:
	var a:=Sprite3D.new()
	a.name="LocalResident"
	a.position=Vector3(.58,0,.23)
	a.pixel_size=H.PIXEL
	a.offset=Vector2(0,H.CELL/2.0-H.FEET)
	a.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	a.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var frames:Array[Texture2D]=[]
	for i in 4:frames.append(H.sheet_frame(id,0,i))
	a.texture=frames[0]
	p.add_child(a)
	actors.append(a);poses.append(frames)
func build()->void:
	for i in PALETTES[region].size():mats.append(P.material(Color(PALETTES[region][i])))
	for row in CAMPS[region]:
		var p:=Node3D.new()
		p.name="Camp_"+row[0]
		p.position=Vector3(row[2],0,row[3])
		add_child(p)
		shelter(p,row[6])
		citizen(p,row[4])
		var label:=Label3D.new()
		var voices=load("res://scripts/wayside_voices.gd")
		label.text=voices.PEOPLE[row[0]][0]+" · "+row[5]+" — "+row[1]
		label.position=Vector3(0,1.92,0)
		label.font_size=24
		label.pixel_size=.005
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.visibility_range_end=7.0
		p.add_child(label)
		if voices.STOCK.has(row[0]):
			if lite_mode:
				cyl(p,Vector3(-.88,.16,.42),.18,.16,.32,0)
				cyl(p,Vector3(-.88,.36,.42),.13,.18,.08,2)
			var sign:=Label3D.new()
			sign.text="Supplies"
			sign.position=Vector3(-.88,.9,.42)
			sign.font_size=25
			sign.pixel_size=.005
			sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			sign.visibility_range_end=5.0
			p.add_child(sign)
func tick(seconds:float,reduced:bool,viewer:Node3D=null)->void:
	for i in actors.size():
		var a:=actors[i]
		if not reduced and is_instance_valid(viewer) and a.global_position.distance_squared_to(viewer.global_position)>225:continue
		a.texture=poses[i][0 if reduced else posmod(int(seconds*2.2+i*1.3),4)]
	for i in cloth.size():cloth[i].rotation.z=rest_angles[i]+(0.0 if reduced else .08*sin(seconds*.8+i))
func _process(delta:float)->void:
	if not is_instance_valid(world):return
	elapsed+=delta;clock+=delta
	if elapsed<.2:return
	elapsed=0
	var g:Variant=world.get("game")
	if not is_instance_valid(g) or not is_instance_valid(g.player):return
	var hud:Variant=g.get("hud")
	tick(clock,is_instance_valid(hud) and bool(hud.get("access_motion")),g.player)
