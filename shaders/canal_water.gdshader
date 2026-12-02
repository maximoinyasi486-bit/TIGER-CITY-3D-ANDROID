shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;

uniform vec4 deep_water : source_color = vec4(0.004, 0.055, 0.19, 1.0);
uniform vec4 mid_water : source_color = vec4(0.008, 0.22, 0.48, 1.0);
uniform vec4 shallow_water : source_color = vec4(0.025, 0.52, 0.66, 1.0);
uniform float wave_speed = 0.9;
uniform float wave_strength = 1.0;
uniform float wave_height = 0.62;

varying vec3 water_world_position;

void vertex() {
    water_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    vec2 p = water_world_position.xz;
    float t = TIME * wave_speed;
    float swell_a = sin(dot(p, normalize(vec2(0.82, 0.57))) * 0.090 - t * 1.25);
    float swell_b = sin(dot(p, normalize(vec2(-0.38, 0.92))) * 0.135 + t * 0.92);
    float rolling = sin(p.x * 0.19 + p.y * 0.11 - t * 1.7);
    VERTEX.y += (swell_a * 0.52 + swell_b * 0.33 + rolling * 0.15) * wave_height * wave_strength;
}

void fragment() {
    vec2 p = water_world_position.xz;
    float t = TIME * wave_speed;
    float swell_a = sin(dot(p, normalize(vec2(0.82, 0.57))) * 0.090 - t * 1.25);
    float swell_b = sin(dot(p, normalize(vec2(-0.38, 0.92))) * 0.135 + t * 0.92);
    float rolling = sin(p.x * 0.19 + p.y * 0.11 - t * 1.7);
    float combined = swell_a * 0.52 + swell_b * 0.33 + rolling * 0.15;

    vec3 water_color = mix(deep_water.rgb, mid_water.rgb, 0.58 + combined * 0.20);
    water_color = mix(water_color, shallow_water.rgb, smoothstep(0.25, 0.95, combined) * 0.24);

    // Broad moving blue highlights form continuous wave bands, not isolated white foam speckles.
    float crest = max(swell_a, swell_b);
    float wave_band = smoothstep(0.42, 0.78, crest);
    ALBEDO = mix(water_color, vec3(0.12, 0.48, 0.70), wave_band * 0.30);
    EMISSION = ALBEDO * 0.16;
    ROUGHNESS = 0.30;
    METALLIC = 0.0;
}
