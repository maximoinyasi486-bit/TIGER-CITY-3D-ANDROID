extends RefCounted
## Shared PBR profiles and texture-channel wiring for Godot's metallic/roughness workflow.
## ORM convention: R = ambient occlusion, G = roughness, B = metallic.

const SURFACE_PROFILES := {
	"asphalt": {"metallic": 0.0, "roughness": 0.94, "specular": 0.18},
	"concrete": {"metallic": 0.0, "roughness": 0.88, "specular": 0.22},
	"stone": {"metallic": 0.0, "roughness": 0.92, "specular": 0.18},
	"painted_metal": {"metallic": 0.18, "roughness": 0.48, "specular": 0.42},
	"bare_metal": {"metallic": 0.82, "roughness": 0.28, "specular": 0.5},
	"glass": {"metallic": 0.12, "roughness": 0.14, "specular": 0.5},
	"water": {"metallic": 0.18, "roughness": 0.12, "specular": 0.5},
	"timber": {"metallic": 0.0, "roughness": 0.78, "specular": 0.24},
	"vegetation": {"metallic": 0.0, "roughness": 0.96, "specular": 0.12},
	"hull_paint": {"metallic": 0.28, "roughness": 0.32, "specular": 0.48}
}
const QUALITY_LIMITS := {
	"low": {"max_specular": 0.38},
	"medium": {"max_specular": 0.5},
	"high": {"max_specular": 0.58}
}

static func create_material(surface: String, tint: Color = Color.WHITE, quality: String = "medium") -> StandardMaterial3D:
	var profile: Dictionary = SURFACE_PROFILES.get(surface, SURFACE_PROFILES["concrete"])
	var limits: Dictionary = QUALITY_LIMITS.get(quality, QUALITY_LIMITS["medium"])
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.metallic = clampf(float(profile["metallic"]), 0.0, 1.0)
	material.roughness = clampf(float(profile["roughness"]), 0.04, 1.0)
	material.metallic_specular = minf(float(profile["specular"]), float(limits["max_specular"]))
	material.uv1_triplanar = true
	material.uv1_scale = Vector3(1.8, 1.8, 1.8)
	if surface == "water":
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color.a = minf(material.albedo_color.a, 0.82)
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material

static func apply_texture_maps(material: StandardMaterial3D, albedo: Texture2D = null, normal: Texture2D = null, orm: Texture2D = null, normal_scale: float = 0.5) -> void:
	if material == null:
		return
	if albedo != null:
		material.albedo_texture = albedo
	if normal != null:
		material.normal_enabled = true
		material.normal_texture = normal
		material.normal_scale = clampf(normal_scale, 0.0, 2.0)
	if orm != null:
		material.ao_enabled = true
		material.ao_texture = orm
		material.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		material.roughness_texture = orm
		material.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		material.metallic_texture = orm
		material.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE

static func create_orm_texture(surface: String, size: int = 128, seed_value: int = 17) -> ImageTexture:
	var profiles := {
		"asphalt": Vector3(0.80, 0.94, 0.0),
		"vegetation": Vector3(0.72, 0.97, 0.0),
		"dirt": Vector3(0.74, 0.93, 0.0),
		"concrete": Vector3(0.82, 0.88, 0.0),
		"bare_metal": Vector3(0.92, 0.28, 0.82),
		"painted_metal": Vector3(0.86, 0.48, 0.18),
		"hull_paint": Vector3(0.88, 0.34, 0.28),
		"glass": Vector3(0.96, 0.14, 0.12)
	}
	var profile: Vector3 = profiles.get(surface, profiles["concrete"])
	var resolution := clampi(size, 16, 512)
	var broad_noise := FastNoiseLite.new()
	broad_noise.seed = seed_value
	broad_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	broad_noise.frequency = 0.055
	broad_noise.fractal_octaves = 3
	var fine_noise := FastNoiseLite.new()
	fine_noise.seed = seed_value + 7919
	fine_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	fine_noise.frequency = 0.19
	var image := Image.create(resolution, resolution, false, Image.FORMAT_RGBA8)
	for y in resolution:
		for x in resolution:
			var broad := broad_noise.get_noise_2d(float(x), float(y))
			var fine := fine_noise.get_noise_2d(float(x), float(y))
			var ao := clampf(profile.x + broad * 0.11 + fine * 0.045, 0.0, 1.0)
			var roughness := clampf(profile.y + broad * 0.045 + fine * 0.02, 0.04, 1.0)
			var metallic := clampf(profile.z + fine * 0.006, 0.0, 1.0)
			image.set_pixel(x, y, Color(ao, roughness, metallic, 1.0))
	return ImageTexture.create_from_image(image)

static func create_normal_texture(size: int = 128, seed_value: int = 31, strength: float = 0.35) -> ImageTexture:
	var resolution := clampi(size, 16, 512)
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.075
	noise.fractal_octaves = 3
	var heights := PackedFloat32Array()
	heights.resize(resolution * resolution)
	for y in resolution:
		for x in resolution:
			heights[y * resolution + x] = noise.get_noise_2d(float(x), float(y))
	var image := Image.create(resolution, resolution, false, Image.FORMAT_RGBA8)
	var normal_strength := clampf(strength, 0.0, 2.0)
	for y in resolution:
		for x in resolution:
			var left := heights[y * resolution + posmod(x - 1, resolution)]
			var right := heights[y * resolution + posmod(x + 1, resolution)]
			var up := heights[posmod(y - 1, resolution) * resolution + x]
			var down := heights[posmod(y + 1, resolution) * resolution + x]
			var normal := Vector3((left - right) * normal_strength, (up - down) * normal_strength, 1.0).normalized()
			image.set_pixel(x, y, Color(normal.x * 0.5 + 0.5, normal.y * 0.5 + 0.5, normal.z * 0.5 + 0.5, 1.0))
	return ImageTexture.create_from_image(image)

static func apply_response(material: StandardMaterial3D, metallic: float, roughness: float, quality: String = "medium") -> void:
	if material == null:
		return
	var limits: Dictionary = QUALITY_LIMITS.get(quality, QUALITY_LIMITS["medium"])
	material.metallic = clampf(metallic, 0.0, 1.0)
	material.roughness = clampf(roughness, 0.04, 1.0)
	material.metallic_specular = minf(material.metallic_specular, float(limits["max_specular"]))
