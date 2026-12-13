extends RefCounted
const B=preload("res://scripts/bark_caverns.gd")
const P=preload("res://scripts/underroot/props.gd")
static func label(world:Node,at:Vector3,title:String)->void:
	var n:=Label3D.new()
	n.text=title
	n.position=at+Vector3(0,1.45,0)
	n.font_size=28
	n.pixel_size=.005
	n.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	world.add_child(n)
static func entrance(world:Node,at:Vector3,title:String)->void:
	var stone:=P.material(Color("715c4d"))
	var glow:=P.material(Color("c4b58a"),.2)
	world._box(at+Vector3(0,.04,0),Vector3(1.3,.08,.85),stone)
	for x in [-.45,.45]:
		world._box(at+Vector3(x,.09,0),Vector3(.12,.07,.7),glow)
	label(world,at,title)
static func build(world:Node,id:String,c:Vector3)->void:
	var r:Dictionary=B.ROOMS[id]
	var stone:=P.material(Color(r.palette[0]))
	var light:=P.material(Color(r.palette[1]),.28)
	var earth:=P.material(Color(r.palette[0]).darkened(.32))
	world._box(c+Vector3(0,-.5,0),Vector3(12,1,9),earth)
	world._box(c+Vector3(0,1.25,-4.75),Vector3(12,2.5,.5),stone,true)
	for x in [-6.25,6.25]:
		world._box(c+Vector3(x,1,0),Vector3(.5,2,9),stone,true)
	world._collider(c+Vector3(0,1,4.7),Vector3(12,2,.4))
	for x in [-4.75,4.75]:
		for z in [-3.3,-.3,2.1]:
			match id:
				"seedroot_burrow":
					world._cyl(c+Vector3(x,.85,z),.15,.4,1.7,stone,7)
					world._cyl(c+Vector3(x,1.78,z),.08,.65,.35,light,6)
				"starweft_crypt":
					world._cyl(c+Vector3(x,.75,z),.035,.43,1.5,light,5)
					world._box(c+Vector3(x,.08,z),Vector3(.8,.16,.8),stone)
				"shellsong_grotto":
					world._cyl(c+Vector3(x,.18,z),.38,.43,.36,stone,10)
					world._cyl(c+Vector3(x,.45,z),.13,.48,.24,light,9)
	for n in 2:
		var at:=B.exit_spot(c,n)
		entrance(world,at,"Return to "+("the dwelling" if n==0 else "the root passage"))
	var cache:=B.cache(c)
	world._box(cache+Vector3(0,.21,-.65),Vector3(1,.42,.64),stone)
	world._box(cache+Vector3(0,.46,-.65),Vector3(1.04,.10,.69),light)
	label(world,cache,"Guarded root cache")
	# Narrow shallow visual inlays, not collision barriers; leave two open combat approaches.
	for x in [-2.1,2.1]:
		world._box(c+Vector3(x,.022,0),Vector3(.10,.035,5.2),light)
