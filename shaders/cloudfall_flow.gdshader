shader_type spatial;
render_mode cull_disabled;
// UV.x is an authored binary per-face mask; no screen/depth sampling.
uniform float flow_phase = 0.0;
uniform float flow_strength = 0.0;
varying vec3 local_position;
varying float water_mask;
void vertex() {
	local_position = VERTEX;
	water_mask = UV.x;
}
void fragment() {
	vec3 rgb = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		rgb = mix(12.92 * rgb, 1.055 * pow(max(rgb, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), rgb));
	}
	float wet = step(0.5, water_mask);
	float ripple = sin(local_position.y * 7.0 + local_position.x * 3.0 + flow_phase);
	float glint = smoothstep(0.35, 0.97, ripple) * flow_strength * wet;
	ALBEDO = mix(rgb, vec3(0.91, 0.99, 0.98), glint * 0.36);
	EMISSION = vec3(0.13, 0.23, 0.26) * glint * 0.2;
	ROUGHNESS = mix(0.77, 0.46, wet);
	SPECULAR = 0.30;
}
