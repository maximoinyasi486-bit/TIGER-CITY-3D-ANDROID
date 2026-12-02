shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

uniform vec4 deep_water : source_color = vec4(0.004, 0.055, 0.19, 1.0);
uniform vec4 mid_water : source_color = vec4(0.008, 0.22, 0.48, 1.0);
uniform vec4 shallow_water : source_color = vec4(0.025, 0.52, 0.66, 1.0);
uniform float wave_speed = 0.62;
uniform float wave_strength = 1.0;
uniform float wave_height = 1.65;

varying vec3 water_world_position;

float ocean_swell(vec2 p, float t) {
    // Crossing, long-period swell trains plus small secondary rollers. No foam.
    float phase_a = dot(p, normalize(vec2(0.86, 0.50))) * 0.027 - t * 0.82;
    float phase_b = dot(p, normalize(vec2(-0.31, 0.95))) * 0.043 + t * 0.59;
    float phase_c = dot(p, normalize(vec2(0.98, -0.19))) * 0.061 - t * 1.07;
    float phase_d = dot(p, normalize(vec2(0.42, -0.91))) * 0.092 + t * 0.73;
    float phase_e = dot(p, normalize(vec2(-0.77, -0.64))) * 0.135 - t * 1.21;
    return sin(phase_a) * 0.43
        + sin(phase_b) * 0.27
        + sin(phase_c) * 0.15
        + sin(phase_d) * 0.10
        + sin(phase_e) * 0.05;
}

void vertex() {
    water_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    float swell = ocean_swell(water_world_position.xz, TIME * wave_speed);
    VERTEX.y += swell * wave_height * wave_strength;
}

void fragment() {
    vec2 p = water_world_position.xz;
    float t = TIME * wave_speed;
    float swell = ocean_swell(p, t);

    // Derive a continuous normal from the same traveling surface field.
    // This avoids flat, faceted tile highlights and makes each swell readable.
    const float sample_span = 0.85;
    float height_x = ocean_swell(p + vec2(sample_span, 0.0), t);
    float height_z = ocean_swell(p + vec2(0.0, sample_span), t);
    float slope_x = (height_x - swell) * wave_height * wave_strength / sample_span;
    float slope_z = (height_z - swell) * wave_height * wave_strength / sample_span;
    vec3 world_normal = normalize(vec3(-slope_x, 1.0, -slope_z));
    NORMAL = normalize((VIEW_MATRIX * vec4(world_normal, 0.0)).xyz);

    // Blue body shading follows the traveling swells; no foam or grid masks.
    float body = clamp(0.50 + swell * 0.66, 0.06, 0.96);
    vec3 water_color = mix(deep_water.rgb, mid_water.rgb, body);
    float crest_light = smoothstep(0.34, 0.82, swell);
    water_color = mix(water_color, shallow_water.rgb, crest_light * 0.38);

    ALBEDO = water_color;
    ROUGHNESS = 0.20;
    METALLIC = 0.0;
    SPECULAR = 0.88;
}
