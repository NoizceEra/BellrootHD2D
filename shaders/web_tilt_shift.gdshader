// Screen-band stand-in for depth of field, which the Compatibility renderer lacks.
// The camera angle is fixed, so far ground is the top of the screen and near ground the bottom.
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float far_full = 0.14;
uniform float far_start = 0.38;
uniform float near_start = 0.84;
uniform float near_full = 1.0;
uniform float radius = 4.0; // pixels at 720p

void fragment() {
	float far_blur = 1.0 - smoothstep(far_full, far_start, SCREEN_UV.y);
	float near_blur = smoothstep(near_start, near_full, SCREEN_UV.y);
	float amount = max(far_blur, near_blur);
	if (amount < 0.02) {
		discard;
	}
	vec2 spread = vec2(SCREEN_PIXEL_SIZE.x / SCREEN_PIXEL_SIZE.y, 1.0) * radius * amount / 720.0;
	float lod = amount;
	vec3 sum = textureLod(screen_texture, SCREEN_UV, lod).rgb;
	for (int i = 0; i < 8; i++) {
		float angle = float(i) * 0.7853982;
		sum += textureLod(screen_texture, SCREEN_UV + vec2(cos(angle), sin(angle)) * spread, lod).rgb;
	}
	COLOR = vec4(sum / 9.0, 1.0);
}
