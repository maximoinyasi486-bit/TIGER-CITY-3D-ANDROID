extends SceneTree

const PBR = preload("res://scripts/pbr_material_library.gd")

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		push_error("PBR MATERIAL TEST FAILED: " + message)
		quit(1)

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
	PBR.apply_response(steel, 2.0, -1.0, "low")
	_expect(steel.metallic == 1.0 and steel.roughness == 0.04, "response overrides must clamp out-of-range values")
	_expect(steel.metallic_specular <= 0.38, "low quality profile must cap specular cost")
	print("PBR MATERIAL TESTS: PASS (10 surface profiles, Android quality limits, water response and physical bounds)")
	quit(0)
