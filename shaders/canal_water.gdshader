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

// Smooth value noise creates irregular foam patches without intersecting wave stripes.
float hash_noise(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float value_noise(vec2 p) {
    vec2 cell = floor(p);
    vec2 local = fract(p);
    local = local * local * (3.0 - 2.0 * local);
    float a = hash_noise(cell);
    float b = hash_noise(cell + vec2(1.0, 0.0));
    float c = hash_noise(cell + vec2(0.0, 1.0));
    float d = hash_noise(cell + vec2(1.0, 1.0));
    return mix(mix(a, b, local.x), mix(c, d, local.x), local.y);
}

float foam_fbm(vec2 p) {
    float value = 0.0;
    float amplitude = 0.55;
    value += value_noise(p) * amplitude;
    p = p * 2.03 + vec2(13.7, 7.1);
    amplitude *= 0.5;
    value += value_noise(p) * amplitude;
    p = p * 2.01 + vec2(5.2, 19.3);
    amplitude *= 0.5;
    value += value_noise(p) * amplitude;
    return value / 0.9625;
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

    // Broad blue/turquoise shading follows the travelling swell.
    float depth = clamp(0.56 + swell * 0.23, 0.18, 0.88);
    vec3 water_color = mix(deep_water.rgb, mid_water.rgb, depth);
    water_color = mix(water_color, shallow_water.rgb, smoothstep(0.42, 0.92, swell) * 0.22);

    // Domain-warped multi-scale noise breaks foam into natural, moving patches.
    vec2 foam_domain = p * 0.038;
    vec2 warp = vec2(
        foam_fbm(foam_domain + vec2(3.1, t * 0.075)),
        foam_fbm(foam_domain + vec2(17.4, -t * 0.061))
    );
    float foam_pattern = foam_fbm(foam_domain + (warp - 0.5) * 1.8 + vec2(t * 0.045, -t * 0.032));
    float crest_energy = smoothstep(0.02, 0.62, swell);
    float crest_patches = smoothstep(0.61, 0.79, foam_pattern);
    float crest_foam = crest_energy * crest_patches * 0.48;

    // Broken, softly pulsing surf follows the curved coast instead of forming a solid line.
    float shoreline_distance = p.y - (coast_line(p.x) + 12.0);
    float shore_band = 1.0 - smoothstep(0.4, 4.8, shoreline_distance);
    float shore_pattern = foam_fbm(vec2(p.x * 0.052, shoreline_distance * 0.22) + vec2(t * 0.055, -t * 0.035));
    float shore_foam = shore_band * smoothstep(0.39, 0.67, shore_pattern) * 0.52;

    float foam = clamp(max(crest_foam, shore_foam), 0.0, 0.42);
    ALBEDO = mix(water_color, foam_color.rgb, foam);
    EMISSION = water_color * 0.10;
    ROUGHNESS = 0.34;
    METALLIC = 0.0;
}
