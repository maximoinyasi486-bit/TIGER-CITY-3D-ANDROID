shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;

uniform vec4 deep_water : source_color = vec4(0.004, 0.055, 0.19, 1.0);
uniform vec4 mid_water : source_color = vec4(0.008, 0.22, 0.48, 1.0);
uniform vec4 shallow_water : source_color = vec4(0.025, 0.52, 0.66, 1.0);
uniform float wave_speed = 0.62;
uniform float wave_strength = 1.0;
uniform float wave_height = 0.68;

varying vec3 water_world_position;

float ocean_swell(vec2 p, float t) {
    // Long, gently rolling wave trains with different directions and speeds.
    float long_a = dot(p, normalize(vec2(0.86, 0.50))) * 0.027 - t * 0.82;
    float long_b = dot(p, normalize(vec2(-0.31, 0.95))) * 0.043 + t * 0.59;
    float long_c = dot(p, normalize(vec2(0.98, -0.19))) * 0.061 - t * 1.07;
    return sin(long_a) * 0.54 + sin(long_b) * 0.30 + sin(long_c) * 0.16;
}

void vertex() {
    water_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    float swell = ocean_swell(water_world_position.xz, TIME * wave_speed);
    VERTEX.y += swell * wave_height * wave_strength;
}

void fragment() {
    vec2 p = water_world_position.xz;
    float swell = ocean_swell(p, TIME * wave_speed);

    // No foam, whitecaps, shoreline speckles or intersecting stripe masks.
    // Broad blue-to-turquoise gradients make the moving long swells readable.
    float body = clamp(0.52 + swell * 0.34, 0.12, 0.92);
    vec3 water_color = mix(deep_water.rgb, mid_water.rgb, body);
    float lifted_swell = smoothstep(0.12, 0.78, swell);
    water_color = mix(water_color, shallow_water.rgb, lifted_swell * 0.30);

    // A soft, wide crest sheen adds shape without creating white foam.
    float crest_sheen = smoothstep(0.48, 0.94, swell) * 0.10;
    water_color = mix(water_color, shallow_water.rgb, crest_sheen);

    ALBEDO = water_color;
    EMISSION = water_color * 0.08;
    ROUGHNESS = 0.42;
    METALLIC = 0.0;
}
