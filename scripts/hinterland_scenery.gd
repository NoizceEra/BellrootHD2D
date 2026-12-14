extends RefCounted
const D=preload("res://scripts/hinterland_data.gd")
const P=preload("res://scripts/underroot/props.gd")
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

static func districts(world:Node,id:String,offset:Vector3,lite:bool)->Node3D:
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
		# Distinct center landmark: open landmark rather than a locked passage.
		match i:
			0:
				P.cylinder(patch,Vector3(0,.12,0),.8,.9,.24,wood,10)
				P.cylinder(patch,Vector3(0,.38,0),.15,.28,.28,accent,7)
			1:
				for x in [-.8,.8]:
					P.cylinder(patch,Vector3(x,.46,0),.12,.24,.92,base,6)
					P.cylinder(patch,Vector3(x,1.02,0),.08,.22,.20,accent,6)
			2:
				P.box(patch,Vector3(0,.28,0),Vector3(1.5,.12,.5),wood)
				for x in [-.55,.55]:P.box(patch,Vector3(x,.13,0),Vector3(.16,.26,.42),base)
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
	preload("res://scripts/hinterland_architecture.gd").build_region(world as Node3D,id,lite)
	preload("res://scripts/hinterland_chorling_habitats.gd").build(world as Node3D,id,lite)
	load("res://scripts/hinterland_waystations.gd").attach(world as Node3D,id,offset,lite)
	load("res://scripts/hinterland_merchants.gd").attach(world as Node3D,id,offset,lite)
	load("res://scripts/hamlet_gardens.gd").attach(world as Node3D,id,offset,lite)
	return group
