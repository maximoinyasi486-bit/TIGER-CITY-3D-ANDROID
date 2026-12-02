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

static func apply_response(material: StandardMaterial3D, metallic: float, roughness: float, quality: String = "medium") -> void:
	if material == null:
		return
	var limits: Dictionary = QUALITY_LIMITS.get(quality, QUALITY_LIMITS["medium"])
	material.metallic = clampf(metallic, 0.0, 1.0)
	material.roughness = clampf(roughness, 0.04, 1.0)
	material.metallic_specular = minf(material.metallic_specular, float(limits["max_specular"]))
