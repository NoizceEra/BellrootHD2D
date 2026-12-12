extends RefCounted
## Provisional residents; no new lore claims or item transactions.
const Props=preload("res://scripts/underroot/props.gd")
const PEOPLE:={
	"rest_hall":{"name":"Keeper Fen","role":"Rest Hall steward","day":Vector3(-10,0,-3.3),"night":Vector3(-8,0,-3.3),"speech":"Rest here awhile. The lower roads can wait."},
	"provisions":{"name":"Tiller Moss","role":"Provisioner","day":Vector3(0,0,-3.3),"night":Vector3(2,0,-3.3),"speech":"Keep a lamp close, and listen for the running water."},
	"archive":{"name":"Reader Vale","role":"Survey archivist","day":Vector3(10,0,-3.3),"night":Vector3(8,0,-3.3),"speech":"Different surveyors remember different routes. Record what you find, not what you assume."},
	"warden":{"name":"Pip Reedstep","role":"Path warden","day":Vector3(-12,0,4.8),"night":Vector3(-9,0,4.8),"speech":"Follow the lanterns to the next gate. If the road is quiet, listen for the stream."},
	"gardener":{"name":"Jun Mossthread","role":"Glowcap gardener","day":Vector3(9,0,4.8),"night":Vector3(12,0,4.8),"speech":"These caps prefer damp roots. I leave the smaller ones for the next traveller."}
}
static func position_for(id:String,shift:int)->Vector3:
	return PEOPLE[id].night if shift==1 else PEOPLE[id].day
const CLOTHES:={"rest_hall":{"top":"rootside-hearth-apron"},"provisions":{"top":"survey-lantern-coat","feet":"survey-step-boots"},"archive":{"top":"rootside-archive-robe"},"warden":{"top":"survey-lantern-coat","feet":"survey-step-boots"},"gardener":{"top":"rootside-hearth-apron"}}
static func decorate(parent:Node3D,shift:int)->void:
	for id in PEOPLE:
		var p:Dictionary=PEOPLE[id]
		var n:=Node3D.new()
		n.name="Resident_"+id
		parent.add_child(n)
		n.position=position_for(id,shift)
		Props.cylinder(n,Vector3(0,.43,0),.32,.45,.68,Props.material(Color("#5c8262")),8)
		var head:=SphereMesh.new()
		head.radius=.33
		head.height=.53
		Props.mesh(n,head,Vector3(0,.97,0),Props.material(Color("#a0b77b")))
		for side in [-1,1]:
			Props.box(n,Vector3(side*.18,1.13,.19),Vector3(.12,.12,.09),Props.material(Color("#233c39")))
		if "--qa-underroot-routes" in OS.get_cmdline_user_args() and not OS.has_feature("web"):
			for child in n.get_children():child.queue_free()
			var look=preload("res://scripts/look.gd")
			var image:=look.compose_regional("look:robe0.none.staff0",0,0,CLOTHES[id])
			var sprite:=Sprite3D.new()
			sprite.name="RegionalGarment"
			sprite.texture=ImageTexture.create_from_image(image)
			sprite.pixel_size=.025
			sprite.position.y=1.0
			sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
			sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
			n.add_child(sprite)
		var label:=Label3D.new()
		label.text=p.name
		label.font_size=32
		label.pixel_size=.009
		label.position=Vector3(0,1.65,0)
		label.visibility_range_end=12.0
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		n.add_child(label)
static func update_shift(parent:Node3D,shift:int)->void:
	for id in PEOPLE:
		var nodes:=parent.find_children("Resident_"+id,"Node3D",true,false)
		if not nodes.is_empty():nodes[0].position=position_for(id,shift)
static func nearby(at:Vector3,shift:int)->String:
	if not at.is_finite():return ""
	for id in PEOPLE:
		if at.distance_to(position_for(id,shift)+Vector3.UP*.65)<=2.0:return id
	return ""
static func dialogue(id:String)->String:
	if not PEOPLE.has(id):return ""
	var p:Dictionary=PEOPLE[id]
	return p.name+" — "+p.role+": "+p.speech
