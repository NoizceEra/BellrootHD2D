extends RefCounted
const S=preload("res://scripts/underroot/exterior_services.gd")
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/underroot/hushbell.gd")
static func build(n:Node3D,id:String,lite:bool)->void:
	var wood:=P.material(Color("#725039"))
	var trim:=P.material(Color("#dbb878"))
	var stone:=P.material(Color("#8b8c80"))
	for site in S.spec(id).sites:
		var at:=S.local(site)
		var marker:=Node3D.new()
		marker.name="Commission_"+site.id
		marker.position=at
		n.add_child(marker)
		P.cylinder(marker,Vector3(0,.09,0),.62,.75,.18,stone,8)
		P.box(marker,Vector3(0,.65,.5),Vector3(.16,1.3,.16),wood)
		P.box(marker,Vector3(0,1.15,.5),Vector3(1.12,.5,.15),trim)
		if site.id==S.spec(id).sites[0].id:
			P.box(marker,Vector3(1.05,.35,.8),Vector3(.65,.7,.65),wood)
			if not lite:P.cylinder(marker,Vector3(-1,.4,.8),.32,.38,.8,wood)
		H.label(marker,Vector3(0,1.95,0),site.name)

	# Distinct, visible provision counter; nonblocking structure with clear approach.
	var shop:Dictionary=S.spec(id).shop
	var counter:=Node3D.new()
	counter.name="ProvisionCounter"
	counter.position=S.local(shop)
	n.add_child(counter)
	var themes:Dictionary={"great_plains_frontier":"frontier","great_plains_windgrass":"windgrass","briarwood_commons":"briarwood","highwind_ridge":"highwind"}
	var prop:=preload("res://scripts/lebellia_environment.gd").prop(counter,"counter_"+str(themes[id]),Vector3(0,0,-1.8),1.0,0.0,"outer_environment")
	if prop!=null:
		prop.remove_meta("capital_environment_id")
		prop.set_meta("outer_heritage_id",id)
	# Inline sprite avoids dependency cycles with the region builders.
	var vendor:=Sprite3D.new()
	vendor.position=Vector3(0,1,-.2)
	vendor.texture=preload("res://scripts/hero.gd").sheet_frame(shop.sheet,0,0)
	vendor.pixel_size=.0125
	vendor.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	vendor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	counter.add_child(vendor)
	H.label(counter,Vector3(0,2.65,0),shop.name)
