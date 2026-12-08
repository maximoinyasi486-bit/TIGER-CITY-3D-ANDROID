shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float world_tiling = 0.115;
uniform sampler2D grass_albedo_tex : source_color, repeat_enable;
uniform sampler2D grass_normal_tex : hint_normal, repeat_enable;
uniform sampler2D grass_orm_tex : repeat_enable;
uniform sampler2D dirt_albedo_tex : source_color, repeat_enable;
uniform sampler2D dirt_normal_tex : hint_normal, repeat_enable;
uniform sampler2D dirt_orm_tex : repeat_enable;

varying vec3 world_position;
varying vec3 biome_weights;
varying vec3 world_normal;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	float value = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 5; i++) {
		value += noise2(p) * amplitude;
		p *= 2.03;
		amplitude *= 0.5;
	}
	return value;
}
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	biome_weights = COLOR.rgb;
	world_normal = normalize((MODEL_NORMAL_MATRIX * NORMAL).xyz);
}
void fragment() {
	vec2 p = world_position.xz * world_tiling;
	float macro = fbm(p * 0.18);
	float detail = fbm(p * 2.6);
	float fine_detail = noise2(p * 18.0);
	float pebble_noise = fbm(p * 9.0 + 23.7);
	float grass_fleck = noise2(p * 31.0 + 9.2);
	vec3 grass_tex = texture(grass_albedo_tex, p * 1.35).rgb;
	vec3 grass = grass_tex * vec3(0.56, 0.70, 0.40);
	grass *= mix(0.62, 1.18, clamp(macro * 0.8 + detail * 0.5, 0.0, 1.0));
	grass *= mix(0.78, 1.13, fine_detail);
	grass *= mix(vec3(0.78, 0.83, 0.66), vec3(1.12, 1.04, 0.82), grass_fleck);
	vec3 dirt_tex = texture(dirt_albedo_tex, p * 0.92).rgb;
	float soil_grain = fbm(p * 4.5);
	vec3 soil = dirt_tex * vec3(0.88, 0.58, 0.34);
	soil *= mix(0.58, 1.28, noise2(p * 24.0 + 3.1));
	soil *= mix(vec3(0.82, 0.70, 0.56), vec3(1.18, 0.94, 0.70), soil_grain);
	float slope = 1.0 - clamp(abs(normalize(world_normal).y), 0.0, 1.0);
	vec2 rock_p = mix(p, vec2((world_position.x + world_position.z) * 0.7071, world_position.y) * world_tiling, smoothstep(0.2, 0.5, slope));
	float rock_noise = fbm(rock_p * 3.2 + 71.0);
	float strata = fbm(rock_p * 1.15 + vec2(13.7, 4.2));
	float fissures = noise2(rock_p * 15.0 + vec2(31.0, 7.0));
	vec3 rock = mix(vec3(0.105, 0.095, 0.082), vec3(0.48, 0.43, 0.36), rock_noise);
	rock *= mix(0.58, 1.22, strata);
	rock *= mix(0.68, 1.16, smoothstep(0.32, 0.72, fissures));
	rock *= mix(0.82, 1.12, pebble_noise);
	vec3 weights = max(biome_weights, vec3(0.0));
	float cliff = smoothstep(0.16, 0.52, slope);
	float altitude_rock = smoothstep(5.0, 28.0, world_position.y);
	float exposed_rock = clamp(max(cliff * 0.92, altitude_rock * 0.78), 0.0, 0.94);
	weights.b = max(weights.b, exposed_rock);
	weights.r *= 1.0 - exposed_rock * 0.84;
	weights.g *= 1.0 - exposed_rock * 0.58;
	weights /= max(dot(weights, vec3(1.0)), 0.001);
	ALBEDO = grass * weights.r + soil * weights.g + rock * weights.b;
	vec3 grass_n = texture(grass_normal_tex, p * 1.35).rgb;
	vec3 dirt_n = texture(dirt_normal_tex, p * 0.92).rgb;
	vec3 blended_n = normalize(grass_n * weights.r + dirt_n * weights.g + vec3(0.5, 0.5, 1.0) * weights.b);
	NORMAL_MAP = blended_n;
	NORMAL_MAP_DEPTH = 0.82;
	vec3 grass_orm = texture(grass_orm_tex, p * 1.35).rgb;
	vec3 dirt_orm = texture(dirt_orm_tex, p * 0.92).rgb;
	ROUGHNESS = clamp(grass_orm.g * weights.r + dirt_orm.g * weights.g + 0.96 * weights.b, 0.72, 1.0);
	METALLIC = 0.0;
	AO = clamp(grass_orm.r * weights.r + dirt_orm.r * weights.g + weights.b, 0.0, 1.0);
	SPECULAR = 0.10;
	float relief = (detail - 0.5) * 0.22 + (fine_detail - 0.5) * 0.09 + (pebble_noise - 0.5) * 0.05;
	NORMAL = normalize(NORMAL + vec3(dFdx(relief), 0.0, dFdy(relief)));
}
