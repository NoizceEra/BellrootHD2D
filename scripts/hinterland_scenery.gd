extends RefCounted
const D=preload("res://scripts/hinterland_data.gd")
const P=preload("res://scripts/underroot/props.gd")
const StaticBatch=preload("res://scripts/static_batch.gd")
static func home(world:Node,lite:bool)->void:
	for row in D.HOME:
		var r:Rect2=row[1]
		var c:=r.get_center()
		world._box(Vector3(c.x,-.5,c.y),Vector3(r.size.x,1,r.size.y),P.material(Color(row[2])))
	# Exterior perimeter only; two mainland openings and open inter-district edges.
	for z in [-22.0,22.0]:
		world._collider(Vector3(-54,1,z),Vector3(60,2,.5))
	world._collider(Vector3(-84,1,0),Vector3(.5,2,44))
	districts(world,"chimecross",Vector3.ZERO,lite)

static func districts(world:Node,id:String,offset:Vector3,lite:bool,include_sites:bool=true)->Node3D:
	var group:=Node3D.new()
	group.name="Hinterlands_"+id
	world.add_child(group)
	var rows:Array=D.HOME if id=="chimecross" else D.SKY if id=="cloudgrove" else D.FEN
	for i in rows.size():
		var row:Array=rows[i]
		var r:Rect2=row[1]
		var at:=r.get_center()
		var patch:=Node3D.new()
		patch.name=str(row[0]).replace(" ","_")
		patch.position=offset+Vector3(at.x,0,at.y)
		group.add_child(patch)
		var base:=P.material(Color(row[2]).darkened(.22))
		var accent:=P.material(Color(row[3]),.12)
		var wood:=P.material(Color("74604b"))
		# An open square with four peripheral clusters, no mandatory route or blocker.
		for j in (3 if lite else 6):
			var angle:=float(j)*TAU/6.0+.22*i
			var v:=Vector3(cos(angle)*r.size.x*.33,0,sin(angle)*r.size.y*.33)
			match id:
				"chimecross":
					P.cylinder(patch,v+Vector3.UP*.55,.12,.22,1.1,wood,6)
					P.cylinder(patch,v+Vector3.UP*1.22,.12,.78,.95,base,7)
					P.cylinder(patch,v+Vector3.UP*1.82,.06,.52,.68,accent,7)
				"cloudgrove":
					var crystal:=P.cylinder(patch,v+Vector3.UP*.55,.025,.35,1.1,accent,5)
					crystal.rotation.z=.18*sin(angle)
					P.cylinder(patch,v+Vector3(.55,.24,.2),.05,.25,.48,base,5)
				"willowmere":
					for k in 3:
						var stem:=P.box(patch,v+Vector3(.11*k,.31,0),Vector3(.045,.62,.045),base)
						stem.rotation.z=.14*k
					P.cylinder(patch,v+Vector3(.18,.67,0),.08,.18,.14,accent,7)
		# Sculpted regional heritage objects in the previous center footprint.
		# Moonreed Pools, Shellsong Marsh and Tideglass Grove carry their own bespoke
		# centrepieces from willowmere_marsh_art instead of the shared reed basin/fountain/tea.
		var heritage=preload("res://scripts/hinterland_environment.gd")
		if not (id=="willowmere" and str(row[0]) in ["Moonreed Pools","Shellsong Marsh","Tideglass Grove"]):
			heritage.add(patch,"district_"+heritage.DISTRICTS[id][i],Vector3.ZERO)

		var label:=Label3D.new()
		label.text=row[0]
		label.font_size=32
		label.pixel_size=.006
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.position=Vector3(0,2.2,0)
		label.visibility_range_end=20
		patch.add_child(label)
		for n in patch.get_children():
			if n is GeometryInstance3D:
				n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				n.visibility_range_end=40 if lite else 62
		# Draw-call ratchet (placement 2026-12-22): district cluster
		# primitives join per material/cell at their exact authored
		# range (fen 72 / cloudgrove 36 / chimecross 54 desktop
		# meshes), like the sibling hinterland builders. Heritage
		# holder carries meta and is never descended; label stays.
		StaticBatch.join_kit_landmarks(patch,0,true,40.0 if lite else 62.0,0.0,lite)
	if include_sites:
		for step in site_steps(world,id,offset,lite):
			step.call()
	return group

## Keep the same ordered regional builders, but allow the sky streamer to
## distribute their resource allocation over separate frames.
static func site_steps(world:Node,id:String,offset:Vector3,lite:bool)->Array[Callable]:
	var steps:Array[Callable]=[]
	steps.append(func():
		preload("res://scripts/hinterland_architecture.gd").build_region(world as Node3D,id,lite)
	)
	steps.append(func():
		preload("res://scripts/hinterland_chorling_habitats.gd").build(world as Node3D,id,lite)
	)
	steps.append(func():
		load("res://scripts/hinterland_waystations.gd").attach(world as Node3D,id,offset,lite)
	)
	steps.append(func():
		load("res://scripts/hinterland_merchants.gd").attach(world as Node3D,id,offset,lite)
	)
	steps.append(func():
		load("res://scripts/hamlet_gardens.gd").attach(world as Node3D,id,offset,lite)
	)
	return steps
