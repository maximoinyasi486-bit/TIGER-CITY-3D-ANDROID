shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;

uniform vec4 deep_water : source_color = vec4(0.004, 0.055, 0.19, 1.0);
uniform vec4 mid_water : source_color = vec4(0.008, 0.22, 0.48, 1.0);
uniform vec4 shallow_water : source_color = vec4(0.025, 0.52, 0.66, 1.0);
uniform vec4 foam_color : source_color = vec4(0.82, 0.94, 0.96, 1.0);
uniform float wave_speed = 0.78;
uniform float wave_strength = 1.0;
uniform float wave_height = 0.52;

varying vec3 water_world_position;

float coast_line(float x) {
    return 222.0
        + sin(x * 0.0082 + 0.7) * 24.0
        + sin(x * 0.021 + 1.9) * 10.0
        + sin(x * 0.057 - 0.4) * 3.0;
}

void vertex() {
    water_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    vec2 p = water_world_position.xz;
    float t = TIME * wave_speed;
    float phase_a = dot(p, normalize(vec2(0.82, 0.57))) * 0.072 - t * 1.18;
    float phase_b = dot(p, normalize(vec2(-0.38, 0.92))) * 0.112 + t * 0.86;
    float phase_c = dot(p, normalize(vec2(0.96, -0.28))) * 0.19 - t * 1.55;
    float swell = sin(phase_a) * 0.52 + sin(phase_b) * 0.32 + sin(phase_c) * 0.16;
    VERTEX.y += swell * wave_height * wave_strength;
}

void fragment() {
    vec2 p = water_world_position.xz;
    float t = TIME * wave_speed;
    float phase_a = dot(p, normalize(vec2(0.82, 0.57))) * 0.072 - t * 1.18;
    float phase_b = dot(p, normalize(vec2(-0.38, 0.92))) * 0.112 + t * 0.86;
    float phase_c = dot(p, normalize(vec2(0.96, -0.28))) * 0.19 - t * 1.55;
    float swell = sin(phase_a) * 0.52 + sin(phase_b) * 0.32 + sin(phase_c) * 0.16;

    // Continuous broad color bands follow the same travelling swell phases.
    float depth = clamp(0.56 + swell * 0.23, 0.18, 0.88);
    vec3 water_color = mix(deep_water.rgb, mid_water.rgb, depth);
    water_color = mix(water_color, shallow_water.rgb, smoothstep(0.42, 0.92, swell) * 0.22);

    // White foam is a connected, moving crest highlight rather than scattered dots.
    float crest_a = smoothstep(0.965, 0.998, sin(phase_a + 0.55));
    float crest_b = smoothstep(0.972, 0.999, sin(phase_b - 0.35));
    float crest_foam = max(crest_a, crest_b) * 0.34;

    // A narrow broken surf line follows the curved shoreline and pulses with the waves.
    float shoreline_distance = p.y - (coast_line(p.x) + 12.0);
    float shore_band = 1.0 - smoothstep(0.7, 3.4, shoreline_distance);
    float shore_pulse = 0.62 + 0.24 * sin(p.x * 0.115 - t * 2.1 + sin(p.x * 0.035));
    float shore_foam = shore_band * shore_pulse * 0.62;

    float foam = clamp(max(crest_foam, shore_foam), 0.0, 0.48);
    ALBEDO = mix(water_color, foam_color.rgb, foam);
    EMISSION = water_color * 0.10;
    ROUGHNESS = 0.34;
    METALLIC = 0.0;
}
