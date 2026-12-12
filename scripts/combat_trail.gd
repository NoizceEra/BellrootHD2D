extends MeshInstance3D
## Short tapered ribbons in world space. Never own or delay gameplay.
const GROUP:="bellroot_weapon_trails"
const FULL_CAP:=12
const LITE_CAP:=4
var age:=0.0
var lifetime:=.26
var ink:StandardMaterial3D
static func spawn(parent:Node3D,from:Vector3,to:Vector3,color:Color,kind:String,lite:bool,quiet:bool)->Node3D:
	if quiet or not parent.is_inside_tree() or not from.is_finite() or not to.is_finite():return null
	var distance:=from.distance_to(to)
	if distance<.08 or distance>20.0:return null
	var count:=0
	for n in parent.get_tree().get_nodes_in_group(GROUP):
		if not n.is_queued_for_deletion():count+=1
	if count>=(LITE_CAP if lite else FULL_CAP):return null
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps:=4 if lite else 8
	var axis:Vector3=(to-from).normalized()
	var side:=axis.cross(Vector3.UP).normalized()
	if side.length()<.01:side=Vector3.RIGHT
	var prev_a:=Vector3.ZERO
	var prev_b:=Vector3.ZERO
	for i in range(steps+1):
		var t:=float(i)/steps
		var mid:=from.lerp(to,t)-from
		if kind=="strike":mid+=side*sin(t*PI)*.40
		var width:float=sin(t*PI)*(.15 if kind=="strike" else .105)+.012
		var a:=mid+Vector3.UP*width
		var b:=mid-Vector3.UP*width
		if i>0:
			for v in [prev_a,prev_b,b,prev_a,b,a]:st.add_vertex(v)
		prev_a=a
		prev_b=b
	var fx:MeshInstance3D=load("res://scripts/combat_trail.gd").new()
	fx.mesh=st.commit()
	fx.ink=StandardMaterial3D.new()
	fx.ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	fx.ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	fx.ink.cull_mode=BaseMaterial3D.CULL_DISABLED
	fx.ink.albedo_color=Color(color,.70)
	fx.material_override=fx.ink
	fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(fx)
	fx.global_position=from
	fx.add_to_group(GROUP)
	return fx
func _process(delta:float)->void:
	age+=delta
	if age>=lifetime:queue_free();return
	ink.albedo_color.a=.70*(1.0-age/lifetime)
