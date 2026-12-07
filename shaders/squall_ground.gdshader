shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, shadows_disabled;

uniform float wind_age = 0.0;
uniform float fade = 0.0;
uniform float pulse_age = 10.0;
uniform float deep_winter : hint_range(0.0, 1.0) = 0.0;

float spoke_stamp(vec2 p, float distance_to_core) {
	float angle = atan(p.y, p.x + 0.00001);
	float wedge = abs(sin(angle * 3.0));
	float spine = (1.0 - smoothstep(0.025, 0.060, wedge)) *
		smoothstep(0.13, 0.25, distance_to_core) *
		(1.0 - smoothstep(0.67, 0.86, distance_to_core));
	float teeth = (1.0 - smoothstep(0.015, 0.07, abs(wedge - (0.95 - distance_to_core) * 1.7))) *
		smoothstep(0.29, 0.48, distance_to_core) *
		(1.0 - smoothstep(0.57, 0.66, distance_to_core));
	return max(spine, teeth * 0.66);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	float inside = 1.0 - smoothstep(0.81, 0.99, d);
	float angle = atan(p.y, p.x + 0.00001);
	float edge_line = (1.0 - smoothstep(0.006, 0.032, abs(d - 0.961))) *
		(0.6 + 0.4 * sin(angle * 18.0 + 0.7) * sin(angle * 18.0 + 0.7));
	float streak = sin(p.y * 31.0 - p.x * 7.2 + sin(p.x * 10.0 - wind_age * 3.0) * 1.5);
	float drift = inside * (0.07 + 0.10 * max(0.0, streak));
	float pulse_radius = mix(0.12, 0.98, clamp(pulse_age / 0.29, 0.0, 1.0));
	float pulse = (1.0 - smoothstep(0.025, 0.12, abs(d - pulse_radius))) *
		(1.0 - smoothstep(0.10, 0.34, pulse_age)) * inside;
	float stamp = spoke_stamp(p, d) * (0.13 + deep_winter * 0.16 + pulse * 0.16);
	vec3 shade = mix(vec3(0.31, 0.63, 0.78), vec3(0.42, 0.50, 0.84), deep_winter);
	ALBEDO = mix(shade, vec3(0.74, 0.95, 1.0), clamp(stamp * 2.0 + edge_line + pulse, 0.0, 1.0));
	ALPHA = min(0.59, (drift + edge_line * 0.43 + stamp + pulse * 0.25) * fade);
}
