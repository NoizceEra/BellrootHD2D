extends Sprite3D
## The hero stays readable behind capital buildings, roofs, walls and the Heartroot:
## a child of the hero sprite that mirrors it and draws only where something nearer covers it.
## One extra draw call; no building material, batch or collider is touched.
const Outskirts:=preload("res://scripts/lebellia_outskirts.gd")
const Ring:=preload("res://scripts/lebellia_ring.gd")
const NODE_NAME:="LebelliaSightline"
const CODE:="""
shader_type spatial;
render_mode unshaded, depth_test_inverted, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D sheet : source_color, filter_nearest;
uniform vec4 fill : source_color = vec4(0.16, 0.13, 0.33, 0.62);
uniform vec4 rim : source_color = vec4(1.0, 0.93, 0.72, 0.88);
// Only cover nearer than this counts, so the hero's own depth and ground tufts never trigger it.
uniform float bias = 0.45;
void vertex() {
	mat4 face = mat4(
		vec4(normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), 0.0),
		vec4(0.0, 1.0, 0.0, 0.0),
		vec4(normalize(cross(INV_VIEW_MATRIX[0].xyz, vec3(0.0, 1.0, 0.0))), 0.0),
		MODEL_MATRIX[3]);
	vec3 grown = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	vec3 seen = (VIEW_MATRIX * face * vec4(VERTEX * grown, 1.0)).xyz;
	// Sliding along the view ray keeps the same screen pixels.
	seen *= 1.0 - bias / max(length(seen), 1.0);
	POSITION = PROJECTION_MATRIX * vec4(seen, 1.0);
}
void fragment() {
	if (texture(sheet, UV).a < 0.5) {
		discard;
	}
	vec2 px = 1.0 / vec2(textureSize(sheet, 0));
	float around = min(min(texture(sheet, UV + vec2(px.x, 0.0)).a, texture(sheet, UV - vec2(px.x, 0.0)).a),
			min(texture(sheet, UV + vec2(0.0, px.y)).a, texture(sheet, UV - vec2(0.0, px.y)).a));
	vec4 c = around < 0.5 ? rim : fill;
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
"""
var source:Sprite3D
var hero:Node3D
var shown_texture:Texture2D

static var _city:GDScript

static func covers(p:Vector3)->bool:
	if _city==null:_city=load("res://scripts/lebellia.gd")
	return _city.holds(p) or Outskirts.at(p)!="" or Ring.at(p)!=""

static func attach(world:Node)->void:
	if not is_instance_valid(world.game) or not is_instance_valid(world.game.player):return
	var player:Node3D=world.game.player
	var body:Sprite3D=player.sprite
	if body.has_node(NODE_NAME):return
	var echo:Sprite3D=load("res://scripts/lebellia_sightline.gd").new()
	echo.name=NODE_NAME
	echo.source=body
	echo.hero=player
	var shader:=Shader.new()
	shader.code=CODE
	var material:=ShaderMaterial.new()
	material.shader=shader
	material.render_priority=1
	echo.material_override=material
	echo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(echo)
	echo._process(0.0)

func _process(_delta:float)->void:
	visible=covers(hero.global_position)
	if not visible:return
	pixel_size=source.pixel_size
	offset=source.offset
	centered=source.centered
	flip_h=source.flip_h
	hframes=source.hframes
	vframes=source.vframes
	frame=source.frame
	if shown_texture!=source.texture:
		shown_texture=source.texture
		texture=shown_texture
		(material_override as ShaderMaterial).set_shader_parameter("sheet",shown_texture)
