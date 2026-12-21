extends RefCounted
## QA coordinates only; reciprocal explicit port graph, not shared-world authority.
const Landing=preload("res://scripts/underroot/landing.gd")
const Refuge=preload("res://scripts/underroot/refuge.gd")
const Life=preload("res://scripts/underroot/refuge_life.gd")
const Props=preload("res://scripts/underroot/props.gd")
const Hushbell=preload("res://scripts/underroot/hushbell.gd")
const Deep=preload("res://scripts/underroot/deep_regions.gd")
const Vault=preload("res://scripts/underroot/vault_region.gd")
const IDS:=["underroot_landing","underroot_refuge","underroot_hushbell","underroot_accord","underroot_lumenwater","underroot_archive","underroot_annex","underroot_vault"]
const CENTERS:={"underroot_landing":Vector3(650,0,300),"underroot_refuge":Vector3(750,0,300),"underroot_hushbell":Vector3(850,0,300),"underroot_accord":Vector3(950,0,300),"underroot_lumenwater":Vector3(750,0,400),"underroot_archive":Vector3(950,0,400),"underroot_annex":Vector3(1050,0,400),"underroot_vault":Vector3(1150,0,400)}
const NAMES:={"underroot_landing":"Lower Survey Landing","underroot_refuge":"Rootside Refuge","underroot_hushbell":Hushbell.NAME,"underroot_accord":"Silt Accord","underroot_lumenwater":"Lumenwater Trail","underroot_archive":"Brass Archive","underroot_annex":"Mnemonic Annex","underroot_vault":"Lantern Vault"}
const PORTS:={"west":Vector3(-16,0,0),"east":Vector3(16,0,0),"north":Vector3(0,0,-10),"south":Vector3(0,0,10),"trade":Vector3(-7,0,9)}
const LINKS:={"underroot_landing":{"west":"lebellia","east":"underroot_refuge"},"underroot_refuge":{"west":"underroot_landing","east":"underroot_hushbell","south":"underroot_lumenwater"},"underroot_hushbell":{"west":"underroot_refuge","east":"underroot_accord"},"underroot_accord":{"west":"underroot_hushbell","east":"underroot_archive","trade":"lebellia_trade"},"underroot_lumenwater":{"north":"underroot_refuge","east":"underroot_archive"},"underroot_archive":{"west":"underroot_lumenwater","north":"underroot_accord","east":"underroot_annex"},"underroot_annex":{"west":"underroot_archive","east":"underroot_vault"},"underroot_vault":{"west":"underroot_annex"}}
const RETURN:=Vector3(3,0,8.5)
const TRADE_GATE:=Vector3(401,0,18)
static func enabled()->bool:
	return preload("res://scripts/underroot/campaign_policy.gd").routes_enabled()
static func at(pos:Vector3)->String:
	if not pos.is_finite():return ""
	for id in IDS:
		var delta:Vector3=pos-CENTERS[id]
		if absf(delta.x)<=21.0 and absf(delta.z)<=14.0:return id
	return ""
static func gate(id:String,east:bool)->Vector3:
	return port(id,"east" if east else "west")
static func port(id:String,side:String)->Vector3:
	if not CENTERS.has(id) or not PORTS.has(side):return Vector3.INF
	return CENTERS[id]+PORTS[side]
static func next_at(pos:Vector3)->String:
	var id:=at(pos)
	if id=="":return ""
	for side in LINKS[id]:
		if pos.distance_to(port(id,side))<=1.8:return LINKS[id][side]
	return ""
static func arrival(target:String,source:String)->Vector3:
	if not LINKS.has(target):return Vector3.INF
	if source=="":source="lebellia"
	for side in LINKS[target]:
		if LINKS[target][side]==source:return port(target,side)
	return Vector3.INF
## Return the next internal gate in a shortest-hop path, never an external or locked edge.
static func hop(source:String,target:String,awake:bool,vault_ready:bool=true)->String:
	if not source in IDS or not target in IDS or source==target:return ""
	if not awake and (source in ["underroot_annex","underroot_vault"] or target in ["underroot_annex","underroot_vault"]):return ""
	if not vault_ready and (source=="underroot_vault" or target=="underroot_vault"):return ""
	var queue:Array=[source]
	var first:Dictionary={source:""}
	while not queue.is_empty():
		var here:String=queue.pop_front()
		for other in LINKS[here].values():
			if not other in IDS or first.has(other) or (other in ["underroot_annex","underroot_vault"] and not awake) or (other=="underroot_vault" and not vault_ready):continue
			first[other]=other if here==source else first[here]
			if other==target:return first[other]
			queue.append(other)
	return ""
static func marker(root:Node3D,at:Vector3,label_text:String)->void:
	var label:=Label3D.new()
	label.text=label_text
	label.position=at+Vector3.UP*2.1
	label.font_size=36
	label.pixel_size=.009
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(label)
	Props.box(root,at+Vector3.UP*.09,Vector3(2.8,.04,3.8),Props.material(Color("#d4bb7c"),.25))
static func build(id:String,lite:bool)->Node3D:
	if id not in IDS:return null
	var node:Node3D
	match id:
		"underroot_landing":node=Landing.build(lite)
		"underroot_refuge":
			node=Refuge.build(lite)
			Life.decorate(node,0,lite)
		"underroot_hushbell":node=Hushbell.build(lite)
		"underroot_vault":node=Vault.build(lite)
		_:node=Deep.build(id,lite)
	preload("res://scripts/underroot/regional_art.gd").dress(node,id,lite)
	preload("res://scripts/underroot/story_kit_props.gd").dress_underroot(node,id,lite)
	node.position=CENTERS[id]
	for side in LINKS[id]:
		var target:String=LINKS[id][side]
		marker(node,PORTS[side],"Return to Lebellia" if target=="lebellia" else "Old trade stair" if target=="lebellia_trade" else "To "+NAMES[target])
	# Prim join: region_stream's StaticBatch.merge(group) only sees the
	# preview node itself, so nested Props prims (range-0, shadow-on)
	# never joined or culled. Range them like the story/regional GLBs
	# already ship (58+6), then proximity-cluster join + ground-hugging
	# shadow sweep. Scripted life/fauna and meta holders (residents,
	# story kits) are untouched; >=14m floor/wall slabs stay unculled.
	_range_prims(node,Vector3.ONE)
	var batch=preload("res://scripts/static_batch.gd")
	batch.join_kit_landmarks(node,0,true,58.0,6.0)
	batch.shadow_off_ground_hugging(node)
	return node
static func _range_prims(node:Node,holder_scale:Vector3)->void:
	for child in node.get_children():
		if child.get_script()!=null or not child.get_meta_list().is_empty():continue
		if child is MeshInstance3D:
			var piece:=child as MeshInstance3D
			var mesh:=piece.mesh as PrimitiveMesh
			if mesh==null or piece.get_child_count()>0 or not piece.visible:continue
			if not str(piece.name).begins_with("@") or not piece.get_groups().is_empty():continue
			if piece.visibility_range_end>0.0:continue
			var diag:=(mesh.get_aabb().size*holder_scale*piece.scale.abs()).length()
			if diag>=14.0:continue
			piece.visibility_range_end=58.0
			piece.visibility_range_end_margin=6.0
		elif child is Node3D:
			_range_prims(child,holder_scale*(child as Node3D).scale.abs())
