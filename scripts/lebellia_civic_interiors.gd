extends RefCounted
## Capital civic interiors: local-only, no economy or quest authority.
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/hero.gd")
const DETAILS={"lebellia_court":["hall","Petition ledger","Council clerk Alderwick","916b52","efca85"],"lebellia_exchangehall":["market","Market weights","Factor Cassia","b88b55","ead2a3"],"lebellia_foundry":["foundry","Apprentice pattern book","Glasswright Opal","5f9294","e8bc78"],"lebellia_conservatory":["garden","Seed register","Seedkeeper Primrose","75975d","e2c2d0"],"lebellia_embassyhall":["embassy","Visitor register","Interpreter Hazel","8076a6","d9bcdd"],"lebellia_freighthall":["freight","Caravan manifest","Dispatcher Cinnabar","aa7846","edcb7b"],"lebellia_observatory":["survey","Survey notebook","Surveyor Vesper","768ca8","d5e3e4"],"lebellia_posthouse":["post","Dispatch register","Postkeeper Lint","638a80","f0c999"]}
## Code dressing joins into one mesh per material (C04.8, bark #756 pattern):
## parts maps Material -> [[Mesh, Transform3D]]; GLB props/colliders stay separate.
static func box(parts:Dictionary,at:Vector3,s:Vector3,m:Material)->void:
	var shape:=BoxMesh.new();shape.size=s
	if not parts.has(m):parts[m]=[]
	parts[m].append([shape,Transform3D(Basis.IDENTITY,at)])
static func cyl(parts:Dictionary,at:Vector3,a:float,b:float,h:float,m:Material)->void:
	var shape:=CylinderMesh.new();shape.top_radius=a;shape.bottom_radius=b;shape.height=h;shape.radial_segments=8;shape.rings=0
	if not parts.has(m):parts[m]=[]
	parts[m].append([shape,Transform3D(Basis.IDENTITY,at)])
static func commit_parts(n:Node3D,parts:Dictionary)->void:
	var i:=0
	for m in parts:
		var st:=SurfaceTool.new()
		for part in parts[m]:st.append_from(part[0],0,part[1])
		var joined:=P.mesh(n,st.commit(),Vector3.ZERO,m)
		joined.name="CivicDressing_"+str(i);i+=1
		joined.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		joined.visibility_range_end=58.0
static func build(w:Node,id:String,c:Vector3)->void:
	var d:Array=DETAILS[id]
	var n:=Node3D.new();n.name="CivicInterior_"+id;n.position=c;w.add_child(n)
	var wood:=P.material(Color("614b3d"))
	var ivory:=P.material(Color("dfceb0"))
	var accent:=P.material(Color(d[3]))
	var gold:=P.material(Color(d[4]),.25)
	var dark:=P.material(Color("56505c"))
	var parts:Dictionary={}

	# The original inspect point stays in front of the authored record stand.
	var kind:String=id.trim_prefix("lebellia_")
	var env=preload("res://scripts/lebellia_environment.gd")
	env.prop(n,"record_"+kind,Vector3(0,0,-2.15),1.0,0.0,"royal_interiors")

	for x in [-4.6,4.6]:
		box(parts,Vector3(x,1.9,-4.11),Vector3(.92,1.42,.09),accent)
		box(parts,Vector3(x,2.48,-4.03),Vector3(1.03,.10,.15),gold)
	# Side displays sit away from the entrance, host and reading aisle.
	match str(d[0]):
		"hall":
			for x in [-3.6,3.6]:
				for z in [-2.8,-.9]:
					env.prop(n,"furniture_"+kind,Vector3(x,0,z),1.0,0.0,"royal_interiors")
					w._collider(c+Vector3(x,.35,z),Vector3(1.7,.7,.6))
			for x in [-2.6,2.6]:
				box(parts,Vector3(x,2.0,-4.1),Vector3(.85,1.45,.08),accent)
				cyl(parts,Vector3(x,2.04,-3.99),.17,.17,.08,gold)
		"foundry":
			env.prop(n,"furniture_"+kind,Vector3(-3.7,0,-2.8),1.0,0.0,"royal_interiors")
			w._collider(c+Vector3(-3.7,.78,-2.8),Vector3(1.9,1.56,1.1))
			box(parts,Vector3(3.7,.44,-1.8),Vector3(1.8,.88,.9),wood)
			w._collider(c+Vector3(3.7,.44,-1.8),Vector3(1.8,.88,.9))
			for j in 3:cyl(parts,Vector3(3.2+j*.48,1.08,-1.8),.08,.22,.4,accent)
		"garden":
			for x in [-4.6,4.6]:
				for z in [-2.8,-.9]:
					env.prop(n,"furniture_"+kind,Vector3(x,0,z),1.0,0.0,"royal_interiors")
					w._collider(c+Vector3(x,.35,z),Vector3(1.0,.7,1.25))
		_:
			for x in [-3.7,3.7]:
				env.prop(n,"furniture_"+kind,Vector3(x,0,-1.9),1.0,0.0,"royal_interiors")
				w._collider(c+Vector3(x,.44,-1.9),Vector3(1.8,.88,.9))
			match str(d[0]):
				"market":
					for x in [-4.5,4.5]:
						box(parts,Vector3(x,.35,.1),Vector3(.9,.7,.9),wood)
						w._collider(c+Vector3(x,.35,.1),Vector3(.9,.7,.9))
						box(parts,Vector3(x,.71,.1),Vector3(.93,.09,.93),gold)
				"embassy":
					for j in 5:
						var tint:=P.material(Color(["849cba","a78ab9","80a278","bf9563","bd7b78"][j]))
						box(parts,Vector3(-2.4+j*1.2,2.12,-4.02),Vector3(.72,1.0,.06),tint)
				"freight":
					for x in [-4.5,4.5]:
						cyl(parts,Vector3(x,.42,-.3),.38,.42,.84,wood)
						w._collider(c+Vector3(x,.42,-.3),Vector3(.84,.84,.84))
				"post":
					for x in [-4.5,4.5]:
						box(parts,Vector3(x,1.32,-3.9),Vector3(1.6,1.4,.48),wood)
						for j in 3:
							for k in 2:box(parts,Vector3(x-.5+j*.5,1.1+k*.55,-3.63),Vector3(.34,.26,.06),accent)

	commit_parts(n,parts)
	var label:=Label3D.new();label.name="CapitalRoomRecord";label.text=d[1];label.position=Vector3(0,1.65,-2.15)
	label.font_size=28;label.pixel_size=.005;label.billboard=BaseMaterial3D.BILLBOARD_ENABLED;n.add_child(label)
	var actor:=Sprite3D.new();actor.name="CapitalRoomHost";actor.position=Vector3(-3.9,0,2.2)
	actor.texture=load("res://art/capital_civic_interiors/"+id+".png")
	actor.pixel_size=H.PIXEL;actor.offset=Vector2(0,H.CELL/2.0-H.FEET)
	actor.billboard=BaseMaterial3D.BILLBOARD_ENABLED;actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST;n.add_child(actor)
	preload("res://scripts/capital_species_3d.gd").attach(actor,id)
	var title:=Label3D.new();title.text=d[2];title.position=actor.position+Vector3(0,1.9,0)
	title.font_size=24;title.pixel_size=.005;title.billboard=BaseMaterial3D.BILLBOARD_ENABLED;title.visibility_range_end=6;n.add_child(title)
