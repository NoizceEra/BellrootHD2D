shader_type spatial;
// The whole overworld floor, drawn from the biome textures. The river channel is cut out.
uniform sampler2D tone_a : source_color, filter_linear, repeat_disable;
uniform sampler2D tone_b : source_color, filter_linear, repeat_disable;
uniform sampler2D flecks : source_color, filter_linear, repeat_disable;
uniform sampler2D mask : filter_linear, repeat_disable;
uniform vec4 region;            // x, z, width, depth
uniform vec3 dirt : source_color;
uniform vec3 water : source_color;
varying vec3 world;

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = floor(world.xz * 12.0) / 12.0;
	vec4 m = texture(mask, (p - region.xy) / region.zw);
	if (m.r > 0.5) { discard; }
	// jittered lookup, so neighbouring lands speckle into each other
	vec2 jitter = (vec2(noise(p * 1.3), noise(p * 1.3 + 19.0)) - 0.5) * 4.0 + (vec2(hash(p + 3.0), hash(p + 5.0)) - 0.5);
	vec2 uv = (p + jitter - region.xy) / region.zw;
	vec4 fk = texture(flecks, uv);
	float n = noise(p * 0.22) * 0.65 + noise(p * 0.9) * 0.35;
	vec3 c = mix(texture(tone_a, uv).rgb, texture(tone_b, uv).rgb, smoothstep(0.35, 0.68, n));
	float f = step(0.975, hash(p + 7.0)) * step(0.45, noise(p * 0.4 + 3.0));
	c = mix(c, fk.rgb, f);
	c *= 1.0 - m.a * 0.3;
	c = mix(c, dirt * (0.85 + 0.3 * noise(p * 2.5)), step(0.5, m.g + (hash(p + 11.0) - 0.5) * 0.4));
	float wet = step(0.5, m.b);
	float ripple = step(0.93, noise(p * vec2(1.2, 4.0) + vec2(TIME * 0.35, 0.0)));
	c = mix(c, water * (0.9 + 0.2 * noise(p * 0.8)) + ripple * 0.12, wet);
	ALBEDO = c * (0.9 + 0.2 * hash(p) * (1.0 - wet));
	EMISSION = fk.rgb * f * fk.a * (1.0 - wet);
	ROUGHNESS = mix(0.95, 0.25, wet);
}
