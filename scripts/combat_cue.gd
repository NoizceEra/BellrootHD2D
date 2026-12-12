extends MeshInstance3D
## One batched procedural mesh per cue, bounded lifetime and shared mesh cache.
## Pixel-inspired ground ink: shapes communicate role without relying on hue.
const Motion=preload("res://scripts/combat_motion.gd")
const GROUP:="bellroot_combat_cues"
const FULL_CAP:=18
const LITE_CAP:=6
const CACHE_CAP:=32
static var meshes:Dictionary={}
var age:=0.0
var duration:=.32
var still:=false
var phase:="cast"
var extent:=1.0
var ink:StandardMaterial3D
static func _point(a:float,r:float)->Vector3:return Vector3(cos(a)*r,0,sin(a)*r)
static func _tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3)->void:
	st.add_vertex(a);st.add_vertex(b);st.add_vertex(c)
static func _line(st:SurfaceTool,a:Vector3,b:Vector3,w:float)->void:
	var d:Vector3=(b-a).normalized()
	var n:=Vector3(-d.z,0,d.x)*w*.5
	_tri(st,a+n,a-n,b-n);_tri(st,a+n,b-n,b+n)
static func _arc(st:SurfaceTool,r:float,from:float,span:float,steps:int,w:float)->void:
	for i in steps:
		_line(st,_point(from+span*i/steps,r),_point(from+span*(i+1)/steps,r),w)
static func _diamond(st:SurfaceTool,p:Vector3,size:float)->void:
	_tri(st,p+Vector3(size,0,0),p+Vector3(0,0,size),p-Vector3(size,0,0))
	_tri(st,p+Vector3(size,0,0),p-Vector3(size,0,0),p-Vector3(0,0,size))
static func mesh_for(motif:String,ornament:bool,variant:int,lite:bool,owner:String="",phase_id:String="impact")->ArrayMesh:
	var key:="%s/%s/%d/%s/%s/%s" % [motif,ornament,variant,lite,owner,phase_id]
	if meshes.has(key):return meshes[key]
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps:=12 if lite else 24
	match motif:
		"dawn_crown":
			_arc(st,.92,0,TAU,steps,.055)
			for i in 6:
				var a:float=TAU*i/6
				_diamond(st,_point(a,.70),.17)
				_line(st,_point(a,.26),_point(a,.48),.045)
		"horizon_wings":
			for side in [-1.0,1.0]:
				for i in 3:
					var v:=Vector3(side*(.22+i*.23),0,-.28+i*.19)
					_line(st,v,v+Vector3(side*.29,0,.32),.08)
			_diamond(st,Vector3.ZERO,.17)
		"storm_petals":
			for i in 4:
				var a:float=TAU*i/4
				_arc(st,.83,a,.89,6,.10)
				_diamond(st,_point(a+.44,.57),.12)
		"great_toll":
			for r in [.45,.72,.98]:_arc(st,r,0,TAU,steps,.055)
			for i in 4:_diamond(st,_point(TAU*i/4,.98),.15)
		"gale_star":
			for i in 6:
				var a:float=TAU*i/6
				_line(st,_point(a,.15),_point(a,.98),.065)
				_line(st,_point(a,.60),_point(a+.35,.82),.045)
				_line(st,_point(a,.60),_point(a-.35,.82),.045)
		"chevrons":
			for i in (2 if lite else 3):
				var z:float=-.55+float(i)*.44
				_line(st,Vector3(-.55,0,z-.20),Vector3(0,0,z+.20),.07)
				_line(st,Vector3(0,0,z+.20),Vector3(.55,0,z-.20),.07)
		"crescent":
			_arc(st,.9,.35,2.45,steps,.10)
			_arc(st,.68,.55,2.05,steps,.045)
		"ward":
			for i in 6:_line(st,_point(TAU*i/6,.92),_point(TAU*(i+1)/6,.92),.075)
			_arc(st,.68,0,TAU,steps,.035)
		"petals":
			for i in 4:
				var a:float=TAU*i/4
				_diamond(st,_point(a,.67),.20)
				_line(st,_point(a,.22),_point(a,.48),.055)
			_arc(st,.91,0,TAU,steps,.035)
		"links":
			for i in 3:
				var p:=Vector3(0,0,-.62+i*.62)
				_diamond(st,p,.17)
				if i<2:_line(st,p,p+Vector3(0,0,.62),.045)
		"inward":
			for i in 4:
				var a:float=TAU*i/4
				var tip:=_point(a,.33)
				_line(st,_point(a-.24,.90),tip,.065)
				_line(st,tip,_point(a+.24,.90),.065)
			_arc(st,.94,0,TAU,steps,.035)
		_:
			_arc(st,.90,0,TAU,steps,.065)
			var n:=4 if motif=="runes" else 8
			for i in n:
				var a:float=TAU*i/n
				_line(st,_point(a,.58),_point(a,.83),.07)
				if motif=="runes":_diamond(st,_point(a,.42),.10)
	# Distinct calling marks, not just five different colors. Cast marks
	# sit at the center; impact marks sit at the edge of the role silhouette.
	var anchor:=Vector3(0,0,-.14 if phase_id=="cast" else -.98)
	match owner:
		"bellstaff":
			_arc(st,.19,0,PI,8,.045)
			_diamond(st,anchor,.10)
		"bow":
			_line(st,anchor+Vector3(-.18,0,.08),anchor+Vector3(.18,0,-.08),.045)
			_diamond(st,anchor+Vector3(.08,0,-.04),.12)
		"blades":
			_line(st,anchor+Vector3(-.15,0,-.15),anchor+Vector3(.15,0,.15),.055)
			_line(st,anchor+Vector3(-.15,0,.15),anchor+Vector3(.15,0,-.15),.055)
		"hammer":
			for i in 4:_line(st,anchor+_point(PI/4+TAU*i/4,.18),anchor+_point(PI/4+TAU*(i+1)/4,.18),.055)
		"windhook":
			_line(st,anchor+Vector3(-.18,0,0),anchor+Vector3(.18,0,0),.045)
			_line(st,anchor+Vector3(-.10,0,.10),anchor+Vector3(.13,0,.10),.045)
	if ornament and not lite:
		for i in 4:_diamond(st,_point(TAU*i/4+float(variant)*.13,1.10),.09)
	var result:=st.commit()
	if meshes.size()>=CACHE_CAP:meshes.erase(meshes.keys().front())
	meshes[key]=result
	return result
static func spawn(parent:Node3D,profile:Dictionary,at:Vector3,dir:Vector3,phase_id:String,reach:float,lite:bool,reduced:bool)->Node3D:
	if not parent.is_inside_tree():return null
	var count:=0
	for node in parent.get_tree().get_nodes_in_group(GROUP):
		if not node.is_queued_for_deletion():count+=1
	if count>=(LITE_CAP if lite else FULL_CAP):return null
	var cue:MeshInstance3D=load("res://scripts/combat_cue.gd").new()
	cue.name="CombatCue_"+phase_id+"_"+profile.kind
	cue.mesh=mesh_for(profile.motif,profile.mastery or profile.tier>=2,profile.variant if profile.mastery else 0,lite,profile.owner,phase_id)
	cue.ink=StandardMaterial3D.new()
	cue.ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	cue.ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	cue.ink.cull_mode=BaseMaterial3D.CULL_DISABLED
	cue.ink.albedo_color=Color(profile.color,.69 if reduced else .82)
	cue.material_override=cue.ink
	cue.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cue.duration=.28 if phase_id=="cast" else .40
	cue.still=reduced
	cue.phase=phase_id
	# Decorative accents are deliberately smaller than the authoritative hit area.
	cue.extent=clampf(reach,.55,2.4)
	parent.add_child(cue)
	cue.add_to_group(GROUP)
	cue.global_position=at+Vector3(0,.17,0)
	if Vector2(dir.x,dir.z).length()>.01:cue.rotation.y=atan2(dir.x,dir.z)
	cue.scale=Vector3.ONE*cue.extent*(1.0 if reduced else .62)
	return cue
func _process(delta:float)->void:
	age+=delta
	if age>=duration:queue_free();return
	if still:return
	var t:=clampf(age/duration,0.0,1.0)
	var s:=lerpf(.62,1.12,1.0-pow(1.0-t,2.0)) if phase=="cast" else lerpf(.80,1.18,t)
	scale=Vector3.ONE*extent*s
	ink.albedo_color.a=.82*(1.0-smoothstep(.35,1.0,t))
