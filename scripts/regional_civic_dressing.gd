extends RefCounted
## Original civic prop geometry. No colliders, loot, route changes or live lights.
## Batches belong to the streamed region root and disappear on eviction.
const CENTRES := {"lebellia":Vector3(420,0,0),"willowmere":Vector3(-100,0,-75),"cloudgrove":Vector3(30,0,-170),"underroot":Vector3.ZERO}
# Authored pocket centres, off primary streets and gates. Willowmere beds are
# inside the two existing fenced ponds; the others are low, visual-only props.
const POCKETS := {
 "lebellia":[[-17,-19],[17,-19],[-17,19],[17,19],[-38,-18],[38,-18],[-38,18],[38,18],[-18,-56],[18,-56],[-18,56],[18,56],[-68,-8],[68,-8],[-68,8],[68,8]],
 "willowmere":[[-14,9],[-10,9],[-14,12],[-10,12],[14,9],[10,9],[14,12],[10,12],[-18,-1],[18,-1],[-18,16],[18,16]],
 "cloudgrove":[[-10,-1],[10,-1],[-7,-26],[7,-26],[-33,2],[-23,2],[22,2],[34,2],[-54,-8],[-46,1],[45,-8],[55,1],[67,-8],[77,1],[91,5],[107,5]],
 "underroot":[[-18,10],[-13,11.7],[-8,11.7],[-3,11.7],[3,11.7],[8,11.7],[13,11.7],[18,10],[-18,-9],[18,-9]]
}
const PALETTES := {
 "lebellia":["65494b","d0aa60","387e79","f4dbc4","a85578","8eb464"],
 "willowmere":["73553a","dbb773","327e76","f2e5a5","d0a5c7","6eab61"],
 "cloudgrove":["526c91","e8c16d","8fcbd9","f2e8d9","a995df","8ab9ad"],
 "underroot":["514139","b28b51","497f79","f0c981","84cfc1","72947a"]
}
static func _add(groups:Dictionary,kind:String,col:int,at:Vector3,size:Vector3,yaw:float=0.0)->void:
	var key:=kind+":"+str(col)
	if not groups.has(key):groups[key]=[]
	var transform:=Transform3D(Basis(Vector3.UP,yaw).scaled(size),at)
	groups[key].append(transform)

static func _shape(kind:String)->Mesh:
	match kind:
		"pot":
			var m:=CylinderMesh.new()
			m.top_radius=.48
			m.bottom_radius=.32
			m.height=1.0
			m.radial_segments=8
			m.rings=0
			return m
		"cap":
			var m:=CylinderMesh.new()
			m.top_radius=.08
			m.bottom_radius=.5
			m.height=1.0
			m.radial_segments=7
			m.rings=0
			return m
		"leaf":
			var m:=SphereMesh.new()
			m.radius=.5
			m.height=1.0
			m.radial_segments=6
			m.rings=3
			return m
		_:
			var m:=BoxMesh.new()
			m.size=Vector3.ONE
			return m

static func _pocket(groups:Dictionary,region:String,p:Vector3,i:int,lite:bool)->void:
	# Distinct pocket scenes, not a repeated planter at every coordinate.
	# All displays are scenery: the existing inventory/harvesting ledger is untouched.
	if region=="lebellia" and i%4==1:
		# Market-scale provision table with timber legs, woven baskets and produce.
		for side in [-1.0,1.0]:
			_add(groups,"box",0,p+Vector3(side*.31,.23,0),Vector3(.13,.46,.46))
		_add(groups,"box",1,p+Vector3(0,.50,0),Vector3(.90,.11,.61))
		for j in (2 if lite else 3):
			var dx:float=(float(j)-1.0)*.27
			_add(groups,"pot",2,p+Vector3(dx,.66,0),Vector3(.23,.22,.23))
			_add(groups,"leaf",5,p+Vector3(dx,.81,0),Vector3(.16,.13,.16))
		return
	if region=="lebellia" and i%4==3:
		# A low civic marker with an inset gilded seal and a mosaic base.
		_add(groups,"pot",0,p+Vector3(0,.14,0),Vector3(.94,.28,.94))
		_add(groups,"box",2,p+Vector3(0,.43,0),Vector3(.56,.42,.18))
		_add(groups,"box",1,p+Vector3(0,.68,0),Vector3(.64,.10,.24))
		_add(groups,"leaf",4,p+Vector3(0,.45,.12),Vector3(.22,.21,.06))
		return
	if region=="cloudgrove" and i%4==1:
		# Moored expedition supplies: nested crate and a tightly folded sail.
		_add(groups,"box",0,p+Vector3(0,.19,0),Vector3(.72,.38,.57),.10)
		_add(groups,"box",1,p+Vector3(0,.40,0),Vector3(.77,.06,.60),.10)
		_add(groups,"leaf",4,p+Vector3(-.12,.49,0),Vector3(.49,.15,.30),.4)
		_add(groups,"pot",2,p+Vector3(.38,.14,.15),Vector3(.27,.28,.27))
		return
	if region=="underroot" and i%3==1:
		# Survey cache: low mineral specimen rack, not harvestable resources.
		_add(groups,"box",0,p+Vector3(0,.17,0),Vector3(.83,.34,.60))
		_add(groups,"box",1,p+Vector3(0,.36,0),Vector3(.87,.065,.62))
		for j in (2 if lite else 4):
			var dx:float=(float(j)-1.5)*.17
			_add(groups,"cap",4,p+Vector3(dx,.52,.04),Vector3(.19,.28,.18),.3*float(j))
		_add(groups,"leaf",3,p+Vector3(.36,.43,-.18),Vector3(.13,.13,.13))
		return
	# Low decorative group; no collision or interaction.
	match region:
		"lebellia":
			# Gilded mosaic medallion, ceremonial urn, flowers and banner stand.
			_add(groups,"pot",0,p+Vector3(0,.16,0),Vector3(.86,.32,.86))
			_add(groups,"pot",1,p+Vector3(0,.37,0),Vector3(.68,.15,.68))
			_add(groups,"pot",2,p+Vector3(0,.53,0),Vector3(.48,.20,.48))
			_add(groups,"leaf",5,p+Vector3(0,.78,0),Vector3(.48,.42,.48))
			for j in (2 if lite else 5):
				var a:=float(j)*TAU/5.0
				_add(groups,"leaf",4,p+Vector3(cos(a)*.19,.94,sin(a)*.19),Vector3(.17,.16,.17))
			if not lite:
				for j in 4:
					var a:=float(j)*TAU/4.0
					_add(groups,"box",1,p+Vector3(cos(a)*.60,.075,sin(a)*.60),Vector3(.17,.04,.17),a)
		"willowmere":
			# Floating lily gardens, reed seed-heads and small woven baskets.
			var pond:bool=absf(p.x)<17 and p.z>6 and p.z<14
			if pond:
				_add(groups,"leaf",5,p+Vector3(0,.16,0),Vector3(.76,.12,.64))
				for j in (2 if lite else 4):
					var a:=float(j)*TAU/4.0
					_add(groups,"leaf",4,p+Vector3(cos(a)*.14,.26,sin(a)*.14),Vector3(.26,.16,.20))
				_add(groups,"leaf",3,p+Vector3(0,.31,0),Vector3(.15,.11,.15))
			else:
				_add(groups,"pot",0,p+Vector3(0,.20,0),Vector3(.65,.40,.65))
				_add(groups,"pot",1,p+Vector3(0,.43,0),Vector3(.70,.08,.70))
				for j in (2 if lite else 4):
					var dx:float=(float(j)-1.5)*.16
					_add(groups,"box",5,p+Vector3(dx,.70,0),Vector3(.035,.60,.035))
					_add(groups,"leaf",3,p+Vector3(dx,1.0,0),Vector3(.09,.21,.09))
		"cloudgrove":
			# Windflower pedestals, paired fins and mooring-weight details.
			_add(groups,"pot",0,p+Vector3(0,.15,0),Vector3(.75,.30,.75))
			_add(groups,"pot",1,p+Vector3(0,.35,0),Vector3(.57,.10,.57))
			_add(groups,"cap",2,p+Vector3(0,.57,0),Vector3(.45,.36,.45))
			for j in (2 if lite else 4):
				var a:=float(j)*TAU/4.0
				_add(groups,"leaf",4,p+Vector3(cos(a)*.24,.62,sin(a)*.24),Vector3(.32,.14,.15),a)
			_add(groups,"leaf",3,p+Vector3(0,.77,0),Vector3(.19,.16,.19))
			if not lite:
				_add(groups,"box",1,p+Vector3(.55,.14,.12),Vector3(.27,.20,.25),.3)
		"underroot":
			# Mineral crates, luminous mushroom beds and survey-lamp stones.
			_add(groups,"box",0,p+Vector3(0,.12,0),Vector3(.86,.24,.70))
			_add(groups,"box",1,p+Vector3(0,.26,0),Vector3(.87,.055,.70))
			for j in (2 if lite else 4):
				var dx:float=(float(j)-1.5)*.18
				var height:float=.24+float((i+j)%3)*.08
				_add(groups,"box",2,p+Vector3(dx,.29+height*.5,0),Vector3(.075,height,.075),.25)
				_add(groups,"cap",4,p+Vector3(dx,.31+height,0),Vector3(.24,.17,.23))
			_add(groups,"leaf",3,p+Vector3(.42,.23,.30),Vector3(.18,.15,.18))

## Return the exact authored data consumed by the mesh batching pass.
static func transforms(region:String,lite:bool=false)->Dictionary:
	var groups:Dictionary={}
	var points:Array=POCKETS.get(region,[])
	for i in points.size():
		var a:Array=points[i]
		_pocket(groups,region,Vector3(float(a[0]),0,float(a[1])),i,lite)
	return groups

static func decorate(parent:Node3D,region:String,lite:bool=false)->Node3D:
	if parent==null or not POCKETS.has(region):return null
	var name_id:="RegionalCivicDressing_"+region
	var existing:=parent.get_node_or_null(name_id) as Node3D
	if existing!=null:return existing
	var root:=Node3D.new()
	root.name=name_id
	root.position=CENTRES[region]
	parent.add_child(root)
	var groups:=transforms(region,lite)
	var points:Array=POCKETS[region]
	var total:=0
	for key in groups:
		var bits:PackedStringArray=key.split(":")
		var shape:=_shape(bits[0])
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color(PALETTES[region][int(bits[1])])
		mat.roughness=.85
		if region=="underroot" and int(bits[1]) in [3,4]:
			mat.emission_enabled=true
			mat.emission=mat.albedo_color
			mat.emission_energy_multiplier=.55
		# Draw-call ratchet (placement 2026-12-19): batches sat on the region
		# centre with no range cull and drew from anywhere. Recentring each
		# batch on its own centroid + 58 m/spread cull (patch convention)
		# keeps instance world transforms identical.
		var centre:=Vector3.ZERO
		for t in groups[key]:centre+=t.origin
		centre/=maxf(1.0,float(groups[key].size()))
		var spread:=0.0
		for t in groups[key]:spread=maxf(spread,Vector2(t.origin.x-centre.x,t.origin.z-centre.z).length())
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=shape
		mm.instance_count=groups[key].size()
		for i in mm.instance_count:
			var t:Transform3D=groups[key][i]
			t.origin-=centre
			mm.set_instance_transform(i,t)
		var inst:=MultiMeshInstance3D.new()
		inst.name="Batch_"+key.replace(":","_")
		inst.position=centre
		inst.multimesh=mm
		inst.material_override=mat
		inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		inst.visibility_range_end=58.0+ceilf(spread)
		inst.visibility_range_end_margin=6.0
		root.add_child(inst)
		total+=mm.instance_count
	root.set_meta("pockets",points.size())
	root.set_meta("instances",total)
	root.set_meta("visual_only",true)
	return root
