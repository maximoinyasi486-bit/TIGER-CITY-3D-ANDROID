extends RefCounted
class_name TigerPBRMaterialLibrary
## Creates physically based materials from conventional texture sets.
## Expected maps: *_albedo, *_normal, *_roughness, *_metallic, *_ao.

const QualityProfile = preload("res://scripts/pbr_quality_profile.gd")

static func create_material(texture_prefix: String, requested_tier: int = QualityProfile.TextureTier.AUTO, tiling: Vector3 = Vector3.ONE) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.uv1_triplanar = true
	material.uv1_scale = tiling
	material.roughness = 0.85
	material.metallic = 0.0
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_assign_texture(material, "albedo_texture", texture_prefix + "_albedo.png", requested_tier)
	_assign_texture(material, "normal_texture", texture_prefix + "_normal.png", requested_tier)
	_assign_texture(material, "roughness_texture", texture_prefix + "_roughness.png", requested_tier)
	_assign_texture(material, "metallic_texture", texture_prefix + "_metallic.png", requested_tier)
	_assign_texture(material, "ao_texture", texture_prefix + "_ao.png", requested_tier)
	if material.normal_texture != null:
		material.normal_enabled = true
	if material.ao_texture != null:
		material.ao_enabled = true
	return material

static func _assign_texture(material: StandardMaterial3D, property_name: String, base_path: String, requested_tier: int) -> void:
	var selected_path := QualityProfile.texture_variant_path(base_path, requested_tier)
	if selected_path.is_empty():
		return
	var texture := load(selected_path) as Texture2D
	if texture != null:
		material.set(property_name, texture)
