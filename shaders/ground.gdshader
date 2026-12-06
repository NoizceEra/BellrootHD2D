shader_type spatial;
// Painterly ground: two tones blended by world noise, with flecks of a third.
uniform vec3 a : source_color;
uniform vec3 b : source_color;
uniform vec3 fleck : source_color;
uniform float fleck_amount = 0.03;
uniform float sparkle = 0.0;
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
	float n = noise(p * 0.22) * 0.65 + noise(p * 0.9) * 0.35;
	vec3 c = mix(a, b, smoothstep(0.35, 0.68, n));
	c *= 0.9 + 0.2 * hash(p);
	float f = step(1.0 - fleck_amount, hash(p + 7.0)) * step(0.45, noise(p * 0.4 + 3.0));
	ALBEDO = mix(c, fleck, f);
	EMISSION = fleck * f * sparkle;
	ROUGHNESS = 0.95;
}
