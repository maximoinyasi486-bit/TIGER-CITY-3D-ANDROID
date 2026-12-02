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
    // Three broad, traveling swell trains. No foam masks or intersecting grid patterns.
    float phase_a = dot(p, normalize(vec2(0.86, 0.50))) * 0.027 - t * 0.82;
    float phase_b = dot(p, normalize(vec2(-0.31, 0.95))) * 0.043 + t * 0.59;
    float phase_c = dot(p, normalize(vec2(0.98, -0.19))) * 0.061 - t * 1.07;
    return sin(phase_a) * 0.54 + sin(phase_b) * 0.30 + sin(phase_c) * 0.16;
}

void vertex() {
    water_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    float swell = ocean_swell(water_world_position.xz, TIME * wave_speed);
    VERTEX.y += swell * wave_height * wave_strength;
}

void fragment() {
    vec2 p = water_world_position.xz;
    float swell = ocean_swell(p, TIME * wave_speed);

    // Broad, visible blue/turquoise bands follow the same moving swell as the mesh.
    float body = clamp(0.50 + swell * 0.72, 0.04, 0.98);
    vec3 water_color = mix(deep_water.rgb, mid_water.rgb, body);
    float lifted_swell = smoothstep(-0.02, 0.72, swell);
    water_color = mix(water_color, shallow_water.rgb, lifted_swell * 0.48);

    ALBEDO = water_color;
    ROUGHNESS = 0.24;
    METALLIC = 0.0;
    SPECULAR = 0.82;
}
