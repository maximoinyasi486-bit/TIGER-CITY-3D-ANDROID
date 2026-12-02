shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 deep_water : source_color = vec4(0.006, 0.075, 0.19, 1.0);
uniform vec4 mid_water : source_color = vec4(0.012, 0.25, 0.42, 1.0);
uniform vec4 shallow_water : source_color = vec4(0.035, 0.48, 0.58, 1.0);
uniform vec4 foam_color : source_color = vec4(0.58, 0.82, 0.84, 1.0);
uniform float wave_speed = 0.72;
uniform float wave_strength = 0.72;

varying vec3 water_world_position;

void vertex() {
    water_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec2 p = water_world_position.xz;
    float t = TIME * wave_speed;

    // Several crossing wave trains create continuously moving ocean swells.
    float swell_a = sin(dot(p, normalize(vec2(0.82, 0.57))) * 0.105 - t * 1.35);
    float swell_b = sin(dot(p, normalize(vec2(-0.38, 0.92))) * 0.17 + t * 1.08);
    float ripple_a = sin(p.x * 0.72 + p.y * 0.44 - t * 2.6);
    float ripple_b = sin(p.y * 1.08 - p.x * 0.31 + t * 2.1);
    float swell = swell_a * 0.48 + swell_b * 0.32 + ripple_a * 0.12 + ripple_b * 0.08;

    // Keep the sea visibly blue at every phase; shallow turquoise appears near crests.
    float depth_mix = clamp(0.48 + swell * 0.24 * wave_strength, 0.12, 0.88);
    vec3 ocean_color = mix(deep_water.rgb, mid_water.rgb, depth_mix);
    ocean_color = mix(ocean_color, shallow_water.rgb, smoothstep(0.28, 0.92, swell) * 0.34);

    float crest_a = sin(dot(p, normalize(vec2(0.82, 0.57))) * 0.31 - t * 2.0);
    float crest_b = sin(dot(p, normalize(vec2(-0.38, 0.92))) * 0.43 + t * 1.55);
    float foam = smoothstep(0.76, 0.98, crest_a * 0.58 + crest_b * 0.42);
    ALBEDO = mix(ocean_color, foam_color.rgb, foam * 0.20);

    float nx = (cos(p.x * 0.72 + p.y * 0.44 - t * 2.6) * 0.075
        + cos(p.y * 1.08 - p.x * 0.31 + t * 2.1) * 0.045) * wave_strength;
    float nz = (cos(p.y * 1.08 - p.x * 0.31 + t * 2.1) * 0.075
        - cos(p.x * 0.72 + p.y * 0.44 - t * 2.6) * 0.045) * wave_strength;
    NORMAL = normalize(vec3(nx, 1.0, nz));

    ROUGHNESS = 0.24;
    METALLIC = 0.0;
    SPECULAR = 0.72;
}
