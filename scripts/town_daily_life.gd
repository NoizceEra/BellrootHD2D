extends Node3D
## Town-owned, noninteractive work scenes. No collision, loot or server authority.
const P=preload("res://scripts/underroot/props.gd")
const CivicPose=preload("res://scripts/civic_performance.gd")
const CENTRES={"chimecross":Vector3.ZERO,"lebellia":Vector3(420,0,0),"willowmere":Vector3(-100,0,-75),"cloudgrove":Vector3(30,0,-170),"underroot":Vector3.ZERO}
# [id, label, sheet, style, local x, local z, actor in Lite]
# mend x=-5 (was -5.5): market stall collider at (-7,10.5) r1.6 overlapped its west footprint
# survey z=-2 (was 0) + tea z=-11 (was -12): runtime recheck 2026-12-21 found
# later-placed prop colliders at cloudgrove (60.6,-169.6) and willowmere z<=-87.3
const SCENES={
 "chimecross":[["seed_sort","Seed sorting","farmer","seed",-17,-5,true],["oven","Morning baking","brewer","oven",-12,-7,true],["mend","Basket repair","gatherer","weave",-5,10,false]],
 "lebellia":[["scribe","Public records","owl_archivist","books",-39,-21,true],["glass","Glazier's bench","tinker","glass",39,-21,true],["courier","Courier parcels","merchant","parcels",-39,25,false]],
 "cloudgrove":[["sail","Sail repair","owl_wayfinder","sail",-32,0,true],["survey","Wind survey","owl_archivist","survey",31,-2,true],["quay","Quay provisions","gatherer","parcels",75,1,false]],
 "willowmere":[["reed","Reed weaving","turtle_orra_work","weave",-5,1,true],["shell","Shell polishing","turtle_hesh_work","shell",5,1,true],["tea","Marsh tea","turtle_talla","tea",-17,-11,false]],
 "underroot":[["wick","Wick trimming","npc_underroot_orrin","lantern",-6,-8,true],["cap","Glowcap tending","gatherer","fungi",6,-8,true],["map","Survey copies","npc_underroot_vale","books",-15,7,false]]
}
const COLORS={
 "chimecross":["79553e","b58d54","91b86a","f3ce83","e2b393"],
 "lebellia":["644c54","c5a16b","467d83","f1dfb7","b8799c"],
 "cloudgrove":["536e92","c6ad76","9ccbd8","f4e7c9","b6a6e6"],
 "willowmere":["705542","b89c68","6b9c83","f5d99a","b79fbf"],
 "underroot":["52413d","b98b57","73a99a","f0cb87","85cdd2"]
}
var viewer:Node3D
var options:Node
var sprites:Array[Sprite3D]=[]
var frames:Array=[]
var ornaments:Array[Node3D]=[]
var origins:Array[Vector3]=[]
var mats:Array[StandardMaterial3D]=[]
const REUSED=["books","glass","parcels","survey","tea"]
const Tools={"books":"quill","parcels":"quill","survey":"quill","seed":"shuttle","weave":"shuttle","sail":"shuttle","glass":"hammer","shell":"hammer","lantern":"hammer"}
var work_tools:Array[Node3D]=[]
var tool_workers:Array[Sprite3D]=[]
var tool_origins:Array[Vector3]=[]
var region:=""
var lite_mode:=false
var clock:=0.0
var accumulator:=0.0
static func attach(parent:Node3D,id:String,lite:bool,player:Node3D=null,hud:Node=null)->Node3D:
	if not SCENES.has(id):return null
	var existing:=parent.get_node_or_null("TownDailyLife_"+id) as Node3D
	if existing!=null:return existing
	var n=load("res://scripts/town_daily_life.gd").new()
	n.name="TownDailyLife_"+id
	n.region=id
	n.position=CENTRES[id]
	n.lite_mode=lite
	n.viewer=player
	n.options=hud
	parent.add_child(n)
	n.build()
	n.set_process(is_instance_valid(player))
	return n
func box(parent:Node3D,at:Vector3,size:Vector3,m:int)->MeshInstance3D:
	var n:=P.box(parent,at,size,mats[m])
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n
func cyl(parent:Node3D,at:Vector3,top:float,bottom:float,height:float,m:int)->MeshInstance3D:
	var n:=P.cylinder(parent,at,top,bottom,height,mats[m],7)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n
func table(parent:Node3D)->void:
	for x in [-.32,.32]:box(parent,Vector3(x,.22,0),Vector3(.12,.44,.42),0)
	box(parent,Vector3(0,.48,0),Vector3(.84,.12,.52),1)
func display(parent:Node3D,style:String)->void:
	match style:
		"oven":
			cyl(parent,Vector3(0,.25,0),.34,.42,.50,0)
			cyl(parent,Vector3(0,.54,0),.12,.35,.24,1)
			box(parent,Vector3(0,.25,.37),Vector3(.35,.24,.05),3)
		"lantern":
			table(parent)
			cyl(parent,Vector3(0,.69,0),.14,.20,.30,2)
			cyl(parent,Vector3(0,.87,0),.06,.23,.13,3)
			box(parent,Vector3(-.28,.58,0),Vector3(.13,.1,.28),1)
		"sail":
			box(parent,Vector3(0,.1,0),Vector3(.76,.2,.54),0)
			for x in [-.31,.31]:cyl(parent,Vector3(x,.55,0),.035,.05,.9,1)
			var sail:=box(parent,Vector3(0,.67,0),Vector3(.57,.44,.045),2)
			sail.rotation.z=.13
			ornaments.append(sail);origins.append(sail.position)
		"survey":
			cyl(parent,Vector3(0,.29,0),.05,.23,.58,0)
			var vane:=box(parent,Vector3(0,.69,0),Vector3(.66,.08,.16),3)
			ornaments.append(vane);origins.append(vane.position)
			cyl(parent,Vector3(0,.72,0),.11,.11,.14,2)
		"fungi":
			box(parent,Vector3(0,.08,0),Vector3(.84,.16,.54),0)
			for x in [-.26,0,.26]:
				cyl(parent,Vector3(x,.29,0),.04,.07,.28,1)
				cyl(parent,Vector3(x,.46,0),.04,.17,.13,4)
		_:
			table(parent)
			match style:
				"seed":
					for x in [-.26,0,.26]:
						cyl(parent,Vector3(x,.63,0),.12,.09,.18,1)
						cyl(parent,Vector3(x,.75,0),.07,.10,.09,2)
				"weave":
					for x in [-.32,.32]:cyl(parent,Vector3(x,.78,0),.03,.04,.52,0)
					for x in [-.23,-.11,.01,.13,.25]:box(parent,Vector3(x,.83,0),Vector3(.045,.29,.04),2)
					box(parent,Vector3(0,.99,0),Vector3(.7,.05,.09),1)
				"books":
					for x in [-.25,.02,.26]:box(parent,Vector3(x,.59,0),Vector3(.18,.10,.32),4 if x<0 else 2)
					box(parent,Vector3(.02,.66,0),Vector3(.15,.025,.28),3)
				"glass":
					for x in [-.25,0,.25]:
						var bottle:=cyl(parent,Vector3(x,.69,0),.04,.11,.30,2)
						bottle.rotation.z=x*.25
				"parcels":
					for x in [-.23,.22]:
						box(parent,Vector3(x,.66,0),Vector3(.29,.25,.32),1)
						box(parent,Vector3(x,.80,0),Vector3(.06,.025,.34),3)
				"shell":
					for x in [-.24,0,.24]:
						cyl(parent,Vector3(x,.60,0),.08,.12,.12,3)
						cyl(parent,Vector3(x,.72,0),.025,.13,.15,4)
				"tea":
					for x in [-.25,.25]:cyl(parent,Vector3(x,.64,0),.10,.075,.18,3)
					cyl(parent,Vector3(0,.7,0),.12,.17,.30,2)
func authored_display(stand:Node3D,style:String)->void:
	var shared:bool=style in REUSED
	var item:=preload("res://scripts/lebellia_environment.gd").prop(stand,("ward_" if shared else "station_")+style,Vector3.ZERO,.72,0.0,"capital_environment" if shared else "civic_work")
	if item==null:
		display(stand,style)
		return
	item.remove_meta("capital_environment_id")
	item.set_meta("civic_work_model",style)
func work_tool(stand:Node3D,style:String,actor:Sprite3D)->void:
	if not Tools.has(style):return
	var item:=preload("res://scripts/lebellia_environment.gd").prop(stand,"tool_"+str(Tools[style]),Vector3(.28,.47,.16),.9,0.0,"civic_work")
	if item==null:return
	item.remove_meta("capital_environment_id")
	item.set_meta("civic_work_tool",style)
	work_tools.append(item);tool_workers.append(actor);tool_origins.append(item.position)
func build()->void:
	for i in COLORS[region].size():mats.append(P.material(Color(COLORS[region][i]),.13 if i==3 else 0.0))
	for row in SCENES[region]:
		var scene:=Node3D.new()
		scene.name="Work_"+str(row[0])
		scene.position=Vector3(row[4],0,row[5])
		add_child(scene)
		var stand:=Node3D.new()
		stand.name="WorkDisplay"
		stand.position=Vector3(-.42,0,0)
		scene.add_child(stand)
		authored_display(stand,row[3])
		if not lite_mode:
			cyl(stand,Vector3(.37,.12,.38),.16,.13,.24,0)
			cyl(stand,Vector3(.37,.26,.38),.10,.13,.05,2)
		if lite_mode and not row[6]:continue
		var sheet:=load("res://art/heroes/"+str(row[2])+".png") as Texture2D
		if sheet==null:continue
		var cell:=int(sheet.get_height()/8)
		var actor:=Sprite3D.new()
		actor.name="Worker"
		actor.position=Vector3(.55,0,0)
		actor.pixel_size=.025*80.0/cell
		actor.offset=Vector2(0,cell*(.5-9.0/80.0))
		actor.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		actor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var poses:Array[AtlasTexture]=[]
		for j in 4:
			var f:=AtlasTexture.new()
			f.atlas=sheet
			f.region=Rect2(j*cell,0,cell,cell)
			poses.append(f)
		actor.texture=poses[0]
		scene.add_child(actor)
		if region=="lebellia":preload("res://scripts/capital_species_3d.gd").attach(actor,"roam_"+str(row[2]))
		actor.set_meta("civic_sheet",str(row[2]))
		scene.set_meta("civic_sound_style",str(row[3]))
		scene.add_to_group("civic_sound_source")
		poses[0]=actor.texture
		sprites.append(actor);frames.append(poses)
		work_tool(stand,str(row[3]),actor)
		var label:=Label3D.new()
		label.text=row[1]
		label.font_size=26
		label.pixel_size=.005
		label.position=Vector3(.2,1.78,0)
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.visibility_range_end=5.0
		scene.add_child(label)
func tick(seconds:float,reduced:bool)->void:
	for i in sprites.size():
		var n:=sprites[i]
		if not reduced and is_instance_valid(viewer) and n.global_position.distance_squared_to(viewer.global_position)>225.0:continue
		if reduced:
			n.texture=frames[i][0];n.set_meta("civic_activity",0)
		else:
			CivicPose.apply(n,str(n.get_meta("civic_sheet")),CivicPose.work(seconds,i,6))

	for i in work_tools.size():
		var item:=work_tools[i]
		var worker:=tool_workers[i]
		var working:bool=not reduced and int(worker.get_meta("civic_activity",0))==1
		if working and is_instance_valid(viewer) and worker.global_position.distance_squared_to(viewer.global_position)>225.0:continue
		var pulse:=sin(seconds*5.0+i)
		item.position=tool_origins[i]+(Vector3(.025*pulse,.018*absf(pulse),0) if working else Vector3.ZERO)
		item.rotation.z=.17*pulse if working else 0.0
	for i in ornaments.size():
		var n:=ornaments[i]
		n.position=origins[i]+Vector3(0,0 if reduced else .035*sin(seconds*.8+i),0)
func _process(delta:float)->void:
	clock+=delta
	accumulator+=delta
	if accumulator<.20:return
	accumulator=0
	tick(clock,is_instance_valid(options) and bool(options.get("access_motion")))
