shader_type spatial;
render_mode cull_disabled;
void fragment() {
	vec3 rgb = COLOR.rgb;
	// GLTF vertex colours are linear. Compatibility renders in sRGB.
	if (OUTPUT_IS_SRGB) {
		rgb = mix(12.92 * rgb, 1.055 * pow(max(rgb, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), rgb));
	}
	ALBEDO = rgb;
	ROUGHNESS = 0.77;
	SPECULAR = 0.30;
}
