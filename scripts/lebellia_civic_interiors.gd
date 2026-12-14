extends RefCounted
## Capital civic interiors: local-only, no economy or quest authority.
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/hero.gd")
const DETAILS={"lebellia_court":["hall","Petition ledger","Council clerk Alderwick","916b52","efca85"],"lebellia_exchangehall":["market","Market weights","Factor Cassia","b88b55","ead2a3"],"lebellia_foundry":["foundry","Apprentice pattern book","Glasswright Opal","5f9294","e8bc78"],"lebellia_conservatory":["garden","Seed register","Seedkeeper Primrose","75975d","e2c2d0"],"lebellia_embassyhall":["embassy","Visitor register","Interpreter Hazel","8076a6","d9bcdd"],"lebellia_freighthall":["freight","Caravan manifest","Dispatcher Cinnabar","aa7846","edcb7b"],"lebellia_observatory":["survey","Survey notebook","Surveyor Vesper","768ca8","d5e3e4"],"lebellia_posthouse":["post","Dispatch register","Postkeeper Lint","638a80","f0c999"]}
static func box(n:Node3D,at:Vector3,s:Vector3,m:Material)->void:
	var b:=P.box(n,at,s,m);b.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
static func cyl(n:Node3D,at:Vector3,a:float,b:float,h:float,m:Material)->void:
	var q:=P.cylinder(n,at,a,b,h,m,8);q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
static func build(w:Node,id:String,c:Vector3)->void:
	var d:Array=DETAILS[id]
	var n:=Node3D.new();n.name="CivicInterior_"+id;n.position=c;w.add_child(n)
	var wood:=P.material(Color("614b3d"))
	var ivory:=P.material(Color("dfceb0"))
	var accent:=P.material(Color(d[3]))
	var gold:=P.material(Color(d[4]),.25)
	var dark:=P.material(Color("56505c"))
	box(n,Vector3(0,.04,.2),Vector3(3.2,.025,4.6),accent)
	for x in [-1.5,1.5]:box(n,Vector3(x,.06,.2),Vector3(.09,.02,4.4),gold)
	# Records pedestal stays just behind the existing inspect point.
	box(n,Vector3(0,.48,-2.15),Vector3(1.1,.96,.55),wood)
	box(n,Vector3(0,.99,-2.15),Vector3(.65,.08,.35),ivory)
	for x in [-4.6,4.6]:
		box(n,Vector3(x,1.9,-4.11),Vector3(.92,1.42,.09),accent)
		box(n,Vector3(x,2.48,-4.03),Vector3(1.03,.10,.15),gold)
	# Side displays sit away from the entrance, host and reading aisle.
	match str(d[0]):
		"hall":
			for x in [-3.6,3.6]:
				for z in [-2.8,-.9]:
					box(n,Vector3(x,.28,z),Vector3(1.7,.56,.6),wood)
					w._collider(c+Vector3(x,.35,z),Vector3(1.7,.7,.6))
					box(n,Vector3(x,.63,z),Vector3(1.6,.12,.58),accent)
			for x in [-2.6,2.6]:
				box(n,Vector3(x,2.0,-4.1),Vector3(.85,1.45,.08),accent)
				cyl(n,Vector3(x,2.04,-3.99),.17,.17,.08,gold)
		"market":
			for x in [-3.7,3.7]:
				box(n,Vector3(x,.42,-1.9),Vector3(1.8,.84,.9),wood)
				w._collider(c+Vector3(x,.42,-1.9),Vector3(1.8,.84,.9))
				for j in 3:
					cyl(n,Vector3(x-.55+j*.55,1.0,-1.9),.19,.25,.28,accent)
			for x in [-4.5,4.5]:
				box(n,Vector3(x,.35,.1),Vector3(.9,.7,.9),wood)
				w._collider(c+Vector3(x,.35,.1),Vector3(.9,.7,.9))
				box(n,Vector3(x,.71,.1),Vector3(.93,.09,.93),gold)
			cyl(n,Vector3(3.7,1.35,-1.9),.055,.09,.6,gold)
			box(n,Vector3(3.7,1.58,-1.9),Vector3(1.0,.06,.10),gold)
		"foundry":
			box(n,Vector3(-3.7,.78,-2.8),Vector3(1.9,1.56,1.1),dark)
			w._collider(c+Vector3(-3.7,.78,-2.8),Vector3(1.9,1.56,1.1))
			box(n,Vector3(-3.7,.72,-2.23),Vector3(.95,.62,.08),P.material(Color("e7a35d"),.65))
			box(n,Vector3(3.7,.44,-1.8),Vector3(1.8,.88,.9),wood)
			w._collider(c+Vector3(3.7,.44,-1.8),Vector3(1.8,.88,.9))
			for j in 3:
				cyl(n,Vector3(3.2+j*.48,1.08,-1.8),.08,.22,.4,accent)
			for j in 3:
				box(n,Vector3(-4.6,1.0+j*.42,-.8),Vector3(.10,.13,1.4),gold)
		"garden":
			for x in [-4.6,4.6]:
				for z in [-2.8,-.9]:
					box(n,Vector3(x,.29,z),Vector3(1.0,.58,1.25),wood)
					w._collider(c+Vector3(x,.35,z),Vector3(1.0,.7,1.25))
					for j in 3:
						cyl(n,Vector3(x,.8,z-.38+j*.38),.045,.10,.44,accent)
						cyl(n,Vector3(x,1.04,z-.38+j*.38),.05,.17,.13,gold)
			box(n,Vector3(3.6,1.1,-3.9),Vector3(1.45,1.05,.08),accent)
		"embassy":
			for x in [-3.7,3.7]:
				box(n,Vector3(x,.44,-1.9),Vector3(1.8,.88,.9),wood)
				w._collider(c+Vector3(x,.44,-1.9),Vector3(1.8,.88,.9))
				for j in 3:
					box(n,Vector3(x-.52+j*.52,1.0,-1.9),Vector3(.32,.10,.42),ivory)
					box(n,Vector3(x-.52+j*.52,1.1,-1.9),Vector3(.13,.08,.14),accent)
			for j in 5:
				var tint:=P.material(Color(["849cba","a78ab9","80a278","bf9563","bd7b78"][j]))
				box(n,Vector3(-2.4+j*1.2,2.12,-4.02),Vector3(.72,1.0,.06),tint)
		"freight":
			for x in [-3.7,3.7]:
				box(n,Vector3(x,.44,-1.9),Vector3(1.8,.88,.9),wood)
				w._collider(c+Vector3(x,.44,-1.9),Vector3(1.8,.88,.9))
				for j in 3:
					box(n,Vector3(x-.52+j*.52,1.12,-1.9),Vector3(.42,.44,.56),accent)
					box(n,Vector3(x-.52+j*.52,1.36,-1.9),Vector3(.10,.04,.57),gold)
			for x in [-4.5,4.5]:
				cyl(n,Vector3(x,.42,-.3),.38,.42,.84,wood)
				w._collider(c+Vector3(x,.42,-.3),Vector3(.84,.84,.84))
				cyl(n,Vector3(x,.85,-.3),.36,.36,.04,gold)
		"survey":
			for x in [-3.7,3.7]:
				box(n,Vector3(x,.44,-1.9),Vector3(1.8,.88,.9),wood)
				w._collider(c+Vector3(x,.44,-1.9),Vector3(1.8,.88,.9))
			box(n,Vector3(-3.7,.91,-1.9),Vector3(1.45,.04,.68),ivory)
			for j in 3:
				box(n,Vector3(-4.2+j*.5,.96,-1.9),Vector3(.045,.04,.62),accent)
			cyl(n,Vector3(3.7,1.2,-1.9),.12,.20,.62,gold)
			var scope:=P.cylinder(n,Vector3(3.7,1.67,-1.9),.18,.26,.95,accent,10)
			scope.rotation.z=-.8
		"post":
			for x in [-3.7,3.7]:
				box(n,Vector3(x,.44,-1.9),Vector3(1.8,.88,.9),wood)
				w._collider(c+Vector3(x,.44,-1.9),Vector3(1.8,.88,.9))
				for j in 3:
					box(n,Vector3(x-.52+j*.52,.97,-1.9),Vector3(.40,.12,.45),ivory)
					box(n,Vector3(x-.52+j*.52,1.05,-1.9),Vector3(.12,.03,.12),gold)
			for x in [-4.5,4.5]:
				box(n,Vector3(x,1.32,-3.9),Vector3(1.6,1.4,.48),wood)
				for j in 3:
					for k in 2:
						box(n,Vector3(x-.5+j*.5,1.1+k*.55,-3.63),Vector3(.34,.26,.06),accent)
	var label:=Label3D.new();label.name="CapitalRoomRecord";label.text=d[1];label.position=Vector3(0,1.65,-2.15)
	label.font_size=28;label.pixel_size=.005;label.billboard=BaseMaterial3D.BILLBOARD_ENABLED;n.add_child(label)
	var actor:=Sprite3D.new();actor.name="CapitalRoomHost";actor.position=Vector3(-3.9,0,2.2)
	actor.texture=load("res://art/capital_civic_interiors/"+id+".png")
	actor.pixel_size=H.PIXEL;actor.offset=Vector2(0,H.CELL/2.0-H.FEET)
	actor.billboard=BaseMaterial3D.BILLBOARD_ENABLED;actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST;n.add_child(actor)
	preload("res://scripts/capital_species_3d.gd").attach(actor,id)
	var title:=Label3D.new();title.text=d[2];title.position=actor.position+Vector3(0,1.9,0)
	title.font_size=24;title.pixel_size=.005;title.billboard=BaseMaterial3D.BILLBOARD_ENABLED;title.visibility_range_end=6;n.add_child(title)
