shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;

uniform vec4 deep_water : source_color = vec4(0.004, 0.055, 0.19, 1.0);
uniform vec4 mid_water : source_color = vec4(0.008, 0.22, 0.48, 1.0);
uniform vec4 shallow_water : source_color = vec4(0.025, 0.52, 0.66, 1.0);
uniform vec4 foam_color : source_color = vec4(0.72, 0.91, 0.94, 1.0);
uniform float wave_speed = 0.72;
uniform float wave_strength = 0.85;
uniform float wave_height = 0.34;

varying vec3 water_world_position;

void vertex() {
    water_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    vec2 p = water_world_position.xz;
    float t = TIME * wave_speed;
    float swell_a = sin(dot(p, normalize(vec2(0.82, 0.57))) * 0.105 - t * 1.35);
    float swell_b = sin(dot(p, normalize(vec2(-0.38, 0.92))) * 0.17 + t * 1.08);
    float ripple = sin(p.x * 0.72 + p.y * 0.44 - t * 2.6);
    VERTEX.y += (swell_a * 0.48 + swell_b * 0.36 + ripple * 0.16) * wave_height * wave_strength;
}

void fragment() {
    vec2 p = water_world_position.xz;
    float t = TIME * wave_speed;

    // Crossing swell trains and fine ripples animate independently across the ocean.
    float swell_a = sin(dot(p, normalize(vec2(0.82, 0.57))) * 0.105 - t * 1.35);
    float swell_b = sin(dot(p, normalize(vec2(-0.38, 0.92))) * 0.17 + t * 1.08);
    float ripple_a = sin(p.x * 0.72 + p.y * 0.44 - t * 2.6);
    float ripple_b = sin(p.y * 1.08 - p.x * 0.31 + t * 2.1);
    float swell = swell_a * 0.48 + swell_b * 0.32 + ripple_a * 0.12 + ripple_b * 0.08;

    float depth_mix = clamp(0.43 + swell * 0.30 * wave_strength, 0.08, 0.90);
    vec3 ocean_color = mix(deep_water.rgb, mid_water.rgb, depth_mix);
    ocean_color = mix(ocean_color, shallow_water.rgb, smoothstep(0.12, 0.82, swell) * 0.42);

    // Moving narrow highlights make wave travel readable even without specular lighting.
    float crest_a = sin(dot(p, normalize(vec2(0.82, 0.57))) * 0.31 - t * 2.0);
    float crest_b = sin(dot(p, normalize(vec2(-0.38, 0.92))) * 0.43 + t * 1.55);
    float foam = smoothstep(0.68, 0.96, crest_a * 0.58 + crest_b * 0.42);
    ALBEDO = mix(ocean_color, foam_color.rgb, foam * 0.32);
    EMISSION = ALBEDO * 0.22;
    ROUGHNESS = 0.82;
    METALLIC = 0.0;
}