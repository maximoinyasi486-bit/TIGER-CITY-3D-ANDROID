shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float world_tiling = 0.115;
uniform sampler2D grass_albedo_tex : source_color, repeat_enable;
uniform sampler2D grass_normal_tex : hint_normal, repeat_enable;
uniform sampler2D dirt_albedo_tex : source_color, repeat_enable;
uniform sampler2D dirt_normal_tex : hint_normal, repeat_enable;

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
	vec3 grass_detail = texture(grass_albedo_tex, p).rgb;
	vec3 grass = grass_detail * vec3(0.76, 0.88, 0.62) * mix(0.78, 1.12, clamp(macro * 0.75 + detail * 0.35, 0.0, 1.0));
	grass *= mix(0.84, 1.16, fine_detail);
	float soil_grain = fbm(p * 4.5);
	vec3 soil = texture(dirt_albedo_tex, p * 0.82).rgb * vec3(0.96, 0.78, 0.60);
	soil *= mix(0.82, 1.12, noise2(p * 24.0));
	float rock_noise = fbm(p * 3.2 + 71.0);
	float strata = fbm(p * 1.15 + vec2(13.7, 4.2));
	float rock_noise = fbm(p * 3.2 + 71.0);
	vec3 rock = mix(vec3(0.105, 0.105, 0.10), vec3(0.43, 0.39, 0.33), rock_noise);
	rock *= mix(0.72, 1.16, strata);
	float cracks = smoothstep(0.42, 0.54, noise2(p * 11.0 + 18.0));
	rock *= mix(0.70, 1.15, cracks);
	vec3 weights = max(biome_weights, vec3(0.0));
	// Expose fractured stone on steep mountain faces while retaining grass and
	// red-earth blends on gentler slopes. The height-field normals drive this.
	float slope = 1.0 - clamp(abs(normalize(world_normal).y), 0.0, 1.0);
	float cliff = smoothstep(0.20, 0.62, slope);
	float altitude_rock = smoothstep(7.0, 34.0, world_position.y);
	float exposed_rock = clamp(max(cliff * 0.82, altitude_rock * 0.72), 0.0, 0.88);
	weights.b = max(weights.b, exposed_rock);
	weights.r *= 1.0 - exposed_rock * 0.78;
	weights.g *= 1.0 - exposed_rock * 0.48;
	weights /= max(dot(weights, vec3(1.0)), 0.001);
	ALBEDO = grass * weights.r + soil * weights.g + rock * weights.b;
	vec3 grass_n = texture(grass_normal_tex, p).rgb;
	vec3 dirt_n = texture(dirt_normal_tex, p * 0.82).rgb;
	vec3 blended_n = normalize(grass_n * weights.r + dirt_n * weights.g + vec3(0.5, 0.5, 1.0) * weights.b);
	NORMAL_MAP = blended_n;
	NORMAL_MAP_DEPTH = 0.65;
	float grain = mix(fine_detail, soil_grain, weights.g);
	ROUGHNESS = mix(0.92, 0.99, grain);
	METALLIC = 0.0;
	SPECULAR = 0.12;
	// Fine procedural surface relief catches sunlight and gives soil/stone a tactile read.
	float relief = (detail - 0.5) * 0.16 + (fine_detail - 0.5) * 0.06;
	NORMAL = normalize(NORMAL + vec3(dFdx(relief), 0.0, dFdy(relief)));
}
