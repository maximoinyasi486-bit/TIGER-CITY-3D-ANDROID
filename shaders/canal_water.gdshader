shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 deep_water : source_color = vec4(0.018, 0.20, 0.30, 1.0);
uniform vec4 shallow_water : source_color = vec4(0.035, 0.39, 0.52, 1.0);

varying vec3 canal_world_position;

void vertex() {
	canal_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = canal_world_position.xz;
	float t = TIME;
	float wave_a = sin(p.x * 0.72 + t * 1.35) * 0.5 + 0.5;
	float wave_b = sin(p.y * 1.08 - t * 0.92 + sin(p.x * 0.31)) * 0.5 + 0.5;
	float ripple = sin(p.x * 2.7 + p.y * 1.9 + t * 2.2) * 0.5 + 0.5;
	float pattern = clamp(wave_a * 0.42 + wave_b * 0.40 + ripple * 0.18, 0.0, 1.0);
	ALBEDO = mix(deep_water.rgb, shallow_water.rgb, pattern * 0.62);
	ROUGHNESS = 0.19;
	METALLIC = 0.0;
	SPECULAR = 0.82;
	float nx = cos(p.x * 1.2 + t * 1.1) * 0.035 + sin(p.y * 2.0 - t) * 0.018;
	float nz = cos(p.y * 1.4 - t * 0.9) * 0.035 + sin(p.x * 1.7 + t) * 0.018;
	NORMAL = normalize(vec3(nx, 1.0, nz));
}
