shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float world_tiling = 0.115;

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
	vec3 grass_dark = vec3(0.105, 0.155, 0.065);
	vec3 grass_light = vec3(0.245, 0.285, 0.115);
	vec3 grass = mix(grass_dark, grass_light, clamp(macro * 0.75 + detail * 0.35, 0.0, 1.0));
	grass *= mix(0.84, 1.16, fine_detail);
	float soil_grain = fbm(p * 4.5);
	vec3 soil = mix(vec3(0.19, 0.085, 0.038), vec3(0.39, 0.205, 0.095), soil_grain);
	soil *= mix(0.82, 1.12, noise2(p * 24.0));
	float rock_noise = fbm(p * 3.2 + 71.0);
	vec3 rock = mix(vec3(0.19, 0.185, 0.17), vec3(0.43, 0.405, 0.36), rock_noise);
	float cracks = smoothstep(0.42, 0.54, noise2(p * 11.0 + 18.0));
	rock *= mix(0.76, 1.12, cracks);
	vec3 weights = max(biome_weights, vec3(0.0));
	weights /= max(dot(weights, vec3(1.0)), 0.001);
	ALBEDO = grass * weights.r + soil * weights.g + rock * weights.b;
	float grain = mix(fine_detail, soil_grain, weights.g);
	ROUGHNESS = mix(0.92, 0.99, grain);
	METALLIC = 0.0;
	SPECULAR = 0.12;
	// Fine procedural surface relief catches sunlight and gives soil/stone a tactile read.
	float relief = (detail - 0.5) * 0.16 + (fine_detail - 0.5) * 0.06;
	NORMAL = normalize(NORMAL + vec3(dFdx(relief), 0.0, dFdy(relief)));
}
