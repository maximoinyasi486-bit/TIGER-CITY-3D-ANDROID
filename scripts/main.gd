extends Node3D
## TIGER-CITY-3D — Android-first city builder for Godot 4.4.
## Procedural 3D city assets are generated at runtime; no placeholder cube-only city.
## Heavy traffic uses the repository-generated, material-batched articulated high-detail truck GLB asset; keep the asset import validated.
## Rail close-range assets include separately licensed detailed CC0 models; keep their provenance and categories intact.

const GRID := 4.0
const CITY_LIMIT := 96.0
const SAVE_PATH := "user://tiger_city_save.json"
const SAVE_VERSION := 5
const SAVE_TMP_PATH := "user://tiger_city_save.tmp"
const SAVE_BACKUP_PATH := "user://tiger_city_save.bak"
const CitySaveStore = preload("res://scripts/city_save_store.gd")
const RoadRouter = preload("res://scripts/road_router.gd")
const BusTransit = preload("res://scripts/bus_transit.gd")
const RailOperations = preload("res://scripts/rail_operations.gd")
const RailPassengers = preload("res://scripts/rail_passengers.gd")
const RailTimetable = preload("res://scripts/rail_timetable.gd")
const BuildingCatalog = preload("res://scripts/building_catalog.gd")
const MountainBuildingPlots = preload("res://scripts/mountain_building_plots.gd")
const PLOT_SIZE := 8.0
const PLOT_PRICE := 3500

const BUILD_COSTS := {
	"residential": 1200, "commercial": 1800, "industrial": 2200,
	"industrial_food": 2800, "industrial_brick": 3200, "industrial_modern": 4200,
	"industrial_steel": 5600, "industrial_warehouse": 3800, "industrial_depot": 4600,
	"industrial_workshop": 3400,
	"road": 120, "park": 650, "tree": 180,
	"power": 4200, "power_line": 220, "water": 3200, "clinic": 3800,
	"school": 3400, "police": 3600, "waste": 2800,
	"road_2lane": 180, "road_4lane": 320, "dirt_road": 80, "tunnel": 2400,
	"rail": 520, "drainage": 260, "harbor": 6500,
	"bridge": 900, "station": 4200, "skyscraper": 12000,
	"roundabout": 1400, "water_pipe": 220, "sewer": 240, "culvert": 480,
	"hospital": 6200, "school_campus": 5200, "fire_station": 4800, "water_tower": 3600,
	"sewage_plant": 5600, "wind_turbine": 5200, "container_crane": 4400,
	"excavator": 2800, "bus_stop": 900, "park_fountain": 1800, "power_transformer": 2400,
	"residential_midrise": 2800, "residential_highrise": 7200,
	"commercial_office": 5200, "mall": 9800, "industrial_advanced": 6800,
	"hotel": 10500, "stadium": 14500, "university": 11200,
	"museum": 13800, "airport": 22000, "solar_plant": 8200
}

var money := 25000
var population := 0
var jobs_available := 0
var employed_citizens := 0
var unemployed_citizens := 0
var employment_coverage := 100
var transit_coverage := 0
var income_per_minute := 0
var expenses_per_minute := 0
var city_happiness := 100
var power_coverage := 100
var water_coverage := 100
var sewer_coverage := 100
var service_label: Label
var current_mode := "residential"
var placement_armed := false
var move_selected_mode := false
var build_grid: GridContainer
var build_scroll: ScrollContainer
var industry_catalogue_active := false
var creative_mode := false
var city_items: Node3D
var camera_pivot: Node3D
var camera: Camera3D
var traffic: Array[Node3D] = []
var road_network: Dictionary = {}
var road_network_revision: int = 0
var bus_routes: Array[Dictionary] = []
var bus_fare_revenue: int = 0
var road_nodes: Dictionary = {}
var rail_network: Dictionary = {}
var rail_switch_routes: Dictionary = {}
var rail_signal_materials: Dictionary = {}
var rail_switch_mode := false
var rail_station_waiting: Dictionary = {}
var rail_fare_revenue: int = 0
var trains: Array[Node3D] = []
var ships: Array[Node3D] = []
var street_lights: Array[SpotLight3D] = []
var surface_texture_cache: Dictionary = {}
var terrain_broad_noise: FastNoiseLite
var terrain_ridge_noise: FastNoiseLite
var terrain_biome_noise: FastNoiseLite
var placed_items: Array[Dictionary] = []
var occupied: Dictionary = {}
var owned_plots: Dictionary = {}
var mountain_building_pads: Dictionary = {}
var plot_overlay: MeshInstance3D
var asphalt_material_cache: StandardMaterial3D
var city_control_panel: PanelContainer
var control_report_label: Label
var tax_rate_label: Label
var tax_rate_percent := 10
var selected_item_index := -1
var selected_item_panel: Label
var selected_area_marker: MeshInstance3D
var service_map_mode := "OFF"
var service_map_button: Button
var selected_upgrade_button: Button
var asset_preview_title: Label
var preview_subviewport: SubViewport
var status_label: Label
var money_label: Label
var population_label: Label
var mode_label: Label
var touch_start := Vector2.ZERO
var touch_moved := false
var touch_multi := false
var touch_points: Dictionary = {}
var pinch_distance := 0.0
var pinch_midpoint := Vector2.ZERO
var camera_dragging := false
var last_pointer := Vector2.ZERO
var autosave_elapsed := 0.0
var economy_elapsed := 0.0
var day_clock := 0.25
var sun: DirectionalLight3D
var world_environment: WorldEnvironment
var audio_manager: Node
var player_level := 1
var player_xp := 0
var mission_index := 0
var campaign_complete := false
var freight_deliveries := 0
var mission_label: Label
var level_label: Label
var mission_claim_button: Button
const MAX_LEVEL := 50
const MISSION_KINDS := ["residential", "road", "rail", "station", "commercial", "industrial", "park", "hospital", "freight_delivery", "road_4lane", "water_pipe", "sewer", "harbor", "bridge", "school", "fire_station", "skyscraper"]

const CITY_ASSET_SCENES := {
	"hospital": preload("res://assets/scenes/hospital.tscn"),
	"school": preload("res://assets/scenes/school.tscn"),
	"school_campus": preload("res://assets/scenes/school.tscn"),
	"police": preload("res://assets/scenes/police.tscn"),
	"fire_station": preload("res://assets/scenes/fire_station.tscn"),
	"water_tower": preload("res://assets/scenes/water_tower.tscn"),
	"sewage_plant": preload("res://assets/scenes/sewage_plant.tscn"),
	"wind_turbine": preload("res://assets/scenes/wind_turbine.tscn"),
	"container_crane": preload("res://assets/scenes/container_crane.tscn"),
	"excavator": preload("res://assets/scenes/excavator.tscn"),
	"bus_stop": preload("res://assets/scenes/bus_stop.tscn"),
	"park_fountain": preload("res://assets/scenes/park_fountain.tscn"),
	"power_transformer": preload("res://assets/scenes/power_transformer.tscn")
}

func _ready() -> void:
	# Android can synthesize mouse events from touch input. The game already
	# handles InputEventScreenTouch directly; allowing both streams can place
	# a building twice from one physical tap on some devices.
	Input.emulate_mouse_from_touch = false
	audio_manager = preload("res://scripts/audio_manager.gd").new()
	audio_manager.name = "AudioManager"
	add_child(audio_manager)
	_setup_environment()
	_setup_world()
	_setup_camera()
	_setup_ui()
	_create_traffic()
	_load_city()
	_create_trains()
	_refresh_stats()
	if is_instance_valid(level_label):
		level_label.text = "LEVEL %d / %d - XP %d" % [player_level, MAX_LEVEL, player_xp]
	_show_tigress_mission()

func _setup_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.27, 0.48)
	sky_material.sky_horizon_color = Color(0.72, 0.79, 0.84)
	sky_material.ground_bottom_color = Color(0.12, 0.15, 0.12)
	sky_material.ground_horizon_color = Color(0.35, 0.39, 0.32)
	environment.sky.sky_material = sky_material
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.76, 0.68)
	environment.ambient_light_energy = 0.48
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	# Atmospheric depth tuned for the mobile GL Compatibility renderer.
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.58, 0.68, 0.72)
	environment.fog_density = 0.00028
	environment.fog_sky_affect = 0.18
	environment.tonemap_exposure = 0.88
	world_environment = WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 0.95
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	add_child(sun)

func _setup_world() -> void:
	city_items = Node3D.new()
	city_items.name = "CityItems"
	add_child(city_items)
	_create_terrain_mesh()
	_create_terrain_rock_assets()
	_create_terrain_vegetation()
	# Do not place a fixed-height curb along the city perimeter: the terrain
	# is intentionally hilly there, so the old curb was buried in some places
	# and exposed as broken black/white shards in others.
	_initialize_starting_plots()
	_create_plot_overlay()
	_create_starting_roads()
	_create_starting_district()

func _make_terrain_texture() -> Texture2D:
	var image := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	var noise := FastNoiseLite.new()
	noise.seed = 731942
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.035
	noise.fractal_octaves = 4
	noise.fractal_gain = 0.52
	for y in 256:
		for x in 256:
			var n := noise.get_noise_2d(float(x), float(y))
			var fine := noise.get_noise_2d(float(x) * 3.1, float(y) * 3.1)
			var shade := clampf(0.88 + n * 0.12 + fine * 0.035, 0.68, 1.08)
			image.set_pixel(x, y, Color(shade, shade, shade, 1.0))
	return ImageTexture.create_from_image(image)


func _terrain_height(world_x: float, world_z: float) -> float:
	# Deliberate landscape zones: flat buildable basin, rolling foothills,
	# low valley corridors and distant mountain ridges.
	var radius := Vector2(world_x, world_z).length()
	var broad := terrain_broad_noise.get_noise_2d(world_x, world_z)
	var ridge := terrain_ridge_noise.get_noise_2d(world_x, world_z)
	var build_edge := smoothstep(42.0, 66.0, radius)
	var foothill := smoothstep(58.0, 104.0, radius)
	var mountain_belt := smoothstep(96.0, 148.0, radius)
	var valley_a := exp(-pow((world_x + 82.0) / 25.0, 2.0)) * exp(-pow((world_z - 4.0) / 112.0, 2.0))
	var valley_b := exp(-pow((world_z + 108.0) / 24.0, 2.0)) * exp(-pow((world_x - 20.0) / 112.0, 2.0))
	var valley_c := exp(-pow((world_x - 106.0) / 27.0, 2.0)) * exp(-pow((world_z + 28.0) / 92.0, 2.0))
	var rolling := (broad * 4.8 + ridge * 2.7) * foothill
	var mountain_ridge := (1.0 - absf(ridge)) * 20.0 + maxf(0.0, broad + 0.12) * 13.0
	var valley_cut := (valley_a + valley_b + valley_c) * 12.0
	# Fine-scale erosion and ridgeline breakup, fading out across the flat city basin.
	var erosion := terrain_ridge_noise.get_noise_2d(world_x * 1.55, world_z * 1.55) * 0.34
	var micro_relief := terrain_broad_noise.get_noise_2d(world_x * 3.0, world_z * 3.0) * 0.09
	return -0.16 + build_edge * (rolling + mountain_belt * mountain_ridge - valley_cut + (erosion + micro_relief) * foothill)

func _terrain_slope(point: Vector3) -> float:
	# Maximum local grade sampled around the plot, expressed as rise/run.
	var sample := 2.0
	var dx := (_terrain_height(point.x + sample, point.z) - _terrain_height(point.x - sample, point.z)) / (sample * 2.0)
	var dz := (_terrain_height(point.x, point.z + sample) - _terrain_height(point.x, point.z - sample)) / (sample * 2.0)
	return Vector2(dx, dz).length()

func _terrain_color(height: float, world_x: float, world_z: float) -> Color:
	# RGB channels are biome blend weights consumed by the terrain PBR shader:
	# R = grass, G = red earth/dirt, B = exposed rock.
	var radius := Vector2(world_x, world_z).length()
	var biome := terrain_biome_noise.get_noise_2d(world_x, world_z)
	var detail := terrain_ridge_noise.get_noise_2d(world_x * 2.6, world_z * 2.6)
	var soil_weight := clampf(0.16 + maxf(0.0, -biome) * 0.30 + maxf(0.0, detail) * 0.12, 0.0, 0.58)
	var rock_weight := clampf(maxf(0.0, (height - 4.0) / 24.0) * 0.58, 0.0, 0.78)
	if radius < 82.0:
		soil_weight = clampf(0.22 + absf(detail) * 0.18, 0.12, 0.48)
		rock_weight *= 0.12
	elif radius > 118.0:
		soil_weight = clampf(soil_weight + 0.12, 0.0, 0.68)
		rock_weight = maxf(rock_weight, clampf((radius - 118.0) / 80.0 * 0.42, 0.0, 0.48))
	if height > 14.0:
		rock_weight = maxf(rock_weight, clampf((height - 14.0) / 24.0 * 0.72, 0.0, 0.82))
	var grass_weight := maxf(0.04, 1.0 - soil_weight - rock_weight)
	var total := grass_weight + soil_weight + rock_weight
	return Color(grass_weight / total, soil_weight / total, rock_weight / total, 1.0)

func _create_terrain_mesh() -> void:
	# Triangulated height field: a flat central construction zone surrounded by dry hills and rocky ridges.
	terrain_broad_noise = FastNoiseLite.new()
	terrain_broad_noise.seed = 731942
	terrain_broad_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	terrain_broad_noise.frequency = 0.018
	terrain_broad_noise.fractal_octaves = 4
	terrain_ridge_noise = FastNoiseLite.new()
	terrain_ridge_noise.seed = 29481
	terrain_ridge_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	terrain_ridge_noise.frequency = 0.042
	terrain_biome_noise = FastNoiseLite.new()
	terrain_biome_noise.seed = 518207
	terrain_biome_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	terrain_biome_noise.frequency = 0.026
	terrain_biome_noise.fractal_octaves = 3
	const TERRAIN_HALF_SIZE := 210.0
	const TERRAIN_STEPS := 168
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(TERRAIN_STEPS):
		for x in range(TERRAIN_STEPS):
			var x0 := -TERRAIN_HALF_SIZE + float(x) * (TERRAIN_HALF_SIZE * 2.0 / float(TERRAIN_STEPS))
			var x1 := -TERRAIN_HALF_SIZE + float(x + 1) * (TERRAIN_HALF_SIZE * 2.0 / float(TERRAIN_STEPS))
			var z0 := -TERRAIN_HALF_SIZE + float(z) * (TERRAIN_HALF_SIZE * 2.0 / float(TERRAIN_STEPS))
			var z1 := -TERRAIN_HALF_SIZE + float(z + 1) * (TERRAIN_HALF_SIZE * 2.0 / float(TERRAIN_STEPS))
			var p00 := Vector3(x0, _terrain_height(x0, z0), z0)
			var p10 := Vector3(x1, _terrain_height(x1, z0), z0)
			var p01 := Vector3(x0, _terrain_height(x0, z1), z1)
			var p11 := Vector3(x1, _terrain_height(x1, z1), z1)
			for point in [p00, p01, p10, p10, p01, p11]:
				surface.set_color(_terrain_color(point.y, point.x, point.z))
				surface.set_uv(Vector2(point.x / 34.0, point.z / 34.0))
				surface.add_vertex(point)
	# Weld identical grid vertices before normal generation so hills and slopes
	# shade smoothly instead of looking like disconnected triangular panels.
	surface.index()
	surface.generate_normals()
	var terrain_mesh := surface.commit()
	var terrain := MeshInstance3D.new()
	terrain.name = "EarthTerrain_Hills_Mountains"
	terrain.mesh = terrain_mesh
	var terrain_material := ShaderMaterial.new()
	terrain_material.shader = preload("res://shaders/terrain_pbr.gdshader")
	terrain_material.set_shader_parameter("world_tiling", 0.115)
	terrain_material.set_shader_parameter("grass_albedo_tex", load("res://assets/textures/terrain/grass_albedo.jpg"))
	terrain_material.set_shader_parameter("grass_normal_tex", load("res://assets/textures/terrain/grass_normal.jpg"))
	terrain_material.set_shader_parameter("dirt_albedo_tex", load("res://assets/textures/terrain/dirt_albedo.jpg"))
	terrain_material.set_shader_parameter("dirt_normal_tex", load("res://assets/textures/terrain/dirt_normal.jpg"))
	terrain.material_override = terrain_material
	add_child(terrain)

func _create_terrain_rock_assets() -> void:
	# Separate low-poly rock outcrops dress the mountain foothills.
	var rock_positions := [
		Vector2(-112, -76), Vector2(-145, -24), Vector2(-126, 94),
		Vector2(-72, 142), Vector2(18, 150), Vector2(118, 104),
		Vector2(148, 28), Vector2(126, -92), Vector2(48, -154),
		Vector2(-58, -148), Vector2(-166, 52), Vector2(174, -54)
	]
	for index in rock_positions.size():
		var point: Vector2 = rock_positions[index]
		var outcrop := MeshInstance3D.new()
		outcrop.name = "RockOutcrop_%02d" % index
		var rock_mesh := SphereMesh.new()
		rock_mesh.radius = 1.0
		rock_mesh.height = 2.0
		rock_mesh.radial_segments = 9
		rock_mesh.rings = 5
		outcrop.mesh = rock_mesh
		var scale_factor := 2.8 + float(index % 4) * 0.85
		outcrop.scale = Vector3(scale_factor * 1.35, scale_factor * (1.1 + float(index % 3) * 0.35), scale_factor)
		outcrop.position = Vector3(point.x, _terrain_height(point.x, point.y) + outcrop.scale.y * 0.48, point.y)
		outcrop.rotation = Vector3(float(index % 3) * 0.13, float(index) * 0.71, float(index % 2) * 0.09)
		outcrop.material_override = _material(Color(0.39, 0.35, 0.30) if index % 2 == 0 else Color(0.48, 0.43, 0.36), 0.0, 0.98)
		add_child(outcrop)

func _create_terrain_vegetation() -> void:
	# Natural woodland belts on the outer hills; the central buildable district stays clear.
	for index in range(360):
		# Eight distinct woodland groves on outer slopes; keep the central buildable basin clear.
		var grove := index % 8
		var tree_in_grove := index / 8
		var grove_angle := float(grove) * TAU / 8.0 + 0.22 * sin(float(grove) * 1.7)
		var angle := grove_angle + sin(float(tree_in_grove) * 2.41) * 0.22
		var radius := 116.0 + float((tree_in_grove * 13 + grove * 7) % 31) - 15.0
		var x := cos(angle) * radius
		var z := sin(angle) * radius
		var tree_root := Node3D.new()
		tree_root.name = "HighlandTree_%02d" % index
		add_child(tree_root)
		tree_root.position = Vector3(x, _terrain_height(x, z), z)
		var size := 0.78 + float(index % 5) * 0.15
		_build_tree_at(tree_root, Vector3.ZERO, size)
		# Small scrub clusters break up the ground plane between larger trees.
		if index % 2 == 0:
			for shrub_index in range(3):
				var shrub := MeshInstance3D.new()
				var shrub_mesh := SphereMesh.new()
				shrub_mesh.radius = 0.42
				shrub_mesh.height = 0.55
				shrub_mesh.radial_segments = 7
				shrub_mesh.rings = 4
				shrub.mesh = shrub_mesh
				var offset_angle := angle + float(shrub_index) * 2.1
				var offset := Vector2(cos(offset_angle), sin(offset_angle)) * (2.0 + float(shrub_index) * 0.7)
				shrub.position = Vector3(offset.x, _terrain_height(x + offset.x, z + offset.y) - _terrain_height(x, z) + 0.18, offset.y)
				shrub.material_override = _material(Color(0.25, 0.34, 0.16) if shrub_index != 1 else Color(0.39, 0.38, 0.20), 0.0, 0.96)
				tree_root.add_child(shrub)

func _initialize_starting_plots() -> void:
	# A small 3x3 starter district is granted; all surrounding land must be purchased.
	for plot_x in range(10, 14):
		for plot_z in range(10, 13):
			owned_plots[str(plot_x) + ":" + str(plot_z)] = true

func _plot_key(point: Vector3) -> String:
	var plot_x := clampi(floori((point.x + CITY_LIMIT) / PLOT_SIZE), 0, int((CITY_LIMIT * 2.0) / PLOT_SIZE) - 1)
	var plot_z := clampi(floori((point.z + CITY_LIMIT) / PLOT_SIZE), 0, int((CITY_LIMIT * 2.0) / PLOT_SIZE) - 1)
	return str(plot_x) + ":" + str(plot_z)

func _is_plot_owned(point: Vector3) -> bool:
	return owned_plots.has(_plot_key(point))

func _buy_plot(point: Vector3) -> void:
	var key := _plot_key(point)
	if owned_plots.has(key):
		_set_status("You already own this plot.")
		return
	if money < PLOT_PRICE:
		_play_sound("error")
		_set_status("Not enough coins. Plot price: " + str(PLOT_PRICE))
		return
	money -= PLOT_PRICE
	owned_plots[key] = true
	_update_plot_overlay()
	_play_sound("build")
	_refresh_stats()
	_set_status("Land purchased for " + str(PLOT_PRICE) + " coins. You can now build here.")
	_save_city(false)

func _create_plot_overlay() -> void:
	plot_overlay = MeshInstance3D.new()
	plot_overlay.name = "LandOwnershipOverlay"
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var plot_count := int((CITY_LIMIT * 2.0) / PLOT_SIZE)
	var connected_service_cells := _service_map_connected_cells() if service_map_mode != "OFF" else {}
	for plot_x in plot_count:
		for plot_z in plot_count:
			var x0 := -CITY_LIMIT + float(plot_x) * PLOT_SIZE + 0.12
			var x1 := x0 + PLOT_SIZE - 0.24
			var z0 := -CITY_LIMIT + float(plot_z) * PLOT_SIZE + 0.12
			var z1 := z0 + PLOT_SIZE - 0.24
			var key := str(plot_x) + ":" + str(plot_z)
			var plot_center := Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5)
			var tint := Color(0.20, 0.68, 0.28, 0.13) if owned_plots.has(key) else Color(0.78, 0.55, 0.16, 0.10)
			if service_map_mode != "OFF":
				tint = _service_map_plot_color(plot_center, connected_service_cells)
			for vertex in [Vector3(x0, 0.045, z0), Vector3(x1, 0.045, z0), Vector3(x1, 0.045, z1), Vector3(x0, 0.045, z0), Vector3(x1, 0.045, z1), Vector3(x0, 0.045, z1)]:
				surface.set_color(tint)
				surface.add_vertex(vertex)
	var mesh := surface.commit()
	plot_overlay.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	plot_overlay.material_override = mat
	add_child(plot_overlay)

func _cycle_service_map() -> void:
	var modes := ["OFF", "POWER", "WATER", "HEALTH", "TRANSIT"]
	var index := modes.find(service_map_mode)
	service_map_mode = modes[(index + 1) % modes.size()]
	if is_instance_valid(service_map_button):
		service_map_button.text = "SERVICE MAP: " + service_map_mode
	_update_plot_overlay()
	_set_status("Service map %s • green plots connect to the relevant pipe or road network." % service_map_mode)


func _service_map_connected_cells() -> Dictionary:
	var network_cells: Dictionary = {}
	var frontier: Array[Vector2i] = []
	var network_kind := ""
	var facilities: Array[String] = []
	var road_based := false
	match service_map_mode:
		"POWER":
			network_kind = "power_line"
			facilities = ["power", "wind_turbine", "power_transformer"]
		"WATER":
			network_kind = "water_pipe"
			facilities = ["water", "water_tower"]
		"HEALTH":
			road_based = true
			facilities = ["clinic", "hospital"]
		"TRANSIT":
			road_based = true
			facilities = ["bus_stop", "station"]
		_:
			return network_cells
	var available: Dictionary = {}
	for item in placed_items:
		var kind := str(item.get("kind", ""))
		var cell := _grid_cell(float(item.get("x", 0.0)), float(item.get("z", 0.0)))
		var item_key := _cell_key(Vector3(float(item.get("x", 0.0)), 0.0, float(item.get("z", 0.0))))
		if kind == network_kind or (road_based and road_network.has(item_key)):
			available[cell] = true
		if facilities.has(kind):
			if road_based:
				for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var adjacent: Vector2i = cell + offset
					if road_network.has(str(adjacent.x) + ":" + str(adjacent.y)) and not network_cells.has(adjacent):
						network_cells[adjacent] = true
						frontier.append(adjacent)
			else:
				network_cells[cell] = true
				frontier.append(cell)
	var head := 0
	while head < frontier.size():
		var current: Vector2i = frontier[head]
		head += 1
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var next_cell: Vector2i = current + offset
			if network_cells.has(next_cell) or not available.has(next_cell):
				continue
			network_cells[next_cell] = true
			frontier.append(next_cell)
	return network_cells


func _service_map_plot_color(point: Vector3, connected_cells: Dictionary) -> Color:
	var plot_cell := _grid_cell(point.x, point.z)
	var connected := connected_cells.has(plot_cell)
	if not connected:
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if connected_cells.has(plot_cell + offset):
				connected = true
				break
	if connected:
		return Color(0.10, 0.82, 0.30, 0.32)
	return Color(0.86, 0.18, 0.14, 0.25)

func _update_plot_overlay() -> void:
	if not is_instance_valid(plot_overlay):
		return
	plot_overlay.queue_free()
	plot_overlay = null
	_create_plot_overlay()

func _create_city_edge() -> void:
	for side in 4:
		var curb := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(CITY_LIMIT * 2.0, 0.35, 0.7) if side < 2 else Vector3(0.7, 0.35, CITY_LIMIT * 2.0)
		curb.mesh = mesh
		curb.position = Vector3(0, 0.02, -CITY_LIMIT if side == 0 else CITY_LIMIT) if side < 2 else Vector3(-CITY_LIMIT if side == 2 else CITY_LIMIT, 0.02, 0)
		curb.material_override = _material(Color(0.42, 0.45, 0.43))
		add_child(curb)

func _create_starting_roads() -> void:
	for x in range(-20, 21, 1):
		_add_city_item("road", Vector3(float(x) * GRID, 0, 0), false)
	for z in range(-20, 21, 1):
		_add_city_item("road", Vector3(0, 0, float(z) * GRID), false)
	# Long, clearly visible laterite road on the near side of the starter district.
	# Its local Z axis is rotated to follow the east-west road corridor.
	for x in range(1, 17):
		# Keep every grid cell present so the starter laterite road remains continuous.
		# The railway is grade-separated at this crossing by the raised rail approach below.
		_add_city_item("dirt_road", Vector3(float(x) * GRID, 0, 6.0 * GRID), false)
		var dirt_segment := city_items.get_child(city_items.get_child_count() - 1) as Node3D
		if is_instance_valid(dirt_segment):
			dirt_segment.rotation.y = PI * 0.5
	# Put the tunnel nearer the camera so both portals and the laterite approaches
	# are visible in the default landscape screenshot; the dirt track continues through it.
	_add_city_item("tunnel", Vector3(6.0 * GRID, 0, 6.0 * GRID), false)
	var starter_tunnel := city_items.get_child(city_items.get_child_count() - 1) as Node3D
	if is_instance_valid(starter_tunnel):
		starter_tunnel.rotation.y = PI * 0.5
	# A navigable starter canal runs east-west with a short north spur.
	for x in range(-12, 13, 1):
		var canal_segment := Node3D.new()
		_add_city_item("canal", Vector3(float(x) * GRID, 0, 40.0), false)
		var canal_node := city_items.get_child(city_items.get_child_count() - 1) as Node3D
		if is_instance_valid(canal_node):
			canal_node.rotation.y = PI * 0.5
	for z in range(6, 11, 1):
		_add_city_item("canal", Vector3(12.0 * GRID, 0, float(z) * GRID), false)
	# Permanent starter rail corridor continues from the city into the northern ridge.
	for z in range(-40, 46, 1):
		_add_city_item("rail", Vector3(3.0 * GRID, 0, float(z) * GRID), false)
	# The line terminates at the mountain portal instead of running beyond the
	# terrain boundary. The final 64 m are enclosed in a continuous rail tunnel.
	_build_rail_tunnel_gallery(Vector3(3.0 * GRID, 0, 148.0), 64.0)
	# A permanent modern passenger station is placed directly on the starter rail.
	_add_city_item("station", Vector3(3.0 * GRID, 0, -32.0), false)
	_create_canal_boat()
	_create_mountain_access_roads()


func _create_mountain_building_pads() -> void:
	# These are actual fixed 8 m building plots, not an unrestricted hillside band.
	# Their outlines follow the terrain and only safe grades are exposed to the player.
	mountain_building_pads.clear()
	for point in MountainBuildingPlots.candidate_points(GRID):
		var key := _cell_key(point)
		if mountain_building_pads.has(key) or road_network.has(key):
			continue
		if _terrain_slope(point) > 0.42:
			continue
		mountain_building_pads[key] = true
		var outline := SurfaceTool.new()
		outline.begin(Mesh.PRIMITIVE_LINES)
		var half := 3.35
		var corners := [
			Vector3(point.x - half, _terrain_height(point.x - half, point.z - half) + 0.24, point.z - half),
			Vector3(point.x + half, _terrain_height(point.x + half, point.z - half) + 0.24, point.z - half),
			Vector3(point.x + half, _terrain_height(point.x + half, point.z + half) + 0.24, point.z + half),
			Vector3(point.x - half, _terrain_height(point.x - half, point.z + half) + 0.24, point.z + half)
		]
		for edge in range(4):
			outline.add_vertex(corners[edge])
			outline.add_vertex(corners[(edge + 1) % 4])
		var marker := MeshInstance3D.new()
		marker.name = "MountainBuildingPad_" + key.replace(":", "_")
		marker.mesh = outline.commit()
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.30, 0.92, 0.48, 0.95)
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		marker.material_override = material
		city_items.add_child(marker)

func _create_mountain_access_roads() -> void:
	# Build the contour road as a 4-connected grid path. The former method
	# snapped independent points sampled every 3 degrees, then rotated each
	# short tile to a circular tangent. That produced gaps, crossed kerbs and
	# visually detached white fragments because adjacent tiles were not
	# guaranteed to share an edge or a common heading.
	var radius_cells := 20
	var previous := Vector2i(radius_cells, 0)
	var placed_cells: Dictionary = {}
	for angle_degrees in range(0, 361, 2):
		var angle := deg_to_rad(float(angle_degrees))
		var target := Vector2i(roundi(cos(angle) * radius_cells), roundi(sin(angle) * radius_cells))
		while previous != target:
			var dx := target.x - previous.x
			var dz := target.y - previous.y
			# Advance one cardinal cell at a time, choosing the dominant remaining
			# axis. Every generated road tile therefore has a real grid neighbour.
			if abs(dx) >= abs(dz) and dx != 0:
				previous.x += 1 if dx > 0 else -1
			elif dz != 0:
				previous.y += 1 if dz > 0 else -1
			var key := str(previous.x) + ":" + str(previous.y)
			if placed_cells.has(key) or road_network.has(key):
				continue
			placed_cells[key] = true
			_add_city_item("road_2lane", Vector3(float(previous.x) * GRID, 0.0, float(previous.y) * GRID), false)
	# Re-orient the completed path after all neighbours exist so corners and
	# straight sections use the same cardinal grid as traffic routing.
	for key in placed_cells.keys():
		var parts := str(key).split(":")
		if parts.size() != 2:
			continue
		var point := Vector3(float(parts[0]) * GRID, 0.0, float(parts[1]) * GRID)
		_orient_road_neighborhood(point)
	_create_mountain_building_pads()
	_set_status("Mountain access loop and marked hillside building pads prepared.")

func _build_rail_tunnel_gallery(center: Vector3, length: float) -> void:
	var gallery := Node3D.new()
	gallery.name = "MountainRailTunnel"
	var start_height := _terrain_height(center.x, center.z - length * 0.5)
	var end_height := _terrain_height(center.x, center.z + length * 0.5)
	gallery.position = Vector3(center.x, (start_height + end_height) * 0.5, center.z)
	# Follow the mountain grade between both portals instead of leaving a flat
	# concrete gallery floating above or buried through the rising terrain.
	gallery.rotation.x = -atan2(end_height - start_height, length)
	city_items.add_child(gallery)
	var concrete := _material(Color(0.42, 0.44, 0.45), 0.12, 0.9)
	var bore := _material(Color(0.025, 0.032, 0.038), 0.0, 1.0)
	# Wide rail clearance: 7.2 m internal width and 5.8 m clear height.
	_box_material(gallery, Vector3(7.8, 0.42, length), Vector3(0, 5.55, 0), concrete)
	_box_material(gallery, Vector3(0.42, 5.55, length), Vector3(-3.65, 2.78, 0), concrete)
	_box_material(gallery, Vector3(0.42, 5.55, length), Vector3(3.65, 2.78, 0), concrete)
	_box_material(gallery, Vector3(6.95, 5.0, length - 1.0), Vector3(0, 2.75, 0), bore)
	# Keep a dark open bore, then frame both portals with reinforced concrete.
	for end_sign in [-1.0, 1.0]:
		var portal_z: float = end_sign * length * 0.5
		_box_material(gallery, Vector3(8.6, 0.5, 0.7), Vector3(0, 5.9, portal_z), concrete)
		_box_material(gallery, Vector3(0.55, 5.8, 0.7), Vector3(-4.0, 2.9, portal_z), concrete)
		_box_material(gallery, Vector3(0.55, 5.8, 0.7), Vector3(4.0, 2.9, portal_z), concrete)
		_box_material(gallery, Vector3(6.9, 5.0, 0.35), Vector3(0, 2.75, portal_z - end_sign * 0.08), bore)
	# Roof ribs and service lights make the bore readable from the city camera.
	for rib_z in range(-20, 21, 4):
		_box_material(gallery, Vector3(7.5, 0.18, 0.22), Vector3(0, 5.28, float(rib_z)), concrete)
	for light_z in range(-20, 21, 8):
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(0, 4.9, float(light_z))
		lamp.light_color = Color(0.78, 0.86, 1.0)
		lamp.light_energy = 0.45
		lamp.omni_range = 7.0
		lamp.shadow_enabled = false
		gallery.add_child(lamp)

func _create_starting_district() -> void:
	# Career begins with a compact neighbourhood inside the granted 3x3 starter plots.
	# The rest of the city remains empty until the mayor expands it.
	var placements := [
		{"kind": "residential", "x": -8.0, "z": -8.0},
		{"kind": "residential", "x": 8.0, "z": -8.0},
		{"kind": "commercial", "x": -12.0, "z": -8.0},
		{"kind": "park", "x": 12.0, "z": -8.0}
	]
	for placement in placements:
		var kind := str(placement.kind)
		var point := Vector3(float(placement.x), 0.0, float(placement.z))
		_add_city_item(kind, point, false)
		placed_items.append({"kind": kind, "x": point.x, "z": point.z, "level": 1})
	population = _count_kind("residential") * 8

func _setup_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	# Frame the starter laterite road and tunnel as the visual anchor while
	# retaining enough surrounding city context in the opening gameplay view.
	camera_pivot.position = Vector3(0.0, 0.0, 0.0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.name = "Camera3D"
	# Start closer to the playable district so building facades, roads and
	# rail details are readable on a phone without hiding the surrounding map.
	camera.position = Vector3(0, 38, 54)
	camera.rotation_degrees = Vector3(-35, 0, 0)
	camera.current = true
	camera.fov = 58.0
	camera.near = 0.1
	camera.far = 500.0
	camera_pivot.add_child(camera)

func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileHUD"
	layer.layer = 5
	add_child(layer)

	# Landscape command bar — keeps the 3D city visible in the centre.
	var top := PanelContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 12
	top.offset_top = 10
	top.offset_right = -12
	top.offset_bottom = 76
	layer.add_child(top)
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 16)
	top.add_child(top_row)

	var title := Label.new()
	title.text = "🐅 TIGER CITY 3D"
	title.add_theme_font_size_override("font_size", 23)
	top_row.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "BUILD • DEVELOP • DEFEND"
	subtitle.add_theme_font_size_override("font_size", 11)
	top_row.add_child(subtitle)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer)
	money_label = Label.new()
	money_label.add_theme_font_size_override("font_size", 18)
	top_row.add_child(money_label)
	population_label = Label.new()
	population_label.add_theme_font_size_override("font_size", 17)
	top_row.add_child(population_label)
	var save_button := Button.new()
	save_button.text = "SAVE"
	save_button.custom_minimum_size = Vector2(86, 42)
	save_button.pressed.connect(_play_ui_sound)
	save_button.pressed.connect(_save_city)
	top_row.add_child(save_button)
	level_label = Label.new()
	level_label.text = "LEVEL 1 / 50"
	top_row.add_child(level_label)
	var tigress_button := Button.new()
	tigress_button.text = "🐅 TIGRESS TASK"
	tigress_button.custom_minimum_size = Vector2(140, 42)
	tigress_button.pressed.connect(_show_tigress_mission)
	top_row.add_child(tigress_button)
	mission_claim_button = Button.new()
	mission_claim_button.text = "CLAIM"
	mission_claim_button.disabled = true
	mission_claim_button.pressed.connect(_claim_tigress_mission)
	top_row.add_child(mission_claim_button)
	var sound_button := Button.new()
	sound_button.text = "SOUND ON"
	sound_button.toggle_mode = true
	sound_button.add_to_group("sound_toggle")
	sound_button.button_pressed = true
	sound_button.custom_minimum_size = Vector2(104, 42)
	sound_button.toggled.connect(_toggle_sound)
	top_row.add_child(sound_button)

	# City Control Center opens on demand so the city remains visible.
	var center_button := Button.new()
	center_button.text = "☰  CITY CONTROL CENTER"
	center_button.custom_minimum_size = Vector2(224, 48)
	center_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	center_button.offset_left = -238
	center_button.offset_top = 86
	center_button.offset_right = -12
	center_button.offset_bottom = 134
	layer.add_child(center_button)
	# The construction catalogue stays hidden until the player opens it.
	var side := PanelContainer.new()
	city_control_panel = side

	side.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	side.offset_left = -286
	side.offset_top = 140
	side.offset_right = -10
	side.offset_bottom = -76
	side.visible = false
	layer.add_child(side)
	center_button.pressed.connect(_toggle_city_control_center)
	var side_col := VBoxContainer.new()
	side_col.add_theme_constant_override("separation", 7)
	side.add_child(side_col)
	var control_title := Label.new()
	control_title.text = "CITY CONTROL CENTER"
	control_title.add_theme_font_size_override("font_size", 17)
	side_col.add_child(control_title)
	var overview_title := Label.new()
	overview_title.text = "CITY OVERVIEW • LIVE MANAGEMENT"
	overview_title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
	side_col.add_child(overview_title)
	control_report_label = Label.new()
	control_report_label.name = "CityManagementReport"
	control_report_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	control_report_label.custom_minimum_size = Vector2(0, 142)
	control_report_label.text = "Loading city statistics..."
	side_col.add_child(control_report_label)
	var tax_title := Label.new()
	tax_title.text = "CITY TAX RATE"
	side_col.add_child(tax_title)
	tax_rate_label = Label.new()
	tax_rate_label.name = "TaxRateLabel"
	tax_rate_label.text = "10% • BALANCED"
	side_col.add_child(tax_rate_label)
	var tax_slider := HSlider.new()
	tax_slider.name = "CityTaxRateSlider"
	tax_slider.min_value = 5
	tax_slider.max_value = 20
	tax_slider.step = 1
	tax_slider.value = tax_rate_percent
	tax_slider.custom_minimum_size = Vector2(0, 24)
	tax_slider.value_changed.connect(_on_tax_rate_changed)
	side_col.add_child(tax_slider)
	var tax_hint := Label.new()
	tax_hint.text = "LOWER TAX: happier growth • HIGHER TAX: more revenue"
	tax_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_col.add_child(tax_hint)
	service_map_button = Button.new()
	service_map_button.name = "ServiceCoverageMapButton"
	service_map_button.text = "SERVICE MAP: OFF"
	service_map_button.custom_minimum_size = Vector2(0, 42)
	service_map_button.pressed.connect(_cycle_service_map)
	side_col.add_child(service_map_button)
	var switch_mode_button := Button.new()
	switch_mode_button.name = "RailSwitchModeButton"
	switch_mode_button.text = "RAIL SWITCH MODE: OFF"
	switch_mode_button.toggle_mode = true
	switch_mode_button.custom_minimum_size = Vector2(0, 42)
	switch_mode_button.toggled.connect(_toggle_rail_switch_mode)
	side_col.add_child(switch_mode_button)
	var cancel_build_button := Button.new()
	cancel_build_button.text = "CANCEL PLACEMENT / CAMERA MODE"
	cancel_build_button.custom_minimum_size = Vector2(0, 40)
	cancel_build_button.pressed.connect(_cancel_placement)
	side_col.add_child(cancel_build_button)
	var creative_button := Button.new()
	creative_button.name = "CreativeBuildToggle"
	creative_button.text = "FREE BUILD: ON" if creative_mode else "CAREER MODE: ON"
	creative_button.custom_minimum_size = Vector2(0, 42)
	creative_button.pressed.connect(_toggle_creative_mode)
	side_col.add_child(creative_button)
	asset_preview_title = Label.new()
	asset_preview_title.text = "CHAGUA JENGO / MIUNDOMBINU KUONA MFANO WAKE"
	asset_preview_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side_col.add_child(asset_preview_title)
	var preview_frame := SubViewportContainer.new()
	preview_frame.custom_minimum_size = Vector2(248, 132)
	preview_frame.stretch = true
	side_col.add_child(preview_frame)
	preview_subviewport = SubViewport.new()
	preview_subviewport.size = Vector2i(496, 264)
	preview_subviewport.transparent_bg = false
	preview_subviewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	preview_frame.add_child(preview_subviewport)
	var build_title := Label.new()
	build_title.text = "BUILD CATALOGUE • 40+ ITEMS"
	build_title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
	side_col.add_child(build_title)
	var catalogue_tabs := HBoxContainer.new()
	side_col.add_child(catalogue_tabs)
	var all_buildings_tab := Button.new()
	all_buildings_tab.text = "ALL BUILDINGS"
	all_buildings_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	all_buildings_tab.pressed.connect(_show_all_buildings_catalogue)
	catalogue_tabs.add_child(all_buildings_tab)
	var industry_tab := Button.new()
	industry_tab.text = "🏭 INDUSTRIES"
	industry_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	industry_tab.pressed.connect(_show_industries_catalogue)
	catalogue_tabs.add_child(industry_tab)
	build_scroll = ScrollContainer.new()
	build_scroll.custom_minimum_size = Vector2(0, 320)
	build_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_col.add_child(build_scroll)
	build_grid = GridContainer.new()
	build_grid.name = "BuildCatalogueGrid"
	build_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	build_grid.columns = 3
	build_grid.add_theme_constant_override("h_separation", 5)
	build_grid.add_theme_constant_override("v_separation", 5)
	build_scroll.add_child(build_grid)
	for catalog_entry in BuildingCatalog.CATALOG:
		_add_catalog_tool(build_grid, catalog_entry)
	_add_tool(build_grid, "▣\nShop", "commercial")
	_add_tool(build_grid, "⚒\nFactory", "industrial")
	_add_tool(build_grid, "⚡\nPower", "power")
	_add_tool(build_grid, "〰\nPower line", "power_line")
	_add_tool(build_grid, "💧\nWater", "water")
	_add_tool(build_grid, "✚\nClinic", "clinic")
	_add_tool(build_grid, "▤\nSchool", "school")
	_add_tool(build_grid, "★\nPark", "park")
	_add_tool(build_grid, "♣\nTree", "tree")
	_add_tool(build_grid, "▦\nBUY LAND", "buy_plot")
	_add_tool(build_grid, "▥\nRoad", "road")
	_add_tool(build_grid, "↔\n2-Lane", "road_2lane")
	_add_tool(build_grid, "⇆\n4-Lane", "road_4lane")
	_add_tool(build_grid, "〰\nDirt", "dirt_road")
	_add_tool(build_grid, "🚇\nTunnel", "tunnel")
	_add_tool(build_grid, "🚆\nRail", "rail")
	_add_tool(build_grid, "▤\nDrain", "drainage")
	_add_tool(build_grid, "⚓\nHarbor", "harbor")
	_add_tool(build_grid, "🌉\nBridge", "bridge")
	_add_tool(build_grid, "⭘\nRoundabout", "roundabout")
	_add_tool(build_grid, "💧\nWater pipe", "water_pipe")
	_add_tool(build_grid, "▰\nSewer", "sewer")
	_add_tool(build_grid, "▤\nCulvert", "culvert")
	_add_tool(build_grid, "🚉\nStation", "station")
	_add_tool(build_grid, "🏥\nHospital", "hospital")
	_add_tool(build_grid, "🚓\nPolice", "police")
	_add_tool(build_grid, "🚒\nFire station", "fire_station")
	_add_tool(build_grid, "🗼\nWater tower", "water_tower")
	_add_tool(build_grid, "♻\nSewage plant", "sewage_plant")
	_add_tool(build_grid, "🌬\nWind power", "wind_turbine")
	_add_tool(build_grid, "🏗\nContainer crane", "container_crane")
	_add_tool(build_grid, "🚜\nExcavator", "excavator")
	_add_tool(build_grid, "🚏\nBus stop", "bus_stop")
	_add_tool(build_grid, "⛲\nFountain", "park_fountain")
	_add_tool(build_grid, "🔌\nTransformer", "power_transformer")
	_add_tool(build_grid, "♻\nWaste", "waste")
	_add_tool(build_grid, "⌫\nRemove", "erase")
	_add_tool(build_grid, "🚗\nCar", "vehicle_car")
	_add_tool(build_grid, "🚌\nBus", "vehicle_bus")
	_add_tool(build_grid, "🚚\nTruck", "vehicle_truck")
	_add_tool(build_grid, "🚙\nSUV", "vehicle_suv")
	_add_tool(build_grid, "🚕\nTaxi", "vehicle_taxi")
	_add_tool(build_grid, "🛻\nPickup", "vehicle_pickup")
	_add_tool(build_grid, "🏟\nStadium preview", "preview_stadium")
	_add_tool(build_grid, "🌬\nWind farm preview", "preview_wind_farm")
	mission_label = Label.new()
	mission_label.name = "TigressMission"
	mission_label.text = "TIGRESS: Welcome, Mayor. Tap TIGRESS TASK for your first mission."
	mission_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_col.add_child(mission_label)
	var selected := Label.new()
	selected.text = "SELECTED BUILDING • TAP A BUILDING TO INSPECT"
	selected.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
	side_col.add_child(selected)
	selected_item_panel = Label.new()
	selected_item_panel.name = "SelectedBuildingDetails"
	selected_item_panel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	selected_item_panel.custom_minimum_size = Vector2(0, 74)
	selected_item_panel.text = "No building selected"
	side_col.add_child(selected_item_panel)
	var move_selected_button := Button.new()
	move_selected_button.name = "MoveSelectedBuilding"
	move_selected_button.text = "MOVE SELECTED BUILDING"
	move_selected_button.disabled = true
	move_selected_button.pressed.connect(_begin_move_selected_building)
	side_col.add_child(move_selected_button)
	selected_upgrade_button = Button.new()
	selected_upgrade_button.name = "UpgradeSelectedBuilding"
	selected_upgrade_button.text = "UPGRADE SELECTED BUILDING"
	selected_upgrade_button.disabled = true
	selected_upgrade_button.pressed.connect(_upgrade_selected_building)
	side_col.add_child(selected_upgrade_button)
	var demolish_selected_button := Button.new()
	demolish_selected_button.text = "DEMOLISH SELECTED BUILDING"
	demolish_selected_button.disabled = true
	demolish_selected_button.name = "DemolishSelectedBuilding"
	demolish_selected_button.pressed.connect(_demolish_selected_building)
	side_col.add_child(demolish_selected_button)
	mode_label = Label.new()
	mode_label.text = "MODE: RESIDENTIAL"
	side_col.add_child(mode_label)
	var transit_title := Label.new()
	transit_title.text = "PUBLIC BUS TRANSIT"
	side_col.add_child(transit_title)
	var create_route_button := Button.new()
	create_route_button.text = "CREATE ROUTE FROM BUS STOPS"
	create_route_button.pressed.connect(_configure_bus_route)
	side_col.add_child(create_route_button)
	var reverse_route_button := Button.new()
	reverse_route_button.text = "REVERSE BUS ROUTE"
	reverse_route_button.pressed.connect(_reverse_bus_route)
	side_col.add_child(reverse_route_button)
	var stop_route_button := Button.new()
	stop_route_button.text = "STOP BUS SERVICE"
	stop_route_button.pressed.connect(_clear_bus_route)
	side_col.add_child(stop_route_button)
	service_label = Label.new()
	service_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_col.add_child(service_label)

	# Bottom city-status strip.
	var bottom := PanelContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 12
	bottom.offset_top = -68
	bottom.offset_right = -12
	bottom.offset_bottom = -10
	layer.add_child(bottom)
	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 15)
	bottom.add_child(bottom_row)
	status_label = Label.new()
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.text = "CHAGUA KITU KWENYE ORODHA • GUSA ARDHI MARA MOJA KUJENGA • VUTA KAMERA • VIDOLI VIWILI KUSOGEZA/ZOOM"
	bottom_row.add_child(status_label)
	var happiness_label := Label.new()
	happiness_label.name = "HappinessStatus"
	happiness_label.text = "HAPPINESS 100%"
	bottom_row.add_child(happiness_label)

func _catalogue_stylebox(fill: Color, border_color: Color, border_width: int = 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(9)
	style.content_margin_left = 7.0
	style.content_margin_right = 7.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	return style


func _style_catalogue_card(control: Control, highlighted: bool = false) -> void:
	var edge := Color(0.12, 0.78, 1.0, 0.95) if highlighted else Color(0.25, 0.43, 0.58, 0.95)
	control.add_theme_stylebox_override("panel", _catalogue_stylebox(Color(0.035, 0.105, 0.17, 0.96), edge, 2 if highlighted else 1))


func _add_catalog_tool(parent: Control, entry: Dictionary) -> void:
	var kind := str(entry.get("kind", ""))
	var level := int(entry.get("level", 1))
	var category := str(entry.get("category", "BUILD"))
	var category_icon := "🏠" if category == "Residential" else "🏬" if category == "Commercial" else "🏭" if category == "Industrial" else "🌳" if category == "Leisure" else "🎓" if category == "Education" else "🚉" if category == "Transport" else "🚑" if category == "Public Services" else "⚡"
	var button := Button.new()
	button.text = category_icon + "\n" + str(entry.get("name", kind)) + "\nLV " + str(level)
	button.custom_minimum_size = Vector2(78, 62)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 10)
	var locked := not creative_mode and player_level < level
	button.disabled = locked
	if locked:
		button.modulate = Color(0.48, 0.48, 0.48, 0.72)
	button.tooltip_text = str(entry.get("name", kind)) + " • " + category + " • Unlock level " + str(level) + " • " + str(entry.get("cost", 0)) + " coins"
	button.add_to_group("catalog_build_button")
	button.set_meta("catalog_level", level)
	button.pressed.connect(_play_ui_sound)
	button.pressed.connect(_on_build_tool_selected.bind(kind))
	parent.add_child(button)

func _add_tool(parent: Control, caption: String, mode: String) -> void:
	# Shared SimCity-inspired card language for every build category, not only
	# the dedicated industry catalogue: deep blue glass, cyan edge and clear
	# touch targets. The 3D simulation continues to use imported GLB materials.
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(72, 76)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", Color(0.94, 0.97, 1.0))
	button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(0.72, 0.94, 1.0))
	button.add_theme_stylebox_override("normal", _catalogue_stylebox(Color(0.035, 0.12, 0.20, 0.96), Color(0.12, 0.42, 0.61), 1))
	button.add_theme_stylebox_override("hover", _catalogue_stylebox(Color(0.055, 0.22, 0.34, 1.0), Color(0.12, 0.82, 1.0), 2))
	button.add_theme_stylebox_override("pressed", _catalogue_stylebox(Color(0.02, 0.30, 0.44, 1.0), Color(0.20, 0.88, 1.0), 2))
	button.add_theme_stylebox_override("disabled", _catalogue_stylebox(Color(0.12, 0.15, 0.19, 0.88), Color(0.28, 0.32, 0.37), 1))
	button.pressed.connect(_play_ui_sound)
	button.pressed.connect(_on_build_tool_selected.bind(mode))
	parent.add_child(button)

func _toggle_city_control_center() -> void:
	if is_instance_valid(city_control_panel):
		city_control_panel.visible = not city_control_panel.visible
		if city_control_panel.visible:
			_update_control_center_report()
		_play_ui_sound()

func _on_tax_rate_changed(value: float) -> void:
	tax_rate_percent = clampi(roundi(value), 5, 20)
	if is_instance_valid(tax_rate_label):
		var policy := "LOW" if tax_rate_percent <= 7 else ("HIGH" if tax_rate_percent >= 16 else "BALANCED")
		tax_rate_label.text = "%d%% • %s" % [tax_rate_percent, policy]
	_update_control_center_report()
	_set_status("City tax policy set to %d%%. Revenue and growth respond during the next economy cycle." % tax_rate_percent)
	_play_ui_sound()

func _update_control_center_report() -> void:
	if not is_instance_valid(control_report_label):
		return
	_update_city_services()
	var homes := _count_kind("residential")
	var shops := _count_kind("commercial")
	var factories := _count_kind("industrial")
	var roads := _count_kind("road") + _count_kind("road_2lane") + _count_kind("road_4lane") + _count_kind("dirt_road")
	var bus_count := _count_kind("bus_stop")
	var rail_count := _count_kind("rail")
	var workforce := employed_citizens + unemployed_citizens
	var demand := "GROWTH READY" if city_happiness >= 70 and employment_coverage >= 60 else "NEEDS ATTENTION"
	var land_total := 0
	var land_count := 0
	for item in placed_items:
		if str(item.get("kind", "")) in ["residential", "commercial", "industrial"]:
			land_total += _land_value_at(Vector3(float(item.get("x", 0.0)), 0.0, float(item.get("z", 0.0))))
			land_count += 1
	var average_land_value := int(float(land_total) / float(maxi(1, land_count)))
	control_report_label.text = "TREASURY: %d coins\nPOPULATION: %d  |  HOMES: %d\nJOBS: %d/%d  |  JOBLESS: %d\nDISTRICTS: %d homes • %d shops • %d industry\nDEMAND R/C/I: %d%% / %d%% / %d%%\nLAND VALUE: %d/100 average\nNETWORK: %d roads • %d bus stops • %d rail tiles\nSERVICES: Power %d%% • Water %d%% • Sewer %d%%\nTRANSIT: %d%%  |  HAPPINESS: %d%%\nECONOMY: +%d / -%d coins per min\nCITY STATUS: %s" % [money, population, homes, employed_citizens, workforce, unemployed_citizens, homes, shops, factories, _city_demand("residential"), _city_demand("commercial"), _city_demand("industrial"), average_land_value, roads, bus_count, rail_count, power_coverage, water_coverage, sewer_coverage, transit_coverage, city_happiness, income_per_minute, expenses_per_minute, demand]

func _toggle_creative_mode() -> void:
	creative_mode = not creative_mode
	var button := find_child("CreativeBuildToggle", true, false) as Button
	if is_instance_valid(button):
		button.text = "FREE BUILD: ON" if creative_mode else "FREE BUILD: OFF"
	_set_status("Free Build enabled: unlimited land and no level or coin restrictions." if creative_mode else "Career building enabled: land, level and coin rules apply.")
	_play_ui_sound()

func _show_all_buildings_catalogue() -> void:
	industry_catalogue_active = false
	if is_instance_valid(build_grid):
		build_grid.visible = true
	for child in build_scroll.get_children():
		if child != build_grid:
			child.queue_free()
	if is_instance_valid(build_grid):
		build_grid.visible = true
	_set_status("Building catalogue: all available categories.")


func _show_industries_catalogue() -> void:
	industry_catalogue_active = true
	if not is_instance_valid(build_scroll):
		return
	for child in build_scroll.get_children():
		if child == build_grid:
			build_grid.visible = false
		else:
			child.queue_free()
	var catalogue := VBoxContainer.new()
	catalogue.name = "IndustryCatalogue"
	catalogue.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	build_scroll.add_child(catalogue)
	var intro := Label.new()
	intro.text = "INDUSTRIAL ZONE • REAL 3D FACTORY MODELS\nUnlocked factories are selectable. Grey factories show the level required."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	catalogue.add_child(intro)
	var entries := [
		{"kind": "industrial", "title": "BASIC FACTORY", "description": "Starter production plant", "level": 1},
		{"kind": "industrial_food", "title": "FOOD PROCESSING", "description": "Food and consumer goods", "level": 3},
		{"kind": "industrial_brick", "title": "BRICK FACTORY", "description": "Construction materials", "level": 5},
		{"kind": "industrial_modern", "title": "MODERN FACTORY", "description": "Modern manufacturing", "level": 8},
		{"kind": "industrial_warehouse", "title": "WAREHOUSE", "description": "Storage and distribution", "level": 10},
		{"kind": "industrial_depot", "title": "INDUSTRIAL DEPOT", "description": "Freight and logistics", "level": 12},
		{"kind": "industrial_steel", "title": "STEEL WORKS", "description": "Heavy industry", "level": 15},
		{"kind": "industrial_workshop", "title": "ADVANCED WORKSHOP", "description": "Specialist manufacturing", "level": 18}
	]
	for entry in entries:
		var kind := str(entry.kind)
		var required := int(entry.level)
		var unlocked := creative_mode or player_level >= required
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(0, 164)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_catalogue_card(card, unlocked)
		catalogue.add_child(card)
		var card_row := HBoxContainer.new()
		card_row.add_theme_constant_override("separation", 8)
		card.add_child(card_row)
		var thumb_frame := SubViewportContainer.new()
		thumb_frame.custom_minimum_size = Vector2(112, 116)
		thumb_frame.stretch = true
		card_row.add_child(thumb_frame)
		var thumb_view := SubViewport.new()
		thumb_view.size = Vector2i(224, 232)
		thumb_view.transparent_bg = false
		thumb_view.render_target_update_mode = SubViewport.UPDATE_ONCE
		thumb_frame.add_child(thumb_view)
		var thumb_root := Node3D.new()
		thumb_view.add_child(thumb_root)
		var asset_path := _asset_scene_path(kind)
		var model: Node3D
		if asset_path != "" and ResourceLoader.exists(asset_path):
			var packed := load(asset_path) as PackedScene
			if packed:
				model = packed.instantiate() as Node3D
		if model == null:
			model = Node3D.new()
			_build_building(model, 4, Color(0.59, 0.61, 0.62), "factory")
		else:
			model.scale = Vector3.ONE * 0.34
			_enhance_model_materials(model)
		thumb_root.add_child(model)
		var thumb_bounds := _collect_preview_bounds(model)
		if thumb_bounds.size.length() < 0.01:
			thumb_bounds = AABB(Vector3(-4.0, 0.0, -4.0), Vector3(8.0, 8.0, 8.0))
		var thumb_center := thumb_bounds.get_center()
		var thumb_radius := maxf(thumb_bounds.size.length() * 0.5, 1.0)
		var thumb_camera := Camera3D.new()
		thumb_camera.position = thumb_center + Vector3(thumb_radius * 1.55, thumb_radius * 1.05, thumb_radius * 1.75)
		thumb_camera.look_at(thumb_center, Vector3.UP)
		thumb_camera.near = 0.01
		thumb_camera.far = maxf(200.0, thumb_radius * 12.0)
		thumb_camera.fov = 42.0
		thumb_root.add_child(thumb_camera)
		thumb_camera.current = true
		var thumb_light := DirectionalLight3D.new()
		thumb_light.rotation_degrees = Vector3(-42, -28, 0)
		thumb_light.light_energy = 1.35
		thumb_root.add_child(thumb_light)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.add_theme_constant_override("separation", 3)
		card_row.add_child(details)
		var name_label := Label.new()
		name_label.text = str(entry.title)
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.add_child(name_label)
		var desc_label := Label.new()
		desc_label.text = str(entry.description)
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.add_child(desc_label)
		var level_label_card := Label.new()
		level_label_card.text = "UNLOCKED • LEVEL %d+" % required if unlocked else "LOCKED • REACH LEVEL %d" % required
		level_label_card.add_theme_color_override("font_color", Color(0.35, 0.88, 0.48) if unlocked else Color(0.72, 0.72, 0.72))
		details.add_child(level_label_card)
		var select_button := Button.new()
		select_button.text = "SELECT / BUILD" if unlocked else "🔒 LOCKED"
		select_button.disabled = not unlocked
		select_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		select_button.pressed.connect(_on_build_tool_selected.bind(kind))
		details.add_child(select_button)
		if not unlocked:
			card.modulate = Color(0.48, 0.48, 0.48, 0.82)
	_set_status("Industry catalogue: %d of %d factories unlocked at city level %d." % [mini(8, maxi(0, player_level - 1) / 2 + 1), 8, player_level])


func _on_build_tool_selected(mode: String) -> void:
	if mode.begins_with("vehicle_") or mode.begins_with("preview_"):
		_show_asset_preview(mode)
		_set_status("Asset preview: " + mode.replace("vehicle_", "").replace("preview_", "").replace("_", " ").capitalize())
		return
	_set_mode(mode)
	_show_asset_preview(mode)

func _asset_scene_path(kind: String) -> String:
	match kind:
		"residential": return "res://assets/models/real_city/houses/house_modern.glb"
		"rail": return "res://assets/models/transit_real/train.commuter.glb"
		"station": return "res://assets/models/transit/station.glb"
		"canal": return "res://assets/models/maritime/cargo_ship.glb"
		"hospital": return "res://assets/scenes/hospital.tscn"
		"school": return "res://assets/scenes/school.tscn"
		"fire_station": return "res://assets/scenes/fire_station.tscn"
		"water_tower": return "res://assets/scenes/water_tower.tscn"
		"commercial": return "res://assets/models/buildings/commercial.glb"
		"industrial": return "res://assets/models/buildings/factory.glb"
		"industrial_food": return "res://assets/models/real_city/industrial/plant_food.glb"
		"industrial_brick": return "res://assets/models/real_city/industrial/factory_brick.glb"
		"industrial_modern": return "res://assets/models/real_city/industrial/factory_modern.glb"
		"industrial_steel": return "res://assets/models/real_city/industrial/factory_steel.glb"
		"industrial_warehouse": return "res://assets/models/real_city/industrial/warehouse_steel.glb"
		"industrial_depot": return "res://assets/models/real_city/industrial/depot_cladded.glb"
		"industrial_workshop": return "res://assets/models/real_city/industrial/workshop_sawtooth.glb"
		"skyscraper": return "res://assets/models/buildings/skyscraper.glb"
		"vehicle_car": return "res://assets/models/vehicles_hd/vehicle.sedan.glb"
		"vehicle_bus": return "res://assets/models/vehicles_hd/vehicle.bus.glb"
		"vehicle_truck": return "res://assets/models/vehicles_hd/vehicle.truck.high_detail.glb"
		"vehicle_suv": return "res://assets/models/vehicles_hd/vehicle.suv.glb"
		"vehicle_taxi": return "res://assets/models/vehicles_hd/vehicle.taxi.glb"
		"vehicle_pickup": return "res://assets/models/vehicles_hd/vehicle.pickup.glb"
		"preview_stadium": return "res://assets/models/buildings_hd/stadium.glb"
		"preview_wind_farm": return "res://assets/models/buildings_hd/wind_farm.glb"
		"train_passenger": return "res://assets/models/transit_real/train.commuter.glb"
		"train_freight": return "res://assets/models/transit_real/train.double.glb"
		"train_metro": return "res://assets/models/transit_real/metro.car.glb"
		_:
			if CITY_ASSET_SCENES.has(kind):
				return ""
	return ""

func _show_asset_preview(kind: String) -> void:
	if not is_instance_valid(preview_subviewport):
		return
	for child in preview_subviewport.get_children():
		child.queue_free()
	var preview_root := Node3D.new()
	preview_root.name = "AssetPreviewRoot"
	preview_subviewport.add_child(preview_root)
	var asset: Node3D
	var asset_path := _asset_scene_path(kind)
	if asset_path != "" and ResourceLoader.exists(asset_path):
		var packed := load(asset_path) as PackedScene
		if packed:
			asset = packed.instantiate() as Node3D
	elif kind.begins_with("vehicle_"):
		asset = Node3D.new()
		var vehicle_kind := kind.replace("vehicle_", "")
		var vehicle_paint := Color(0.12, 0.34, 0.62) if vehicle_kind == "bus" else (Color(0.12, 0.34, 0.52) if vehicle_kind == "truck" else Color(0.72, 0.08, 0.045))
		_build_modern_vehicle(asset, vehicle_kind, vehicle_paint)
	elif CITY_ASSET_SCENES.has(kind):
		asset = (CITY_ASSET_SCENES[kind] as PackedScene).instantiate() as Node3D
	if asset == null:
		asset_preview_title.text = kind.replace("_", " ").to_upper() + " • NO MODEL PREVIEW"
		return
	asset.name = "PreviewModel"
	preview_root.add_child(asset)
	var bounds := _collect_preview_bounds(asset)
	if bounds.size.length() < 0.01:
		bounds = AABB(Vector3(-1, 0, -1), Vector3(2, 2, 2))
	var center := bounds.get_center()
	var radius := maxf(bounds.size.length() * 0.5, 1.0)
	var camera_preview := Camera3D.new()
	camera_preview.position = center + Vector3(radius * 1.45, radius * 0.9, radius * 1.65)
	camera_preview.look_at(center, Vector3.UP)
	camera_preview.near = 0.01
	camera_preview.far = maxf(500.0, radius * 10.0)
	camera_preview.fov = 42.0
	preview_root.add_child(camera_preview)
	camera_preview.current = true
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-42, -28, 0)
	light.light_energy = 1.4
	preview_root.add_child(light)
	asset_preview_title.text = kind.replace("_", " ").to_upper() + " • 3D MODEL PREVIEW"

func _collect_preview_bounds(node: Node3D) -> AABB:
	var combined := AABB()
	for child in node.get_children():
		if child is MeshInstance3D and child.mesh != null:
			var child_bounds: AABB = child.global_transform * child.get_aabb()
			combined = child_bounds if combined.size == Vector3.ZERO else combined.merge(child_bounds)
		if child is Node3D:
			var nested := _collect_preview_bounds(child)
			if nested.size != Vector3.ZERO:
				combined = nested if combined.size == Vector3.ZERO else combined.merge(nested)
	return combined

func _toggle_sound(enabled: bool) -> void:
	if is_instance_valid(audio_manager):
		audio_manager.set_sound_enabled(enabled)
	var button := get_tree().get_first_node_in_group("sound_toggle")
	if button is Button:
		button.text = "SOUND ON" if enabled else "SOUND OFF"

func _play_ui_sound() -> void:
	if is_instance_valid(audio_manager):
		audio_manager.play_sfx("ui")

func _set_mode(mode: String) -> void:
	current_mode = mode
	placement_armed = true
	if is_instance_valid(mode_label):
		mode_label.text = "SELECTED: " + mode.replace("_", " ").to_upper() + " • TAP ONCE"
	if is_instance_valid(asset_preview_title):
		asset_preview_title.text = "UNACHAGUA: " + mode.replace("_", " ").to_upper()
	_set_status("Umechagua " + mode.replace("_", " ").to_upper() + " • gusa ardhi mara moja kuweka, au CANCEL kuacha")

func _cancel_placement() -> void:
	placement_armed = false
	current_mode = "select"
	if is_instance_valid(mode_label):
		mode_label.text = "MODE: CAMERA / SELECT"
	if is_instance_valid(asset_preview_title):
		asset_preview_title.text = "CAMERA MODE • HAKUNA JENGO LILILOCHAGULIWA"
	_set_status("CAMERA MODE: vuta kwa kidole kimoja kuzungusha; vidole viwili kusogeza na kuzoom. Hakuna kitakachojengwa mpaka uchague kifaa.")

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			camera_dragging = event.pressed
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom_camera(-3.0)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom_camera(3.0)
	elif event is InputEventMouseMotion and camera_dragging:
		_apply_camera_drag(event.relative)

func _unhandled_input(event: InputEvent) -> void:
	# Touch gestures are handled only when GUI controls did not consume the event.
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_points[event.index] = event.position
			if touch_points.size() == 1:
				touch_start = event.position
				touch_moved = false
				touch_multi = false
			else:
				touch_multi = true
				touch_moved = true
				pinch_distance = _current_pinch_distance()
				pinch_midpoint = _current_pinch_midpoint()
		else:
			if touch_points.size() == 1 and not touch_moved and not touch_multi:
				_place_at_screen_position(event.position)
			touch_points.erase(event.index)
			if touch_points.is_empty():
				touch_multi = false
			camera_dragging = false
	elif event is InputEventScreenDrag:
		touch_points[event.index] = event.position
		if touch_points.size() >= 2:
			touch_multi = true
			touch_moved = true
			var new_distance := _current_pinch_distance()
			var new_midpoint := _current_pinch_midpoint()
			if pinch_distance > 0.0:
				_zoom_camera((pinch_distance - new_distance) * 0.055)
			_pan_camera(new_midpoint - pinch_midpoint)
			pinch_distance = new_distance
			pinch_midpoint = new_midpoint
		elif event.position.distance_to(touch_start) > 12.0:
			touch_moved = true
			_apply_camera_drag(event.relative)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_place_at_screen_position(event.position)

func _current_pinch_distance() -> float:
	if touch_points.size() < 2:
		return 0.0
	var positions: Array = touch_points.values()
	var first_position: Vector2 = positions[0]
	var second_position: Vector2 = positions[1]
	return first_position.distance_to(second_position)

func _current_pinch_midpoint() -> Vector2:
	if touch_points.size() < 2:
		return Vector2.ZERO
	var positions: Array = touch_points.values()
	return ((positions[0] as Vector2) + (positions[1] as Vector2)) * 0.5

func _apply_camera_drag(relative: Vector2) -> void:
	camera_pivot.rotation.y -= relative.x * 0.0045
	camera.rotation.x = clampf(camera.rotation.x - relative.y * 0.0032, deg_to_rad(-72), deg_to_rad(-18))

func _pan_camera(relative: Vector2) -> void:
	var distance := camera.position.length()
	var right := camera.global_basis.x
	var forward := -camera.global_basis.z
	right.y = 0.0
	forward.y = 0.0
	if right.length_squared() > 0.001:
		right = right.normalized()
	if forward.length_squared() > 0.001:
		forward = forward.normalized()
	camera_pivot.position -= right * relative.x * distance * 0.0011
	camera_pivot.position += forward * relative.y * distance * 0.0011
	camera_pivot.position.x = clampf(camera_pivot.position.x, -CITY_LIMIT, CITY_LIMIT)
	camera_pivot.position.z = clampf(camera_pivot.position.z, -CITY_LIMIT, CITY_LIMIT)

func _zoom_camera(amount: float) -> void:
	var distance := camera.position.length()
	camera.position = camera.position.normalized() * clampf(distance + amount, 22.0, 150.0)

func _place_at_screen_position(screen_position: Vector2) -> void:
	if rail_switch_mode:
		var switch_point: Variant = _intersect_terrain_ray(screen_position)
		if switch_point == null:
			_set_status("Gusa sehemu ya reli inayoonekana.")
			return
		var snapped_switch_point: Vector3 = switch_point
		snapped_switch_point.x = snappedf(snapped_switch_point.x, GRID)
		snapped_switch_point.z = snappedf(snapped_switch_point.z, GRID)
		_apply_player_rail_switch(snapped_switch_point)
		return
	if not placement_armed:
		var inspect_point: Variant = _intersect_terrain_ray(screen_position)
		if inspect_point != null:
			if move_selected_mode:
				_relocate_selected_building(inspect_point)
			else:
				_select_city_item(inspect_point)
		return
	# Keep the selected tool locally, then consume the one-shot placement.
	# A later screen tap cannot accidentally create a second building.
	var selected_mode := current_mode
	placement_armed = false
	current_mode = "select"
	if is_instance_valid(mode_label):
		mode_label.text = "MODE: CAMERA / SELECT"
	if is_instance_valid(asset_preview_title):
		asset_preview_title.text = "CAMERA MODE • HAKUNA JENGO LILILOCHAGULIWA"
	var point_result: Variant = _intersect_terrain_ray(screen_position)
	if point_result == null:
		_set_status("Huwezi kujenga hapa: gusa sehemu ya ardhi inayoonekana.")
		return
	var point: Vector3 = point_result
	point.x = snappedf(point.x, GRID)
	point.z = snappedf(point.z, GRID)
	point.y = _terrain_height(point.x, point.z)
	if absf(point.x) > CITY_LIMIT - GRID or absf(point.z) > CITY_LIMIT - GRID:
		_play_sound("error")
		_set_status("Outside city boundary")
		return
	if selected_mode == "buy_plot":
		_buy_plot(point)
	elif selected_mode == "erase":
		_erase_at(point)
	else:
		_place_item(selected_mode, point)

func _intersect_terrain_ray(screen_position: Vector2) -> Variant:
	# March the ray against the procedural height field, not a flat y=0 plane.
	var origin := camera.project_ray_origin(screen_position)
	var direction := camera.project_ray_normal(screen_position).normalized()
	if direction.y >= -0.0001:
		return null
	var previous_t := 0.0
	var previous_point := origin
	var previous_gap := previous_point.y - _terrain_height(previous_point.x, previous_point.z)
	for step in range(1, 601):
		var distance := float(step) * 1.5
		var sample_point := origin + direction * distance
		var gap := sample_point.y - _terrain_height(sample_point.x, sample_point.z)
		if previous_gap >= 0.0 and gap <= 0.0:
			var low := previous_t
			var high := distance
			for refine in 14:
				var middle := (low + high) * 0.5
				var candidate := origin + direction * middle
				var candidate_gap := candidate.y - _terrain_height(candidate.x, candidate.z)
				if candidate_gap > 0.0:
					low = middle
				else:
					high = middle
			var result := origin + direction * ((low + high) * 0.5)
			result.y = _terrain_height(result.x, result.z)
			return result
		previous_t = distance
		previous_point = sample_point
		previous_gap = gap
	return null

func _place_item(kind: String, point: Vector3) -> void:
	# Core transport infrastructure is always free and unlocked, even in Career mode.
	var free_infrastructure := kind in ["road", "road_2lane", "road_4lane", "dirt_road", "rail", "tunnel", "bridge"]
	var required_level := _required_level(kind)
	if not creative_mode and not free_infrastructure and player_level < required_level:
		_set_status("TIGRESS: " + kind.replace("_", " ") + " unlocks at level " + str(required_level))
		return
	var key := _cell_key(point)
	if not creative_mode and not free_infrastructure and not _is_plot_owned(point):
		_play_sound("error")
		_set_status("Land not owned. Select BUY LAND and purchase this plot first.")
		return
	if occupied.has(key):
		_play_sound("error")
		_set_status("Plot already occupied")
		return
	if _is_building_kind(kind):
		var slope := _terrain_slope(point)
		var mountain_zone := Vector2(point.x, point.z).length() >= 64.0 and Vector2(point.x, point.z).length() <= 96.0
		if mountain_zone:
			var mountain_ready := BuildingCatalog.is_mountain_building(kind) and mountain_building_pads.has(key) and slope <= 0.42
			if not mountain_ready:
				_play_sound("error")
				_set_status("Mountain construction is limited to marked, safe pads and hillside-compatible buildings.")
				return
		elif slope > 0.20:
			_play_sound("error")
			_set_status("This building needs flatter land. Choose a marked mountain pad or a flatter city plot.")
			return
	if _is_building_kind(kind) and _has_road_clearance(point):
		_play_sound("error")
		_set_status("Cannot build on or directly beside a road. Leave a clear building setback.")
		return
	var catalog_entry := BuildingCatalog.get_entry(kind)
	var catalog_cost := int(catalog_entry.get("cost", BUILD_COSTS.get(kind, 0)))
	var cost: int = 0 if creative_mode or free_infrastructure else catalog_cost
	if money < cost:
		_play_sound("error")
		_set_status("Not enough coins")
		return
	money -= cost
	_add_city_item(kind, point, true)
	_play_sound("build")
	_refresh_stats()
	_set_status(kind.capitalize() + " built • -" + str(cost) + " coins")

func _is_building_kind(kind: String) -> bool:
	return BuildingCatalog.is_building(kind) or kind in ["residential", "commercial", "industrial", "industrial_food", "industrial_brick", "industrial_modern", "industrial_steel", "industrial_warehouse", "industrial_depot", "industrial_workshop", "skyscraper", "hospital", "school", "school_campus", "police", "fire_station", "clinic", "power", "water", "waste", "water_tower", "sewage_plant", "container_crane"]

func _has_road_clearance(point: Vector3) -> bool:
	# Check all eight neighbouring cells: road tiles include wide carriageways,
	# kerbs and sidewalks, so buildings need a full plot of separation.
	for dx in [-GRID, 0.0, GRID]:
		for dz in [-GRID, 0.0, GRID]:
			if dx == 0.0 and dz == 0.0:
				continue
			var nearby_key := _cell_key(point + Vector3(dx, 0.0, dz))
			if road_network.has(nearby_key):
				return true
	return false


func _required_level(kind: String) -> int:
	var catalog_level := BuildingCatalog.required_level(kind)
	if BuildingCatalog.is_building(kind):
		return catalog_level
	match kind:
		"rail", "station", "bus_stop":
			return 4
		"road_4lane", "bridge", "water_pipe", "sewer", "power_line":
			return 7
		"hospital", "fire_station", "school", "water_tower":
			return 10
		"harbor", "container_crane", "sewage_plant":
			return 15
		"skyscraper", "wind_turbine":
			return 20
		"industrial_food":
			return 3
		"industrial_brick":
			return 5
		"industrial_modern":
			return 8
		"industrial_warehouse":
			return 10
		"industrial_depot":
			return 12
		"industrial_steel":
			return 15
		"industrial_workshop":
			return 18
		"power_transformer", "park_fountain":
			return 25
	return 1


func _cell_key(point: Vector3) -> String:
	return str(roundi(point.x / GRID)) + ":" + str(roundi(point.z / GRID))

func _add_city_item(kind: String, point: Vector3, record: bool) -> void:
	var root := Node3D.new()
	root.name = kind.capitalize()
	root.position = Vector3(point.x, _terrain_height(point.x, point.z), point.z)
	city_items.add_child(root)
	var item_level := 1
	for saved_entry in placed_items:
		if str(saved_entry.get("kind", "")) == kind and is_equal_approx(float(saved_entry.get("x", 99999.0)), point.x) and is_equal_approx(float(saved_entry.get("z", 99999.0)), point.z):
			item_level = clampi(int(saved_entry.get("level", 1)), 1, 3)
			break
	root.set_meta("building_level", item_level)
	match kind:
		"road":
			_build_road(root)
		"road_2lane", "road_4lane", "dirt_road":
			_build_road_variant(root, kind)
		"tunnel":
			_build_tunnel(root)
		"rail":
			_build_rail(root)
		"drainage":
			_build_drainage(root)
		"canal":
			_build_canal(root)
		"harbor":
			_build_harbor(root)
		"bridge":
			_build_bridge(root)
		"roundabout":
			_build_roundabout(root)
		"power_line":
			_build_utility_pipe(root, Color(0.95, 0.78, 0.12))
		"water_pipe":
			_build_utility_pipe(root, Color(0.08, 0.38, 0.82))
		"sewer":
			_build_utility_pipe(root, Color(0.30, 0.32, 0.34))
		"culvert":
			_build_culvert(root)
		"station":
			_build_station(root)
		"hospital", "school", "school_campus", "police", "fire_station", "water_tower", "sewage_plant", "wind_turbine", "container_crane", "excavator", "bus_stop", "park_fountain", "power_transformer":
			_build_city_asset(root, kind)
		"residential":
			# Each upgrade is a visibly taller apartment tower, not a single-storey house.
			_build_building(root, [4, 8, 12][item_level - 1], Color(0.77, 0.67, 0.48), "home")
			root.scale = Vector3(1.0 + 0.06 * float(item_level - 1), 1.0, 1.0 + 0.06 * float(item_level - 1))
		"commercial":
			# Retail blocks grow into mid-rise offices and high-rise commercial towers.
			_build_building(root, [4, 8, 12][item_level - 1], Color(0.36, 0.61, 0.76), "shop")
			root.scale = Vector3(1.0 + 0.06 * float(item_level - 1), 1.0, 1.0 + 0.06 * float(item_level - 1))
		"industrial":
			_build_building(root, [3, 4, 5][item_level - 1], Color(0.59, 0.61, 0.62), "factory")
			root.scale = Vector3(1.0 + 0.05 * float(item_level - 1), 1.0, 1.0 + 0.05 * float(item_level - 1))
		"industrial_food", "industrial_brick", "industrial_modern", "industrial_steel", "industrial_warehouse", "industrial_depot", "industrial_workshop":
			_build_industrial_model(root, kind)
		"skyscraper":
			_build_building(root, 12, Color(0.24, 0.38, 0.52), "tower")
		"residential_midrise", "residential_highrise", "commercial_office", "mall", "industrial_advanced", "hotel", "stadium", "university", "museum", "airport", "solar_plant":
			_build_progression_building(root, kind)
		"park":
			_build_park(root)
		"tree":
			_build_tree(root)
		"power", "water", "clinic", "waste":
			_build_service(root, kind)
		_:
			if BuildingCatalog.is_building(kind):
				_build_progression_building(root, kind)
			else:
				root.queue_free()
				return
	occupied[_cell_key(point)] = true
	if kind in ["road", "road_2lane", "road_4lane", "dirt_road", "bridge", "roundabout"]:
		var road_key := _cell_key(point)
		var road_height := _terrain_height(point.x, point.z) + (0.83 if kind == "bridge" else 0.18)
		road_network[road_key] = Vector3(point.x, road_height, point.z)
		road_network_revision += 1
		road_nodes[road_key] = root
		_orient_road_neighborhood(point)
		var grid_x := roundi(point.x / GRID)
		var grid_z := roundi(point.z / GRID)
		if (grid_x % 4 == 0 and grid_z == 0) or (grid_z % 4 == 0 and grid_x == 0):
			_build_streetlight(root)
	if kind in ["rail", "station"]:
		var rail_key := _cell_key(point)
		var rail_height := _terrain_height(point.x, point.z) + 0.43
		_align_rail_to_terrain(root, point)
		# Grade-separated railway crossing: the train rises over the main road
		# and descends back to ground level over a 32 m approach, never sharing
		# the road surface or cutting through road traffic.
		if kind == "rail" and absf(point.x - 3.0 * GRID) < 0.1 and absf(point.z) <= 40.0:
			# Hold the track 4.4 m above the road corridor, then use a long,
			# gradual approach so the starter dirt road can pass continuously below.
			var rail_overpass_lift := 4.4 - maxf(0.0, absf(point.z) - 24.0) * 0.275
			root.position.y += rail_overpass_lift
			rail_height += rail_overpass_lift
		rail_network[rail_key] = Vector3(point.x, rail_height, point.z)
		if kind == "rail":
			_create_rail_signal(root, rail_key)
	if record:
		placed_items.append({"kind": kind, "x": point.x, "z": point.z})
		_check_tigress_mission()

func _build_industrial_model(root: Node3D, kind: String) -> void:
	var path := _asset_scene_path(kind)
	if path == "" or not ResourceLoader.exists(path):
		_build_building(root, 4, Color(0.59, 0.61, 0.62), "factory")
		return
	var packed := load(path) as PackedScene
	if packed == null:
		_build_building(root, 4, Color(0.59, 0.61, 0.62), "factory")
		return
	var model := packed.instantiate() as Node3D
	if model == null:
		return
	model.name = kind.capitalize()
	model.scale = Vector3.ONE * 0.34
	_enhance_model_materials(model)
	root.add_child(model)


func _build_city_asset(root: Node3D, kind: String) -> void:
	if not CITY_ASSET_SCENES.has(kind):
		root.queue_free()
		return
	var packed: PackedScene = CITY_ASSET_SCENES[kind]
	var asset := packed.instantiate() as Node3D
	if asset == null:
		root.queue_free()
		return
	asset.name = kind.capitalize()
	asset.scale = Vector3.ONE * 0.34
	_enhance_model_materials(asset)
	root.add_child(asset)

func _orient_road_neighborhood(point: Vector3) -> void:
	for offset in [Vector3.ZERO, Vector3(GRID, 0, 0), Vector3(-GRID, 0, 0), Vector3(0, 0, GRID), Vector3(0, 0, -GRID)]:
		var tile_point: Vector3 = point + (offset as Vector3)
		var key := _cell_key(tile_point)
		if not road_nodes.has(key):
			continue
		var has_x := road_network.has(_cell_key(tile_point + Vector3(GRID, 0, 0))) or road_network.has(_cell_key(tile_point + Vector3(-GRID, 0, 0)))
		var has_z := road_network.has(_cell_key(tile_point + Vector3(0, 0, GRID))) or road_network.has(_cell_key(tile_point + Vector3(0, 0, -GRID)))
		var road_node: Node3D = road_nodes[key]
		var yaw := PI * 0.5 if has_x and not has_z else 0.0
		_align_road_to_terrain(road_node, tile_point, yaw)

func _align_road_to_terrain(road_node: Node3D, point: Vector3, yaw: float) -> void:
	# Keep road tiles on the cardinal routing grid. Tilting the entire tile
	# rotated its kerbs and sidewalks into the hillside, creating exposed shards.
	road_node.position.y = _terrain_height(point.x, point.z)
	road_node.basis = Basis(Vector3.UP, yaw)
	# Rebuild the terrain-conforming surface after its final cardinal heading is
	# known; otherwise its sampled world heights would use the pre-rotation basis.
	for child in road_node.get_children():
		if child is MeshInstance3D and child.name == "TerrainConformingAsphalt":
			var width := float(child.get_meta("road_width", 6.55))
			var depth := float(child.get_meta("road_depth", GRID + 2.55))
			var at: Vector3 = child.get_meta("road_origin", Vector3(0, 0.02, 0))
			road_node.remove_child(child)
			child.free()
			_road_surface(road_node, width, depth, at)

func _build_streetlight(root: Node3D) -> void:
	# One detailed lamp at regular intervals keeps the road network readable
	# without creating an excessive number of real-time lights on mobile GPUs.
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.045
	pole_mesh.bottom_radius = 0.075
	pole_mesh.height = 3.35
	pole.mesh = pole_mesh
	pole.position = Vector3(1.62, 1.76, 0.0)
	pole.material_override = _material(Color(0.16, 0.18, 0.20), 0.72, 0.32)
	root.add_child(pole)
	_box(root, Vector3(0.08, 0.08, 1.05), Vector3(1.62, 3.38, -0.42), Color(0.16, 0.18, 0.20), 0.65, 0.35)
	var lamp := MeshInstance3D.new()
	var lamp_mesh := SphereMesh.new()
	lamp_mesh.radius = 0.16
	lamp_mesh.height = 0.22
	lamp.mesh = lamp_mesh
	lamp.position = Vector3(1.62, 3.31, -0.88)
	var lamp_material := _material(Color(1.0, 0.83, 0.48), 0.0, 0.25)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(1.0, 0.66, 0.28)
	lamp_material.emission_energy_multiplier = 1.6
	lamp.material_override = lamp_material
	root.add_child(lamp)
	var light := SpotLight3D.new()
	light.name = "StreetLightBeam"
	light.position = Vector3(1.62, 3.25, -0.88)
	light.rotation.x = -PI * 0.5
	light.light_color = Color(1.0, 0.78, 0.48)
	light.light_energy = 0.0
	light.spot_range = 9.0
	light.spot_angle = 68.0
	light.shadow_enabled = false
	root.add_child(light)
	street_lights.append(light)

func _road_asphalt_material() -> StandardMaterial3D:
	if is_instance_valid(asphalt_material_cache):
		return asphalt_material_cache
	var image := Image.create(512, 512, false, Image.FORMAT_RGBA8)
	var noise := FastNoiseLite.new()
	noise.seed = 842731
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.045
	noise.fractal_octaves = 5
	noise.fractal_gain = 0.56
	for y in 512:
		for x in 512:
			var coarse := noise.get_noise_2d(float(x), float(y))
			var grain := noise.get_noise_2d(float(x) * 3.7, float(y) * 3.7)
			var speckle := noise.get_noise_2d(float(x) * 11.0, float(y) * 11.0)
			var value := clampf(0.34 + coarse * 0.09 + grain * 0.045 + speckle * 0.022, 0.16, 0.52)
			image.set_pixel(x, y, Color(value, value * 1.015, value * 1.035, 1.0))
	asphalt_material_cache = StandardMaterial3D.new()
	# Use the licensed Poly Haven asphalt PBR maps already in the project;
	# retain the procedural grain as a fallback if a texture cannot be loaded.
	var asphalt_albedo := load("res://assets/textures/terrain/asphalt_albedo.jpg") as Texture2D
	var asphalt_normal := load("res://assets/textures/terrain/asphalt_normal.jpg") as Texture2D
	if asphalt_albedo != null:
		asphalt_material_cache.albedo_texture = asphalt_albedo
	else:
		asphalt_material_cache.albedo_texture = ImageTexture.create_from_image(image)
	if asphalt_normal != null:
		asphalt_material_cache.normal_enabled = true
		asphalt_material_cache.normal_texture = asphalt_normal
		asphalt_material_cache.normal_scale = 0.32
	# Dark charcoal finish keeps the main carriageway visibly asphalt-black even
	# when the imported albedo texture is brighter than the target mobile display.
	asphalt_material_cache.albedo_color = Color(0.14, 0.15, 0.16)
	asphalt_material_cache.roughness = 0.91
	asphalt_material_cache.cull_mode = BaseMaterial3D.CULL_DISABLED
	asphalt_material_cache.metallic = 0.0
	asphalt_material_cache.uv1_scale = Vector3(0.32, 0.32, 0.32)
	return asphalt_material_cache

func _road_surface(root: Node3D, width: float, depth: float, at: Vector3) -> MeshInstance3D:
	# Subdivide the asphalt ribbon and sample the height field at every vertex.
	# Adjacent tiles share the same world-space edge heights, preventing wedges
	# from appearing where the terrain grade changes.
	var surface := MeshInstance3D.new()
	surface.name = "TerrainConformingAsphalt"
	const SUBDIVISIONS := 4
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	for z_index in range(SUBDIVISIONS + 1):
		for x_index in range(SUBDIVISIONS + 1):
			var local_x := -width * 0.5 + width * float(x_index) / float(SUBDIVISIONS)
			var local_z := -depth * 0.5 + depth * float(z_index) / float(SUBDIVISIONS)
			var world_corner := root.to_global(at + Vector3(local_x, 0.0, local_z))
			var world_surface := Vector3(world_corner.x, _terrain_height(world_corner.x, world_corner.z) + 0.16, world_corner.z)
			vertices.append(root.to_local(world_surface))
			uvs.append(Vector2(float(x_index) / float(SUBDIVISIONS), float(z_index) / float(SUBDIVISIONS)))
	var indices := PackedInt32Array()
	for z_index in range(SUBDIVISIONS):
		for x_index in range(SUBDIVISIONS):
			var p00 := z_index * (SUBDIVISIONS + 1) + x_index
			var p10 := p00 + 1
			var p01 := p00 + SUBDIVISIONS + 1
			var p11 := p01 + 1
			indices.append_array(PackedInt32Array([p00, p11, p10, p00, p01, p11]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var normals := PackedVector3Array()
	for _vertex in vertices:
		normals.append(Vector3.UP)
	arrays[Mesh.ARRAY_NORMAL] = normals
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	surface.mesh = mesh
	surface.position = at
	surface.set_meta("road_width", width)
	surface.set_meta("road_depth", depth)
	surface.set_meta("road_origin", at)
	surface.material_override = _road_asphalt_material()
	root.add_child(surface)
	return surface

func _build_road(root: Node3D) -> void:
	# Continuous asphalt carriageway. Sidewalk and curb pieces are deliberately
	# not stamped per 4 m tile: their overlapping corners created white shards.
	_road_surface(root, 6.55, GRID + 2.55, Vector3(0, 0.02, 0))
	# Lane markings are inset and kept short so they cannot cross tile seams.
	for offset in [-0.075, 0.075]:
		_box(root, Vector3(0.045, 0.018, GRID), Vector3(offset, 0.17, 0), Color(0.96, 0.72, 0.12), 0.0, 0.48)
	for z in [-1.35, 1.35]:
		_box(root, Vector3(0.045, 0.018, 0.72), Vector3(-1.48, 0.17, z), Color(0.92, 0.92, 0.86), 0.0, 0.5)
		_box(root, Vector3(0.045, 0.018, 0.72), Vector3(1.48, 0.17, z), Color(0.92, 0.92, 0.86), 0.0, 0.5)

func _build_road_variant(root: Node3D, kind: String) -> void:
	if kind == "dirt_road":
		# Broad laterite track remains a separate surface type.
		_box(root, Vector3(GRID, 0.12, GRID), Vector3(0, -0.01, 0), Color(0.31, 0.22, 0.13), 0.0, 1.0)
		_box(root, Vector3(2.75, 0.055, GRID), Vector3(0, 0.075, 0), Color(0.48, 0.34, 0.21), 0.0, 0.98)
		for x in [-0.78, 0.78]:
			_box(root, Vector3(0.34, 0.035, GRID), Vector3(x, 0.105, 0), Color(0.25, 0.19, 0.13), 0.0, 1.0)
		for z in [-1.2, 1.2]:
			_box(root, Vector3(2.45, 0.018, 0.12), Vector3(0, 0.115, z), Color(0.56, 0.41, 0.27), 0.0, 1.0)
		return
	# Slight overlap along the travel axis makes connected cardinal cells form
	# one uninterrupted asphalt ribbon. The mesh follows terrain at 5x5 samples.
	_road_surface(root, 6.55, GRID + 2.55, Vector3(0, 0.02, 0))
	# Remove tile-by-tile sidewalks and raised kerbs: they intersect at bends and
	# on sloped terrain. Road edges are now clean asphalt/terrain boundaries.
	if kind == "road_4lane":
		for offset in [-0.14, 0.0, 0.14]:
			_box(root, Vector3(0.045, 0.018, GRID), Vector3(offset, 0.17, 0), Color(0.96, 0.72, 0.12), 0.0, 0.48)
	else:
		for offset in [-0.075, 0.075]:
			_box(root, Vector3(0.045, 0.018, GRID), Vector3(offset, 0.17, 0), Color(0.96, 0.72, 0.12), 0.0, 0.48)
)