extends RefCounted
## Loads the CC0 coastal release assets and normalizes their bounds for grid placement.
## Source provenance and licenses are recorded in assets/models/coastal_assets/TIGER_CITY_3D_Assets.

const ASSET_PATHS := {
	"ocean_wave_tile": "res://assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Ocean/ocean-wave-tile.glb",
	"canal_tile": "res://assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Canal/venice_canal_tile.glb",
	"beach_strip": "res://assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Coast/beach-with-waves-strip.glb",
	"container_gantry_crane": "res://assets/models/coastal_assets/TIGER_CITY_3D_Assets/Sourced_Models/Port/container-gantry-crane.glb",
	"lighthouse": "res://assets/models/coastal_assets/TIGER_CITY_3D_Assets/Waterfront/Lighthouse/lighthouse.glb",
	"cargo_ship": "res://assets/models/coastal_assets/TIGER_CITY_3D_Assets/Waterfront/Ships/cargo_ship.glb",
	"wooden_pier": "res://assets/models/coastal_assets/TIGER_CITY_3D_Assets/Coastal_Area/Harbor/modular_wooden_pier/modular_wooden_pier_1k.gltf",
	"ocean_buoy": "res://assets/models/coastal_assets/TIGER_CITY_3D_Assets/Coastal_Area/Harbor/ocean_buoy/ocean_buoy_1k.gltf",
	"overhead_crane": "res://assets/models/coastal_assets/TIGER_CITY_3D_Assets/Coastal_Area/Port/overhead_crane/overhead_crane_1k.gltf",
	"shoreline_rocks": "res://assets/models/coastal_assets/TIGER_CITY_3D_Assets/Coastal_Area/Shoreline/sand_rocks_small_01/sand_rocks_small_01_1k.gltf"
}

## Returns only the imported beach-sand PBR material. Water, foam and vegetation
## meshes from the source GLB are deliberately never added to the live scene.
static func beach_sand_material() -> Material:
	var path := str(ASSET_PATHS.get("beach_strip", ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		push_error("Beach sand source model is missing: " + path)
		return null
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("Beach sand source did not import as a PackedScene: " + path)
		return null
	var instance := packed.instantiate()
	if instance == null:
		push_error("Beach sand source could not be instantiated")
		return null
	var material := _find_beach_sand_material(instance)
	instance.free()
	if material == null:
		push_error("Beach sand mesh/material was not found in the coastal GLB")
		return null
	return material.duplicate(true) as Material

static func _find_beach_sand_material(node: Node) -> Material:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if str(mesh_instance.name).to_lower() == "beach sand" and mesh_instance.mesh != null:
			if mesh_instance.material_override != null:
				return mesh_instance.material_override
			if mesh_instance.mesh.get_surface_count() > 0:
				return mesh_instance.get_active_material(0)
	for child in node.get_children():
		var found := _find_beach_sand_material(child)
		if found != null:
			return found
	return null

static func has_asset(kind: String) -> bool:
	var path := str(ASSET_PATHS.get(kind, ""))
	return not path.is_empty() and ResourceLoader.exists(path)

static func instantiate_asset(kind: String) -> Node3D:
	var path := str(ASSET_PATHS.get(kind, ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		push_error("Coastal asset is missing: " + kind + " (" + path + ")")
		return null
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("Coastal asset did not import as a PackedScene: " + path)
		return null
	return packed.instantiate() as Node3D

static func _accumulate_bounds(node: Node, parent_transform: Transform3D, result: Dictionary) -> void:
	var current_transform := parent_transform
	if node is Node3D:
		current_transform = parent_transform * (node as Node3D).transform
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			var bounds: AABB = current_transform * mesh_instance.get_aabb()
			if bool(result.get("has_bounds", false)):
				var previous_bounds: AABB = result["bounds"]
				result["bounds"] = previous_bounds.merge(bounds)
			else:
				result["bounds"] = bounds
				result["has_bounds"] = true
	for child in node.get_children():
		_accumulate_bounds(child, current_transform, result)

## Fit the model's largest horizontal dimension to a requested world-space extent.
## The model is centered on X/Z and its lowest mesh point rests at local Y=0.
static func fit_model(model: Node3D, target_extent: float) -> float:
	if model == null or target_extent <= 0.0:
		return 0.0
	var result := {"has_bounds": false, "bounds": AABB()}
	_accumulate_bounds(model, Transform3D.IDENTITY, result)
	if not bool(result.has_bounds):
		return 0.0
	var bounds: AABB = result.bounds
	var horizontal_extent := maxf(bounds.size.x, bounds.size.z)
	if horizontal_extent <= 0.0001:
		return 0.0
	var factor := target_extent / horizontal_extent
	model.scale *= factor
	model.position += Vector3(-bounds.get_center().x * factor, -bounds.position.y * factor, -bounds.get_center().z * factor)
	return factor

static func add_asset(parent: Node3D, kind: String, target_extent: float, vertical_offset: float = 0.0) -> Node3D:
	var model := instantiate_asset(kind)
	if model == null:
		return null
	if fit_model(model, target_extent) <= 0.0:
		model.free()
		push_error("Coastal asset has no usable horizontal mesh bounds: " + kind)
		return null
	model.position.y += vertical_offset
	model.name = "Coastal_" + kind
	parent.add_child(model)
	return model
