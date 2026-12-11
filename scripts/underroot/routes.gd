extends RefCounted
## QA coordinate allocation. Not a shared-world region contract.
const Landing=preload("res://scripts/underroot/landing.gd")
const Refuge=preload("res://scripts/underroot/refuge.gd")
const Life=preload("res://scripts/underroot/refuge_life.gd")
const Props=preload("res://scripts/underroot/props.gd")
const Hushbell=preload("res://scripts/underroot/hushbell.gd")
const IDS:=["underroot_landing","underroot_refuge","underroot_hushbell"]
const CENTERS:={"underroot_landing":Vector3(650,0,300),"underroot_refuge":Vector3(750,0,300),"underroot_hushbell":Vector3(850,0,300)}
const NAMES:={"underroot_landing":"Lower Survey Landing","underroot_refuge":"Rootside Refuge","underroot_hushbell":Hushbell.NAME}
const RETURN:=Vector3(3,0,8.5)
static func enabled()->bool:
	return not OS.has_feature("web") and "--qa-underroot-charter" in OS.get_cmdline_user_args() and "--qa-underroot-routes" in OS.get_cmdline_user_args()
static func at(pos:Vector3)->String:
	if not pos.is_finite():return ""
	for id in IDS:
		var delta:Vector3=pos-CENTERS[id]
		if absf(delta.x)<=21.0 and absf(delta.z)<=14.0:return id
	return ""
static func gate(id:String,east:bool)->Vector3:
	return CENTERS[id]+Vector3(16 if east else -16,0,0)
static func next_at(pos:Vector3)->String:
	var id:=at(pos)
	if id=="":return ""
	var index:=IDS.find(id)
	if pos.distance_to(gate(id,false))<=1.8:
		return "lebellia" if index==0 else IDS[index-1]
	if index<IDS.size()-1 and pos.distance_to(gate(id,true))<=1.8:return IDS[index+1]
	return ""
static func marker(root:Node3D,x:float,label_text:String)->void:
	var label:=Label3D.new()
	label.text=label_text
	label.position=Vector3(x,2.1,0)
	label.font_size=36
	label.pixel_size=.009
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(label)
	Props.box(root,Vector3(x,.09,0),Vector3(2.8,.04,3.8),Props.material(Color("#d4bb7c"),.25))
static func build(id:String,lite:bool)->Node3D:
	if id not in IDS:return null
	var index:=IDS.find(id)
	var node:Node3D
	match index:
		0:node=Landing.build(lite)
		1:
			node=Refuge.build(lite)
			Life.decorate(node,0)
		2:node=Hushbell.build(lite)
	node.position=CENTERS[id]
	marker(node,-16.0,"Return to Lebellia" if index==0 else "To "+NAMES[IDS[index-1]])
	if index<IDS.size()-1:marker(node,16.0,"To "+NAMES[IDS[index+1]])
	return node
