shader_type spatial;
render_mode specular_schlick_ggx;
varying vec3 world;
void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = floor(world.xz * 16.0) / 16.0;
	float w = sin(p.x * 4.0 + TIME * 1.4) + sin(p.y * 6.0 - TIME * 1.1) + sin((p.x + p.y) * 3.0 + TIME * 0.7);
	ALBEDO = mix(vec3(0.02, 0.12, 0.2), vec3(0.05, 0.28, 0.36), smoothstep(-1.5, 1.5, w));
	EMISSION = vec3(0.5, 0.8, 0.9) * step(2.35, w) * 0.6;
	ROUGHNESS = 0.12;
	METALLIC = 0.2;
}
