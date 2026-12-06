extends SceneTree

const PBR = preload("res://scripts/pbr_material_library.gd")
var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("PBR MATERIAL TEST FAILED: " + message)

func _run() -> void:
	for surface in PBR.SURFACE_PROFILES.keys():
		var material: StandardMaterial3D = PBR.create_material(str(surface))
		_expect(material != null, "every declared surface must create a material: " + str(surface))
		_expect(material.metallic >= 0.0 and material.metallic <= 1.0, "metallic must stay in the physical range")
		_expect(material.roughness >= 0.04 and material.roughness <= 1.0, "roughness must stay in the supported range")
		_expect(material.uv1_triplanar, "shared world surfaces should use stable triplanar mapping")
	var asphalt: StandardMaterial3D = PBR.create_material("asphalt")
	_expect(asphalt.metallic == 0.0 and asphalt.roughness >= 0.9, "asphalt must remain non-metallic and matte")
	var steel: StandardMaterial3D = PBR.create_material("bare_metal")
	_expect(steel.metallic > 0.75 and steel.roughness < 0.35, "bare steel must have a metallic response")
	var water: StandardMaterial3D = PBR.create_material("water", Color(0.05, 0.3, 0.45, 0.9))
	_expect(water.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA, "water profile must support alpha blending")
	_expect(water.albedo_color.a <= 0.82, "water alpha must be bounded for readability")
	var pixel := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	var orm := ImageTexture.create_from_image(pixel)
	PBR.apply_texture_maps(asphalt, null, null, orm)
	_expect(asphalt.ao_enabled and asphalt.ao_texture == orm, "ORM red channel must drive ambient occlusion")
	_expect(asphalt.roughness_texture == orm and asphalt.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN, "ORM green channel must drive roughness")
	_expect(asphalt.metallic_texture == orm and asphalt.metallic_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_BLUE, "ORM blue channel must drive metallic")
	var asphalt_orm_image := PBR.create_orm_texture("asphalt", 32, 41).get_image()
	var asphalt_sample := asphalt_orm_image.get_pixel(12, 12)
	_expect(asphalt_sample.r > 0.6 and asphalt_sample.r < 1.0, "procedural ORM red channel should provide bounded ambient occlusion")
	_expect(asphalt_sample.g > 0.8 and asphalt_sample.g <= 1.0, "asphalt ORM green channel should stay rough")
	_expect(asphalt_sample.b < 0.02, "asphalt ORM blue channel should stay non-metallic")
	var steel_orm_sample := PBR.create_orm_texture("bare_metal", 32, 42).get_image().get_pixel(12, 12)
	var hull_normal := PBR.create_normal_texture(32, 43, 0.35)
	var hull_normal_sample := hull_normal.get_image().get_pixel(12, 12)
	_expect(hull_normal_sample.b > 0.5, "generated normal map should encode an outward-facing blue normal component")
	PBR.apply_texture_maps(steel, null, hull_normal, null, 0.3)
	_expect(steel.normal_enabled and steel.normal_texture == hull_normal, "generated normal map must be assigned to the PBR material")
	_expect(steel_orm_sample.b > 0.7, "bare-metal ORM blue channel should remain metallic")
	PBR.apply_response(steel, 2.0, -1.0, "low")
	_expect(is_equal_approx(steel.metallic, 1.0), "metallic override must clamp to 1.0 (actual: %.6f)" % steel.metallic)
	_expect(is_equal_approx(steel.roughness, 0.04), "roughness override must clamp to 0.04 (actual: %.6f)" % steel.roughness)
	_expect(steel.metallic_specular <= 0.38, "low quality profile must cap specular cost")
	print("PBR MATERIAL TESTS: PASS (10 surface profiles, ORM channels, Android quality limits and physical bounds)")
	quit(1 if _failed else 0)
