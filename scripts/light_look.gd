extends Node
## The lighter look (owner, 2026-12-23: go with whatever is lightweight). "vertex" is the default.
##   native  -- --light-look=classic|painted|vertex|storybook
##   web     ?look=classic|painted|vertex|storybook
## painted:   no real-time shadows, lamps or glow; soft painted discs ground the actors.
## vertex:    painted, plus lighting worked out per corner instead of per pixel.
## storybook: painted, plus one shared unshaded material with the light baked into it.
## Limits: material changes made by game code after a mesh is converted do not show.
const PREFIX := "--light-look="
const LOOKS := ["painted", "vertex", "storybook"]
const DEFAULT_LOOK := "vertex"
static var cached := "?"

var queue: Array[Node] = []
var converted := {}      ## source material -> replacement
var meshes := {}         ## source mesh -> converted copy (multimesh only)
var shaders := {}        ## variant key -> Shader
var seen_shaders := {}   ## custom shader -> edited copy
var disc_mesh: QuadMesh

static func mode() -> String:
	if cached == "?":
		cached = DEFAULT_LOOK
		var asked := ""
		if OS.has_feature("web"):  # read the address here: no launch argument, so nothing else changes
			asked = str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('look') || ''", true))
		for arg in OS.get_cmdline_args() + OS.get_cmdline_user_args():
			if arg.begins_with(PREFIX):
				asked = arg.trim_prefix(PREFIX)
		if asked in LOOKS:
			cached = asked
		elif asked == "classic":
			cached = ""
	return cached

func _enter_tree() -> void:
	get_tree().node_added.connect(_on_node)
	print("Light look: ", mode())

func _on_node(n: Node) -> void:
	if not (n is Light3D or n is GeometryInstance3D or n is WorldEnvironment):
		return
	if queue.is_empty():
		_flush.call_deferred()  # materials are often assigned after add_child; still before the first draw
	queue.append(n)

func _flush() -> void:
	var batch := queue.duplicate()
	queue.clear()
	for n in batch:
		if is_instance_valid(n):
			_apply(n)

func _apply(n: Node) -> void:
	if n is WorldEnvironment:
		if n.environment != null:
			n.environment.glow_enabled = false
	elif n is Light3D:
		n.shadow_enabled = false
		if n is OmniLight3D or n is SpotLight3D or mode() == "storybook":
			n.visible = false
			n.light_cull_mask = 0
	elif n is Sprite3D or n is AnimatedSprite3D:
		if n is Sprite3D and n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED:
			_disc(n)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.shaded = false
	elif n is MeshInstance3D:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mode() == "painted" or n.mesh == null:
			return
		if n.material_override != null:
			n.material_override = _swap(n.material_override)
		else:
			for i in n.mesh.get_surface_count():
				n.set_surface_override_material(i, _swap(n.get_active_material(i)))
	elif n is MultiMeshInstance3D:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mode() == "painted" or n.multimesh == null or n.multimesh.mesh == null:
			return
		if n.material_override != null:
			n.material_override = _swap(n.material_override)
			return
		var source: Mesh = n.multimesh.mesh
		if not meshes.has(source):
			var copy: Mesh = source.duplicate()
			for i in copy.get_surface_count():
				var m := _swap(copy.surface_get_material(i))
				if copy is PrimitiveMesh:
					copy.material = m
				else:
					copy.surface_set_material(i, m)
			meshes[source] = copy
		n.multimesh.mesh = meshes[source]

func _swap(m: Material) -> Material:
	if m != null and m.has_meta("light_look"):
		return m
	if converted.has(m):
		return converted[m]
	var out: Material = m
	if m == null:
		out = _storybook(StandardMaterial3D.new()) if mode() == "storybook" else m
	elif m is ShaderMaterial:
		out = _custom(m)
	elif m is BaseMaterial3D:
		if mode() == "vertex":
			if m.shading_mode == BaseMaterial3D.SHADING_MODE_PER_PIXEL:
				m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		elif m.billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED and not m.uv1_triplanar \
				and m.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED:
			out = _storybook(m)
	if out != null:
		out.set_meta("light_look", true)
	converted[m] = out
	return out

func _custom(m: ShaderMaterial) -> ShaderMaterial:
	var source := m.shader
	if source == null or "unshaded" in source.code or not "shader_type spatial" in source.code:
		return m
	if not seen_shaders.has(source):
		var word := "vertex_lighting" if mode() == "vertex" else "unshaded"
		var code := source.code
		if "render_mode " in code:
			code = code.replace("render_mode ", "render_mode %s, " % word)
		else:
			code = code.replace("shader_type spatial;", "shader_type spatial;\nrender_mode %s;" % word)
		# The same dusk dimming the flat material bakes in (fragment() is the last function in these shaders).
		if mode() == "storybook" and code.find("void fragment") > code.find("void vertex") and not "void light" in code:
			code = code.substr(0, code.rfind("}")) + "\tALBEDO *= vec3(0.78, 0.72, 0.80);\n}\n"
		var s := Shader.new()
		s.code = code
		s.set_meta("source_path", source.resource_path)
		seen_shaders[source] = s
	m.shader = seen_shaders[source]
	return m

func _storybook(m: BaseMaterial3D) -> ShaderMaterial:
	var kind := "opaque"
	if m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR or m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_HASH:
		kind = "cutout"
	elif m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		kind = "blend"
	var two := m.cull_mode == BaseMaterial3D.CULL_DISABLED
	var key := kind + ("2" if two else "")
	if not shaders.has(key):
		var s := Shader.new()
		s.code = """shader_type spatial;
render_mode unshaded, %s;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
uniform float vertex_mix = 0.0;
uniform float vertex_srgb = 0.0;
uniform vec3 glow_add = vec3(0.0);
uniform float cut = 0.5;
varying vec3 world_normal;
void vertex() {
	world_normal = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	UV = UV * uv_scale + uv_offset;
}
void fragment() {
	vec4 base = albedo * texture(albedo_tex, UV);
	vec3 paint = mix(COLOR.rgb, pow(COLOR.rgb, vec3(2.2)), vertex_srgb);
	base.rgb *= mix(vec3(1.0), paint, vertex_mix);
	vec3 n = normalize(world_normal);
	float sun = clamp(dot(n, vec3(-0.62, 0.56, 0.55)), 0.0, 1.0);
	vec3 light = mix(vec3(0.46, 0.45, 0.68), vec3(1.02, 0.88, 0.80), sun * 0.7 + 0.3 * clamp(n.y, 0.0, 1.0));
	ALBEDO = base.rgb * light + glow_add;
	%s
}
""" % ["cull_disabled" if two else "cull_back",
			{"opaque": "", "cutout": "ALPHA = base.a * mix(1.0, COLOR.a, vertex_mix);\n\tALPHA_SCISSOR_THRESHOLD = cut;",
			"blend": "ALPHA = base.a * mix(1.0, COLOR.a, vertex_mix);"}[kind]]
		shaders[key] = s
	var out := ShaderMaterial.new()
	out.shader = shaders[key]
	out.render_priority = m.render_priority
	out.set_shader_parameter("albedo", m.albedo_color)
	if m.albedo_texture != null:
		out.set_shader_parameter("albedo_tex", m.albedo_texture)
	out.set_shader_parameter("uv_scale", Vector2(m.uv1_scale.x, m.uv1_scale.y))
	out.set_shader_parameter("uv_offset", Vector2(m.uv1_offset.x, m.uv1_offset.y))
	out.set_shader_parameter("vertex_mix", 1.0 if m.vertex_color_use_as_albedo else 0.0)
	out.set_shader_parameter("vertex_srgb", 1.0 if m.vertex_color_is_srgb else 0.0)
	out.set_shader_parameter("cut", m.alpha_scissor_threshold)
	if m.emission_enabled:
		var e: Color = m.emission.srgb_to_linear() * m.emission_energy_multiplier
		out.set_shader_parameter("glow_add", Vector3(e.r, e.g, e.b) * 0.6)
	return out

## A soft painted shadow under an actor, in place of its cast one.
func _disc(sprite: Sprite3D) -> void:
	var actor := sprite.get_parent() as Node3D
	if actor == null:
		return
	# A sprite placed by its own position in a shared holder (the world itself) carries its disc.
	# Put under the holder, all of those piled up as one dark oval at the world's origin.
	if Vector2(sprite.position.x, sprite.position.z).length() > 0.01:
		actor = sprite
	if actor.has_node("PaintedShadow"):
		return
	if disc_mesh == null:
		var grad := Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		grad.colors = PackedColorArray([Color(0.08, 0.05, 0.16, 0.55), Color(0.08, 0.05, 0.16, 0.38), Color(0.08, 0.05, 0.16, 0.0)])
		var tex := GradientTexture2D.new()
		tex.gradient = grad
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		tex.width = 64
		tex.height = 64
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_texture = tex
		mat.set_meta("light_look", true)
		disc_mesh = QuadMesh.new()
		disc_mesh.size = Vector2(1.1, 0.62)
		disc_mesh.orientation = PlaneMesh.FACE_Y
		disc_mesh.material = mat
	var disc := MeshInstance3D.new()
	disc.name = "PaintedShadow"
	disc.mesh = disc_mesh
	disc.position.y = 0.04
	disc.set_meta("light_look_disc", true)
	actor.add_child.call_deferred(disc)
