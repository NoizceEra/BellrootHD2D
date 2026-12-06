shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled;
// Bellroot stream: hand-painted teal depths, flowing ribbon highlights and
// soft banks. No SCREEN_TEXTURE, depth samples, tessellation or extra passes.
uniform vec4 deep_tone : source_color = vec4(0.055, 0.21, 0.235, 1.0);
uniform vec4 shallow_tone : source_color = vec4(0.11, 0.35, 0.365, 1.0);
uniform vec4 sky_glint : source_color = vec4(0.54, 0.78, 0.73, 1.0);
uniform float wave_speed = 0.65;
uniform float foam_width = 0.10;
varying vec3 world;
varying vec2 river_uv;
float wave_noise(vec2 p) {
    return sin(p.x * 2.8 + sin(p.y * 1.7)) * 0.5 + sin(p.y * 4.1 - p.x * 1.8) * 0.5;
}
void vertex() {
    world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    river_uv = UV;
    // Low amplitude movement keeps the surface below the walkable crossings.
    VERTEX.y += sin(UV.y * 38.0 + TIME * wave_speed * 2.0 + UV.x * 9.0) * 0.013;
}
void fragment() {
    vec2 p = floor(world.xz * 20.0) / 20.0;
    float flow = TIME * wave_speed;
    float current = wave_noise(vec2(p.x * 1.5 + flow, p.y * 1.2 - flow));
    float detail = sin(p.y * 7.4 - flow * 3.0 + sin(p.x * 3.6 + flow)) * 0.5 + 0.5;
    float shaded = 0.20 + 0.60 * smoothstep(-1.2, 1.1, current);
    vec3 base = mix(deep_tone.rgb, shallow_tone.rgb, shaded);
    float streak = smoothstep(0.82, 0.97, detail) * smoothstep(0.2, 0.65, shaded);
    float bank = min(river_uv.x, 1.0 - river_uv.x);
    float foam = (1.0 - smoothstep(0.012, foam_width, bank)) *
        (0.3 + 0.7 * smoothstep(0.1, 0.85, detail));
    vec3 color = mix(base, sky_glint.rgb, streak * 0.20 + foam * 0.48);
    ALBEDO = color;
    EMISSION = sky_glint.rgb * (streak * 0.065 + foam * 0.08);
    ROUGHNESS = mix(0.38, 0.22, streak);
    METALLIC = 0.05;
}
