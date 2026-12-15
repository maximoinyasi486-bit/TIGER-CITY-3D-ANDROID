extends Node3D
## TIGER-CITY-3D — Android-first city builder for Godot 4.4.
## Procedural 3D city assets are generated at runtime; coastal terrain is clipped to a curved natural shoreline.
## Heavy traffic uses the repository-generated, material-batched articulated high-detail truck GLB asset; keep the asset import validated.
## Rail close-range assets include separately licensed detailed CC0 models; keep their provenance and categories intact.

const GRID := 4.0
const CITY_LIMIT := 96.0
const LAND_LIMIT := 200.0
const WORLD_LIMIT := 520.0
const SAVE_PATH := "user://tiger_city_save.json"
const SAVE_VERSION := 6
const SAVE_TMP_PATH := "user://tiger_city_save.tmp"
const SAVE_BACKUP_PATH := "user://tiger_city_save.bak"
const CitySaveStore = preload("res://scripts/city_save_store.gd")
const RoadRouter = preload("res://scripts/road_router.gd")
const BusTransit = preload("res://scripts/bus_transit.gd")
const RailOperations = preload("res://scripts/rail_operations.gd")
const RailPassengers = preload("res://scripts/rail_passengers.gd")
const RailTimetable = preload("res://scripts/rail_timetable.gd")
const RailGeometry = preload("res://scripts/rail_geometry.gd")
const BuildingCatalog = preload("res://scripts/building_catalog.gd")
const ShipCatalog = preload("res://scripts/ship_catalog.gd")
const MilitaryCatalog = preload("res://scripts/military_catalog.gd")
const ShipNavigation = preload("res://scripts/ship_navigation_service.gd")
const CoastalAssetFactory = preload("res://scripts/coastal_asset_factory.gd")
const PLOT_SIZE := 8.0
const PLOT_PRICE := 3500

const ROAD_ASSET_PATHS := {
	"four_lane": "res://assets/models/roads/four_lane/four-lane-divided-road.glb",
	"intersection": "res://assets/models/roads/four_lane/four-way-road-intersection.glb",
	"traffic_light": "res://assets/models/roads/four_lane/horizontal-traffic-light.glb",
	"street_lamp": "res://assets/models/roads/four_lane/cast-iron-street-lamp.glb",
	"highway_bridge": "res://assets/models/roads/four_lane/beam-highway-bridge.glb",
	"dirt_road": "res://assets/models/roads/dirt/dirt-road.glb"
}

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
var ship_navigation: ShipNavigation
var street_lights: Array[SpotLight3D] = []
var surface_texture_cache: Dictionary = {}
var surface_normal_cache: Dictionary = {}
var canal_water_rebuild_pending := false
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

const ACQUIRED_CATALOGUE_MODELS := {
	"park": "res://assets/models/buildings_hd/gridfall/park.glb",
	"stadium": "res://assets/models/buildings_hd/gridfall/stadium.glb",
	"station": "res://assets/models/buildings_hd/gridfall/train_station.glb",
	"airport": "res://assets/models/buildings_hd/gridfall/airport.glb",
	"public_cityhall": "res://assets/models/buildings_hd/gridfall/city_hall.glb",
	"utilities_landfill": "res://assets/models/buildings_hd/gridfall/landfill.glb",
	"solar_plant": "res://assets/models/buildings_hd/gridfall/solar_farm.glb",
	"wind_turbine": "res://assets/models/buildings_hd/gridfall/wind_farm.glb",
	"hospital": "res://assets/models/buildings_hd/gridfall/hospital.glb",
	"clinic": "res://assets/catalogue_verified/models/services/hospital-building-mint.glb",
	"police": "res://assets/models/buildings_hd/gridfall/police_station.glb",
	"power": "res://assets/models/buildings_hd/gridfall/coal_plant.glb",
	"industrial_grab3d": "res://assets/catalogue_verified/models/industrial/factory-grab3d.glb",
	"water": "res://assets/models/buildings_hd/gridfall/water_pump.glb",
	"sewage_plant": "res://assets/models/buildings_hd/gridfall/sewage_plant.glb",
	"water_tower": "res://assets/catalogue_verified/models/utilities/water-tower-innerscene.glb",
	"transport_logistics": "res://assets/catalogue_verified/models/industrial/warehouse-grab3d.glb",
	"port_lighthouse": "res://assets/models/coastal_assets/TIGER_CITY_3D_Assets/Waterfront/Lighthouse/lighthouse.glb",
	"park_playground": "res://assets/models/buildings_hd/tiger_custom/park_playground.glb",
	"park_botanical": "res://assets/models/buildings_hd/tiger_custom/park_botanical.glb",
	"park_fountain": "res://assets/models/buildings_hd/tiger_custom/park_fountain.glb",
	"museum": "res://assets/models/buildings_hd/tiger_custom/museum.glb",
	"leisure_cinema": "res://assets/models/buildings_hd/tiger_custom/leisure_cinema.glb",
	"leisure_aquarium": "res://assets/models/buildings_hd/tiger_custom/leisure_aquarium.glb",
	"leisure_mountain_resort": "res://assets/models/buildings_hd/tiger_custom/leisure_mountain_resort.glb",
	"education_library": "res://assets/models/buildings_hd/tiger_custom/education_library.glb",
	"education_research": "res://assets/models/buildings_hd/tiger_custom/education_research.glb",
	"transport_bus_depot": "res://assets/models/buildings_hd/tiger_custom/transport_bus_depot.glb",
	"transport_metro": "res://assets/models/buildings_hd/tiger_custom/transport_metro.glb",
	"transport_airport": "res://assets/models/buildings_hd/tiger_custom/transport_airport.glb",
	"harbor": "res://assets/models/buildings_hd/tiger_custom/harbor.glb",
	"transport_tram_depot": "res://assets/models/buildings_hd/tiger_custom/transport_tram_depot.glb",
	"public_ambulance": "res://assets/models/buildings_hd/tiger_custom/public_ambulance.glb",
	"public_disaster": "res://assets/models/buildings_hd/tiger_custom/public_disaster.glb",
	"public_courthouse": "res://assets/models/buildings_hd/tiger_custom/public_courthouse.glb",
	"waste": "res://assets/models/buildings_hd/tiger_custom/waste.glb",
	"utilities_recycling": "res://assets/models/buildings_hd/tiger_custom/utilities_recycling.glb",
	"port_container_terminal": "res://assets/models/buildings_hd/tiger_custom/port_container_terminal.glb",
	"port_passenger_terminal": "res://assets/models/buildings_hd/tiger_custom/port_passenger_terminal.glb",
	"port_shipyard": "res://assets/models/buildings_hd/tiger_custom/port_shipyard.glb",
	"port_customs": "res://assets/models/buildings_hd/tiger_custom/port_customs.glb",
	"port_fish_market": "res://assets/models/buildings_hd/tiger_custom/port_fish_market.glb",
	"school": "res://assets/models/real_city/civic/unique_five/school.glb",
	"education_secondary": "res://assets/models/real_city/civic/unique_five/education_secondary.glb",
	"education_college": "res://assets/models/real_city/civic/unique_five/education_college.glb",
	"university": "res://assets/models/real_city/civic/unique_five/university.glb",
	"utilities_incinerator": "res://assets/models/real_city/civic/unique_five/utilities_incinerator.glb",
	"port_coast_guard": "res://assets/models/buildings_hd/tiger_custom/port_coast_guard.glb"
}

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
	# DaySkyHDRI069A 1K panorama (mobile-compressed JPG variant).
	# Keep the established ambient light, fog, tonemapping and directional sun below.
	var day_sky := load("res://assets/sky/DaySkyHDRI069A_1K.tres") as Sky
	if day_sky != null:
		environment.sky = day_sky
	else:
		push_warning("DaySkyHDRI069A is missing; using the safe procedural fallback.")
		environment.sky = Sky.new()
		var fallback_sky := ProceduralSkyMaterial.new()
		fallback_sky.sky_top_color = Color(0.12, 0.27, 0.48)
		fallback_sky.sky_horizon_color = Color(0.72, 0.79, 0.84)
		fallback_sky.ground_bottom_color = Color(0.12, 0.15, 0.12)
		fallback_sky.ground_horizon_color = Color(0.35, 0.39, 0.32)
		environment.sky.sky_material = fallback_sky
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
	_create_ocean_water()
	var coastal_assets := CoastalAssetFactory.create_coastal_set()
	city_items.add_child(coastal_assets)
	_create_terrain_rock_assets()
	_create_terrain_vegetation()
	# Do not place a fixed-height curb along the city perimeter: the terrain
	# is intentionally hilly there, so the old curb was buried in some places
	# and exposed as broken black/white shards in others.
	_initialize_starting_plots()
	_create_plot_overlay()
	_create_starting_roads()
	_setup_ship_navigation()
	_create_starting_district()
	_create_neighboring_cities()


func _ensure_terrain_noise() -> void:
	if terrain_broad_noise == null:
		terrain_broad_noise = FastNoiseLite.new()
		terrain_broad_noise.seed = 731942
		terrain_broad_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		terrain_broad_noise.frequency = 0.018
		terrain_broad_noise.fractal_octaves = 4
	if terrain_ridge_noise == null:
		terrain_ridge_noise = FastNoiseLite.new()
		terrain_ridge_noise.seed = 29481
		terrain_ridge_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		terrain_ridge_noise.frequency = 0.042
	if terrain_biome_noise == null:
		terrain_biome_noise = FastNoiseLite.new()
		terrain_biome_noise.seed = 518207
		terrain_biome_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		terrain_biome_noise.frequency = 0.026
		terrain_biome_noise.fractal_octaves = 3


func _coastline_z(world_x: float) -> float:
	_ensure_terrain_noise()
	# Large deterministic bays and headlands remain visible at regional camera zoom.
	# Secondary wavelets and low-frequency noise break up the sinusoidal silhouette.
	var broad := sin(world_x * 0.0082 + 0.7) * 24.0
	var secondary := sin(world_x * 0.021 + 1.9) * 10.0
	var local := sin(world_x * 0.057 - 0.4) * 3.0
	var noise := terrain_broad_noise.get_noise_2d(world_x * 0.48, 913.0) * 6.0
	return 222.0 + broad + secondary + local + noise


func _create_ocean_water() -> void:
	# Wide, continuous sandy foreshore follows the exact same coast as the terrain cut.
	# The wider 36 m strip is deliberately readable from the regional and close cameras.
	const HALF_WIDTH := 540.0
	const X_STEPS := 720
	const BEACH_LANDWARD := 24.0
	const BEACH_SEAWARD := 12.0
	var beach_surface := SurfaceTool.new()
	beach_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x_index in range(X_STEPS):
		var x0 := -HALF_WIDTH + float(x_index) * (HALF_WIDTH * 2.0 / float(X_STEPS))
		var x1 := -HALF_WIDTH + float(x_index + 1) * (HALF_WIDTH * 2.0 / float(X_STEPS))
		var z00 := _coastline_z(x0) - BEACH_LANDWARD
		var z01 := _coastline_z(x0) + BEACH_SEAWARD
		var z10 := _coastline_z(x1) - BEACH_LANDWARD
		var z11 := _coastline_z(x1) + BEACH_SEAWARD
		var p00 := Vector3(x0, -0.105, z00)
		var p01 := Vector3(x0, -0.112, z01)
		var p10 := Vector3(x1, -0.105, z10)
		var p11 := Vector3(x1, -0.112, z11)
		for point in [p00, p01, p10, p10, p01, p11]:
			beach_surface.set_uv(Vector2(point.x / 10.0, point.z / 6.0))
			beach_surface.add_vertex(point)
	beach_surface.generate_normals()
	var beach := MeshInstance3D.new()
	beach.name = "NaturalSandyBeach"
	beach.mesh = beach_surface.commit()
	beach.material_override = _material(Color(0.86, 0.75, 0.55), 0.0, 0.98)
	add_child(beach)

	var sea_surface := SurfaceTool.new()
	sea_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SEA_ROWS := 300
	for x_index in range(X_STEPS):
		var x0 := -HALF_WIDTH + float(x_index) * (HALF_WIDTH * 2.0 / float(X_STEPS))
		var x1 := -HALF_WIDTH + float(x_index + 1) * (HALF_WIDTH * 2.0 / float(X_STEPS))
		var shore0 := _coastline_z(x0) + BEACH_SEAWARD
		var shore1 := _coastline_z(x1) + BEACH_SEAWARD
		for row in range(SEA_ROWS):
			var t0 := float(row) / float(SEA_ROWS)
			var t1 := float(row + 1) / float(SEA_ROWS)
			var z00 := shore0 + (520.0 - shore0) * t0
			var z01 := shore0 + (520.0 - shore0) * t1
			var z10 := shore1 + (520.0 - shore1) * t0
			var z11 := shore1 + (520.0 - shore1) * t1
			var p00 := Vector3(x0, -0.105, z00)
			var p01 := Vector3(x0, -0.105, z01)
			var p10 := Vector3(x1, -0.105, z10)
			var p11 := Vector3(x1, -0.105, z11)
			for point in [p00, p01, p10, p10, p01, p11]:
				sea_surface.set_uv(Vector2(point.x / 24.0, point.z / 24.0))
				sea_surface.add_vertex(point)
	# Weld shared grid vertices before normal generation. Without indexing,
	# every triangle keeps a separate flat normal and the ocean reads as tiles.
	sea_surface.index()
	sea_surface.generate_normals()
	var sea := MeshInstance3D.new()
	sea.name = "CurvedOpenOcean"
	sea.mesh = sea_surface.commit()
	var sea_material := ShaderMaterial.new()
	sea_material.shader = preload("res://shaders/canal_water.gdshader")
	sea_material.set_shader_parameter("deep_water", Color(0.008, 0.075, 0.19, 1.0))
	sea_material.set_shader_parameter("shallow_water", Color(0.025, 0.28, 0.48, 1.0))
	sea.material_override = sea_material
	add_child(sea)

func _create_ocean_ships() -> void:
	# Showcase the imported cargo vessel and the CC0 Dutch Ship Medium sailing model.
	var vessel_models := [
		{"name": "OceanCargoShip_00", "path": "res://assets/models/maritime/cargo_ship.glb"},
		{"name": "OceanSailingShip_01", "path": "res://assets/models/maritime/dutch_ship_medium/dutch_ship_medium.gltf"}
	]
	for index in vessel_models.size():
		var ship := Node3D.new()
		ship.name = str(vessel_models[index].name)
		ship.position = Vector3(-48.0, 0.16, 264.0) if index == 0 else Vector3(10.0, 0.16, 376.0)
		ship.set_meta("ocean_ship", true)
		ship.set_meta("ocean_lane_z", ship.position.z)
		ship.set_meta("water_base_y", ship.position.y)
		ship.set_meta("water_hull_length", 16.0 if index == 0 else 9.0)
		ship.set_meta("water_hull_beam", 4.2 if index == 0 else 2.8)
		if index == 0:
			ship.set_meta("navigation_vessel_id", "cargo_ship_01")
		var ship_path := str(vessel_models[index].path)
		if ResourceLoader.exists(ship_path):
			var ship_scene := load(ship_path) as PackedScene
			if ship_scene:
				var model := ship_scene.instantiate() as Node3D
				if model:
					_orient_asset_forward_x(model)
					if index == 1:
						model.scale = Vector3.ONE * 1.25
					ship.add_child(model)
		if ship.get_child_count() == 0:
			push_error("Required ocean vessel model failed to load: " + ship_path)
		city_items.add_child(ship)
		ships.append(ship)


func _setup_ship_navigation() -> void:
	# Rebuild the navigable graph from the actual canal tiles in the live scene.
	# Canal meshes are four metres long; rotated east-west segments are sampled
	# along their local Z axis after applying the node's world transform.
	ship_navigation = ShipNavigation.new()
	for child in city_items.get_children():
		if not child is Node3D or not str(child.name).begins_with("Canal_"):
			continue
		var canal := child as Node3D
		var axis := Vector3(0.0, 0.0, GRID).rotated(Vector3.UP, canal.rotation.y)
		var cell := ship_navigation.world_to_cell(canal.global_position)
		var next_cell := ship_navigation.world_to_cell(canal.global_position + axis)
		var center := cell
		ship_navigation.register_water_cell(center, Vector3(canal.global_position.x, 0.16, canal.global_position.z))
		ship_navigation.register_water_cell(next_cell, Vector3(canal.global_position.x + axis.x, 0.16, canal.global_position.z + axis.z))
	# The southern canal mouth opens into the ocean; this short approach is
	# deliberately registered as water, not as a straight-line shortcut.
	ship_navigation.connect_water_run(Vector2i(-12, 60), Vector2i(-12, 66))
	ship_navigation.register_ocean_cell(Vector2i(-12, 66))
	ship_navigation.register_berth("main_port_berth", Vector2i(-12, 60))
	ship_navigation.register_vessel("cargo_ship_01", 80)
	ship_navigation.dispatch_to_berth("cargo_ship_01", "main_port_berth")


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


func _terrain_height(_world_x: float, _world_z: float) -> float:
	# The city map is intentionally level: no hills, ridges, valleys or mountain relief.
	return -0.16

func _terrain_slope(point: Vector3) -> float:
	# Maximum local grade sampled around the plot, expressed as rise/run.
	var sample := 2.0
	var dx := (_terrain_height(point.x + sample, point.z) - _terrain_height(point.x - sample, point.z)) / (sample * 2.0)
	var dz := (_terrain_height(point.x, point.z + sample) - _terrain_height(point.x, point.z - sample)) / (sample * 2.0)
	return Vector2(dx, dz).length()

func _terrain_color(_height: float, world_x: float, world_z: float) -> Color:
	_ensure_terrain_noise()
	# A uniform, level urban plain: no outer rocky ring, foothills or mountain-coloured horizon.
	var biome := terrain_biome_noise.get_noise_2d(world_x, world_z)
	var detail := terrain_ridge_noise.get_noise_2d(world_x * 2.6, world_z * 2.6)
	var soil_weight := clampf(0.20 + maxf(0.0, -biome) * 0.12 + absf(detail) * 0.05, 0.16, 0.34)
	var grass_weight := 1.0 - soil_weight
	return Color(grass_weight, soil_weight, 0.0, 1.0)


func _coastline_intersection(a: Vector3, b: Vector3) -> Vector3:
	# Solve against the actual curved coast, not the straight chord between
	# two sampled shoreline values. This prevents vertices leaking into the sea.
	var low := 0.0
	var high := 1.0
	var low_distance := a.z - _coastline_z(a.x)
	for _iteration in range(28):
		var middle := (low + high) * 0.5
		var point := a.lerp(b, middle)
		var distance := point.z - _coastline_z(point.x)
		if (distance <= 0.0) == (low_distance <= 0.0):
			low = middle
		else:
			high = middle
	return a.lerp(b, (low + high) * 0.5)


func _append_coastal_terrain_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	_ensure_terrain_noise()
	var input: Array[Vector3] = [a, b, c]
	var clipped: Array[Vector3] = []
	for index in range(input.size()):
		var current: Vector3 = input[index]
		var next: Vector3 = input[(index + 1) % input.size()]
		var current_distance := current.z - _coastline_z(current.x)
		var next_distance := next.z - _coastline_z(next.x)
		var current_inside := current_distance <= 0.0
		var next_inside := next_distance <= 0.0
		if current_inside:
			clipped.append(current)
		if current_inside != next_inside:
			var denominator := current_distance - next_distance
			if absf(denominator) > 0.00001:
				clipped.append(_coastline_intersection(current, next))
	if clipped.size() < 3:
		return
	for index in range(1, clipped.size() - 1):
		for point in [clipped[0], clipped[index], clipped[index + 1]]:
			surface.set_color(_terrain_color(point.y, point.x, point.z))
			surface.set_uv(Vector2(point.x / 34.0, point.z / 34.0))
			surface.add_vertex(point)


func _create_terrain_mesh() -> void:
	# The entire playable world, including its distant perimeter, is a level plain.
	_ensure_terrain_noise()
	# Extend the level world far beyond the player's starter-city boundary so
	# neighboring towns and regional transport corridors are part of the same map.
	const TERRAIN_HALF_SIZE := 540.0
	const TERRAIN_STEPS := 216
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
			# Clip each terrain triangle against the interpolated shoreline. This
			# creates an exact continuous coast edge instead of dropping whole 5 m
			# grid cells (the source of the previous stair-step silhouette).
			_append_coastal_terrain_triangle(surface, p00, p01, p10)
			_append_coastal_terrain_triangle(surface, p10, p01, p11)
	# Weld identical grid vertices for a continuous flat ground surface.
	surface.index()
	surface.generate_normals()
	var terrain_mesh := surface.commit()
	var terrain := MeshInstance3D.new()
	terrain.name = "FlatCityGround"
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
	# Flat-city mode removes all mountain and rock outcrop props.
	return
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
	# Flat-city mode keeps the full terrain plane clear of hill-only woodland belts.
	return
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
	# A small starter district is granted; all surrounding land must be purchased.
	for plot_x in range(23, 27):
		for plot_z in range(23, 26):
			owned_plots[str(plot_x) + ":" + str(plot_z)] = true

func _plot_key(point: Vector3) -> String:
	var plot_x := clampi(floori((point.x + LAND_LIMIT) / PLOT_SIZE), 0, int((LAND_LIMIT * 2.0) / PLOT_SIZE) - 1)
	var plot_z := clampi(floori((point.z + LAND_LIMIT) / PLOT_SIZE), 0, int((LAND_LIMIT * 2.0) / PLOT_SIZE) - 1)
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
	var plot_count := int((LAND_LIMIT * 2.0) / PLOT_SIZE)
	var connected_service_cells := _service_map_connected_cells() if service_map_mode != "OFF" else {}
	for plot_x in plot_count:
		for plot_z in plot_count:
			var x0 := -LAND_LIMIT + float(plot_x) * PLOT_SIZE + 0.12
			var x1 := x0 + PLOT_SIZE - 0.24
			var z0 := -LAND_LIMIT + float(plot_z) * PLOT_SIZE + 0.12
			var z1 := z0 + PLOT_SIZE - 0.24
			var key := str(plot_x) + ":" + str(plot_z)
			var plot_center := Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5)
			var tint := Color(0.20, 0.68, 0.28, 0.13) if owned_plots.has(key) else Color(0.78, 0.55, 0.16, 0.10)
			if service_map_mode != "OFF":
				tint = _service_map_plot_color(plot_center, connected_service_cells)
			for vertex in [Vector3(x0, _terrain_height(x0, z0) + 0.12, z0), Vector3(x1, _terrain_height(x1, z0) + 0.12, z0), Vector3(x1, _terrain_height(x1, z1) + 0.12, z1), Vector3(x0, _terrain_height(x0, z0) + 0.12, z0), Vector3(x1, _terrain_height(x1, z1) + 0.12, z1), Vector3(x0, _terrain_height(x0, z1) + 0.12, z1)]:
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

func _create_neighboring_cities() -> void:
	# Four substantial satellite cities are visible across the same flat regional world.
	# Their street grids, mixed-use blocks and service/industrial edges make them read
	# as settlements rather than isolated decorative building clusters.
	var region_root := Node3D.new()
	region_root.name = "RegionalNeighborCities"
	add_child(region_root)
	var towns := [
		{"name": "NORTHFIELD", "center": Vector3(0.0, 0.0, -340.0), "seed": 11},
		{"name": "EASTPORT", "center": Vector3(340.0, 0.0, 0.0), "seed": 23},
		{"name": "SOUTHGATE", "center": Vector3(0.0, 0.0, 150.0), "seed": 37},
		{"name": "WESTHAVEN", "center": Vector3(-340.0, 0.0, 0.0), "seed": 49}
	]
	var arterial_material := _material(Color(0.20, 0.21, 0.20), 0.02, 0.88)
	var local_road_material := _material(Color(0.27, 0.28, 0.26), 0.01, 0.92)
	for town in towns:
		var center: Vector3 = town["center"]
		var town_name := str(town["name"])
		var seed_value := int(town["seed"])
		var is_north_south := absf(center.z) > 0.1
		# Continuous regional arterial meets each settlement's central boulevard.
		var arterial := MeshInstance3D.new()
		var arterial_mesh := BoxMesh.new()
		arterial_mesh.size = Vector3(10.0, 0.14, 260.0) if is_north_south else Vector3(260.0, 0.14, 10.0)
		arterial.mesh = arterial_mesh
		arterial.position = Vector3(center.x * 0.617647, 0.025, center.z * 0.617647)
		arterial.material_override = arterial_material
		region_root.add_child(arterial)
		# A connected 3-by-3 street grid gives the satellite town a readable urban footprint.
		for street_offset in [-36.0, 0.0, 36.0]:
			var cross_street := MeshInstance3D.new()
			var cross_mesh := BoxMesh.new()
			cross_mesh.size = Vector3(112.0, 0.12, 7.0) if is_north_south else Vector3(7.0, 0.12, 112.0)
			cross_street.mesh = cross_mesh
			cross_street.position = center + (Vector3(street_offset, 0.035, 0.0) if is_north_south else Vector3(0.0, 0.035, street_offset))
			cross_street.material_override = local_road_material
			region_root.add_child(cross_street)
		for street_offset in [-36.0, 0.0, 36.0]:
			var longitudinal_street := MeshInstance3D.new()
			var longitudinal_mesh := BoxMesh.new()
			longitudinal_mesh.size = Vector3(7.0, 0.12, 112.0) if is_north_south else Vector3(112.0, 0.12, 7.0)
			longitudinal_street.mesh = longitudinal_mesh
			longitudinal_street.position = center + (Vector3(0.0, 0.035, street_offset) if is_north_south else Vector3(street_offset, 0.035, 0.0))
			longitudinal_street.material_override = local_road_material
			region_root.add_child(longitudinal_street)
		var name_tag := Label3D.new()
		name_tag.name = town_name + "_RegionalSign"
		name_tag.text = town_name + "  •  REGIONAL CITY"
		name_tag.font_size = 56
		name_tag.pixel_size = 0.014
		name_tag.position = center + Vector3(0.0, 22.0, -62.0)
		name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		name_tag.modulate = Color(0.94, 0.96, 0.91)
		region_root.add_child(name_tag)
		# 6 x 6 mixed-use blocks (36 buildings per town), with varied heights and silhouettes.
		for building_index in range(36):
			var row := building_index / 6
			var column := building_index % 6
			var local_x := (float(column) - 2.5) * 15.0
			var local_z := (float(row) - 2.5) * 15.0
			var building_root := Node3D.new()
			building_root.name = town_name + "_Building_%02d" % building_index
			building_root.position = center + Vector3(local_x, 0.0, local_z)
			region_root.add_child(building_root)
			var style := "home"
			var floors := 2 + ((building_index * 3 + seed_value) % 7)
			var paint := Color(0.72, 0.65, 0.53)
			if building_index % 6 == 1 or building_index % 6 == 4:
				style = "shop"
				floors = 2 + (building_index % 5)
				paint = Color(0.63, 0.70, 0.72)
			elif building_index % 6 == 3:
				style = "factory"
				floors = 2 + (building_index % 4)
				paint = Color(0.58, 0.60, 0.55)
			_build_building(building_root, floors, paint, style)
	_set_status("Regional world expanded: four connected neighboring cities with 144 mixed-use buildings.")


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
	# Extend the river upstream into the mainland, then south from the starter
	# district to the coastal port. The upstream and coastal runs share the same
	# grid and water height, forming one continuous inland-to-ocean waterway.
	for z in range(-8, 11):
		_add_city_item("canal", Vector3(-12.0 * GRID, 0, float(z) * GRID), false)
	for z in range(11, 61):
		_add_city_item("canal", Vector3(-12.0 * GRID, 0, float(z) * GRID), false)
	# Keep the existing east-west city road connected across the new inland
	# river reach with a grade-level bridge rather than paving over the water.
	_add_city_item("bridge", Vector3(-12.0 * GRID, 0, 0.0), false)
	var inland_river_bridge := city_items.get_child(city_items.get_child_count() - 1) as Node3D
	if is_instance_valid(inland_river_bridge):
		inland_river_bridge.rotation.y = PI * 0.5
	# A working cargo quay sits at the canal mouth beside the open sea.
	_add_city_item("harbor", Vector3(-11.0 * GRID, 0, 60.0 * GRID), false)
	var starter_harbor := city_items.get_child(city_items.get_child_count() - 1) as Node3D
	if is_instance_valid(starter_harbor):
		starter_harbor.rotation.y = -PI * 0.5
	_create_ocean_ships()
	# Permanent starter rail corridor continues across the flat northern district.
	for z in range(-40, 46, 1):
		_add_city_item("rail", Vector3(3.0 * GRID, 0, float(z) * GRID), false)
	# Flat-map layout has no mountain portal; keep the starter railway open and grade-level.
	# A permanent modern passenger station is placed directly on the starter rail.
	_add_city_item("station", Vector3(3.0 * GRID, 0, -32.0), false)
	_create_canal_boat()
	_create_mountain_access_roads()
	_rebuild_road_surface_network()


func _create_mountain_building_pads() -> void:
	# Legacy entry point retained for existing startup flow; flat terrain has no mountain pads.
	mountain_building_pads.clear()

func _create_mountain_access_roads() -> void:
	# No mountain perimeter roads or hillside building pads exist in flat-city mode.
	mountain_building_pads.clear()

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
	_set_dashboard_icon(save_button, "device-floppy")
	top_row.add_child(save_button)
	level_label = Label.new()
	level_label.text = "LEVEL 1 / 50"
	top_row.add_child(level_label)
	var tigress_button := Button.new()
	tigress_button.text = "🐅 TIGRESS TASK"
	tigress_button.custom_minimum_size = Vector2(140, 42)
	tigress_button.pressed.connect(_show_tigress_mission)
	_set_dashboard_icon(tigress_button, "clipboard-list")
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

	# City Control Center is the primary dashboard and opens automatically on every new/load session.
	var center_button := Button.new()
	center_button.text = "☰  CITY CONTROL CENTER"
	center_button.custom_minimum_size = Vector2(224, 48)
	center_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	center_button.offset_left = -238
	center_button.offset_top = 86
	center_button.offset_right = -12
	center_button.offset_bottom = 134
	_set_dashboard_icon(center_button, "building-community")
	layer.add_child(center_button)
	# The construction catalogue stays hidden until the player opens it.
	var side := PanelContainer.new()
	city_control_panel = side

	side.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	side.offset_left = -286
	side.offset_top = 140
	side.offset_right = -10
	side.offset_bottom = -76
	side.visible = true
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
	_set_dashboard_icon(service_map_button, "chart-bar")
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
	build_title.text = "BUILD CATALOGUE • 76 BUILDINGS"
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
	var military_tab := Button.new()
	military_tab.name = "MilitaryCatalogueTab"
	military_tab.text = "🛡 MILITARY"
	military_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	military_tab.pressed.connect(_show_military_catalogue)
	catalogue_tabs.add_child(military_tab)
	var ships_tab := Button.new()
	ships_tab.name = "ShipsCatalogueTab"
	ships_tab.text = "🚢 SHIPS"
	ships_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ships_tab.pressed.connect(_show_ships_catalogue)
	catalogue_tabs.add_child(ships_tab)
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

	_apply_reference_dashboard_layout(layer, top, side, bottom)


func _dashboard_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.018, 0.075, 0.14, 0.94)
	style.border_color = Color(0.12, 0.48, 0.78, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(13)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style


func _dashboard_label(text_value: String, font_size: int = 14, color_value: Color = Color(0.94, 0.97, 1.0)) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color_value)
	return label


func _apply_reference_dashboard_layout(layer: CanvasLayer, legacy_top: Control, legacy_side: Control, legacy_bottom: Control) -> void:
	# Recompose the existing live controls into the approved 16:9 reference layout.
	# The legacy panels are hidden only after their functional controls are reparented.
	legacy_top.visible = false
	legacy_side.visible = false
	legacy_bottom.visible = false

	var top_panel := PanelContainer.new()
	top_panel.name = "ReferenceDashboardTopBar"
	top_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_panel.offset_left = 10
	top_panel.offset_top = 8
	top_panel.offset_right = -10
	top_panel.offset_bottom = 82
	top_panel.add_theme_stylebox_override("panel", _dashboard_panel_style())
	layer.add_child(top_panel)
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 12)
	top_panel.add_child(top_row)
	var brand := _dashboard_label("TIGER CITY 3D", 21)
	brand.custom_minimum_size.x = 205
	top_row.add_child(brand)
	var metrics := [
		{"name":"DashboardMoney","title":"TREASURY","value":"$ 25,000","color":Color(0.45,1.0,0.55)},
		{"name":"DashboardPopulation","title":"POPULATION","value":"0","color":Color(0.35,0.75,1.0)},
		{"name":"DashboardIncome","title":"INCOME","value":"$ 0","color":Color(0.45,1.0,0.55)},
		{"name":"DashboardExpenses","title":"EXPENSES","value":"$ 0","color":Color(1.0,0.45,0.42)},
		{"name":"DashboardHappiness","title":"HAPPINESS","value":"100%","color":Color(1.0,0.83,0.25)},
		{"name":"DashboardLevel","title":"CITY LEVEL","value":"LVL 1","color":Color(0.35,0.75,1.0)}
	]
	for metric in metrics:
		var metric_box := VBoxContainer.new()
		metric_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		metric_box.add_theme_constant_override("separation", 0)
		var heading := _dashboard_label(str(metric.title), 9, Color(0.68,0.81,0.93))
		metric_box.add_child(heading)
		var value := _dashboard_label(str(metric.value), 16, metric.color)
		value.name = str(metric.name)
		metric_box.add_child(value)
		top_row.add_child(metric_box)
	var settings_button := Button.new()
	settings_button.text = "⚙"
	settings_button.custom_minimum_size = Vector2(48, 48)
	settings_button.tooltip_text = "City settings"
	top_row.add_child(settings_button)
	var pause_button := Button.new()
	pause_button.text = "Ⅱ"
	pause_button.custom_minimum_size = Vector2(48, 48)
	pause_button.tooltip_text = "Pause / resume"
	pause_button.pressed.connect(func(): get_tree().paused = not get_tree().paused)
	top_row.add_child(pause_button)

	var left_panel := PanelContainer.new()
	left_panel.name = "ReferenceDashboardNavigation"
	left_panel.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	left_panel.offset_left = 10
	left_panel.offset_top = 96
	left_panel.offset_right = 190
	left_panel.offset_bottom = -250
	left_panel.add_theme_stylebox_override("panel", _dashboard_panel_style())
	layer.add_child(left_panel)
	var left_list := VBoxContainer.new()
	left_list.add_theme_constant_override("separation", 5)
	left_panel.add_child(left_list)
	var nav_title := _dashboard_label("CITY MANAGEMENT", 12, Color(0.45,0.82,1.0))
	left_list.add_child(nav_title)
	if is_instance_valid(mission_label):
		mission_label.reparent(left_list)
	if is_instance_valid(mission_claim_button):
		mission_claim_button.text = "CLAIM MISSION"
		mission_claim_button.reparent(left_list)
	var creative_toggle := find_child("CreativeBuildToggle", true, false) as Button
	if is_instance_valid(creative_toggle):
		creative_toggle.custom_minimum_size = Vector2(0, 36)
		creative_toggle.reparent(left_list)
	var nav_items := [
		["CITY OVERVIEW","⌂",Callable(self,"_update_control_center_report")],
		["BUILDINGS","▦",Callable(self,"_show_all_buildings_catalogue")],
		["ROADS","▤",Callable(self,"_on_build_tool_selected").bind("road")],
		["TRANSPORT","▣",Callable(self,"_on_build_tool_selected").bind("rail")],
		["ELECTRICITY","ϟ",Callable(self,"_on_build_tool_selected").bind("power")],
		["WATER","♢",Callable(self,"_on_build_tool_selected").bind("water")],
		["HEALTH","✚",Callable(self,"_on_build_tool_selected").bind("hospital")],
		["EDUCATION","◇",Callable(self,"_on_build_tool_selected").bind("school")],
		["POLICE","★",Callable(self,"_on_build_tool_selected").bind("police")],
		["MISSIONS","⚑",Callable(self,"_show_tigress_mission")]
	]
	for item in nav_items:
		var nav_button := Button.new()
		nav_button.text = str(item[1]) + "  " + str(item[0])
		nav_button.custom_minimum_size = Vector2(0, 37)
		nav_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav_button.pressed.connect(item[2])
		left_list.add_child(nav_button)

	var right_panel := PanelContainer.new()
	right_panel.name = "ReferenceSelectedBuildingPanel"
	right_panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	right_panel.offset_left = -278
	right_panel.offset_top = 96
	right_panel.offset_right = -10
	right_panel.offset_bottom = -250
	right_panel.add_theme_stylebox_override("panel", _dashboard_panel_style())
	layer.add_child(right_panel)
	var right_col := VBoxContainer.new()
	right_col.add_theme_constant_override("separation", 7)
	right_panel.add_child(right_col)
	right_col.add_child(_dashboard_label("SELECTED BUILDING", 15, Color(0.45,0.82,1.0)))
	var selected_info := find_child("SelectedBuildingDetails", true, false) as Control
	if is_instance_valid(selected_info):
		selected_info.reparent(right_col)
	var preview_title := asset_preview_title
	if is_instance_valid(preview_title):
		preview_title.reparent(right_col)
	if is_instance_valid(preview_subviewport):
		var preview_container := preview_subviewport.get_parent()
		if preview_container is Control:
			preview_container.custom_minimum_size = Vector2(0, 145)
			preview_container.reparent(right_col)
	var move_button := find_child("MoveSelectedBuilding", true, false) as Button
	var upgrade_button := find_child("UpgradeSelectedBuilding", true, false) as Button
	var demolish_button := find_child("DemolishSelectedBuilding", true, false) as Button
	for action_button in [upgrade_button, move_button, demolish_button]:
		if is_instance_valid(action_button):
			action_button.custom_minimum_size = Vector2(0, 42)
			action_button.reparent(right_col)
	var service_button := service_map_button
	if is_instance_valid(service_button):
		service_button.custom_minimum_size = Vector2(0, 40)
		service_button.reparent(right_col)
	var tax_label := tax_rate_label
	var tax_slider := find_child("CityTaxRateSlider", true, false) as Control
	if is_instance_valid(tax_label):
		right_col.add_child(_dashboard_label("CITY TAX RATE", 11, Color(0.68,0.81,0.93)))
		tax_label.reparent(right_col)
	if is_instance_valid(tax_slider):
		tax_slider.reparent(right_col)

	var bottom_panel := PanelContainer.new()
	bottom_panel.name = "ReferenceBuildingCatalogue"
	bottom_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_panel.offset_left = 200
	bottom_panel.offset_top = -238
	bottom_panel.offset_right = -294
	bottom_panel.offset_bottom = -10
	bottom_panel.add_theme_stylebox_override("panel", _dashboard_panel_style())
	layer.add_child(bottom_panel)
	var catalogue_col := VBoxContainer.new()
	catalogue_col.add_theme_constant_override("separation", 5)
	bottom_panel.add_child(catalogue_col)
	catalogue_col.add_child(_dashboard_label("BUILDING CATALOGUE", 15, Color(0.45,0.82,1.0)))
	var category_row := HBoxContainer.new()
	catalogue_col.add_child(category_row)
	var category_buttons := [
		["RESIDENTIAL",Callable(self,"_show_all_buildings_catalogue")],
		["COMMERCIAL",Callable(self,"_show_all_buildings_catalogue")],
		["INDUSTRIAL",Callable(self,"_show_industries_catalogue")],
		["SERVICES",Callable(self,"_show_all_buildings_catalogue")],
		["MILITARY",Callable(self,"_show_military_catalogue")],
		["SHIPS",Callable(self,"_show_ships_catalogue")]
	]
	for item in category_buttons:
		var category_button := Button.new()
		category_button.text = str(item[0])
		category_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		category_button.pressed.connect(item[1])
		category_row.add_child(category_button)
	if is_instance_valid(build_scroll):
		build_scroll.custom_minimum_size = Vector2(0, 145)
		build_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		build_grid.columns = 6
		build_scroll.reparent(catalogue_col)

	var map_panel := PanelContainer.new()
	map_panel.name = "ReferenceMiniMapPanel"
	map_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	map_panel.offset_left = -284
	map_panel.offset_top = -230
	map_panel.offset_right = -10
	map_panel.offset_bottom = -10
	map_panel.add_theme_stylebox_override("panel", _dashboard_panel_style())
	layer.add_child(map_panel)
	var map_col := VBoxContainer.new()
	map_panel.add_child(map_col)
	map_col.add_child(_dashboard_label("CITY MAP", 12, Color(0.45,0.82,1.0)))
	var map_hint := _dashboard_label("REGIONAL VIEW  •  SELECT A SERVICE MAP TO INSPECT COVERAGE", 9, Color(0.68,0.81,0.93))
	map_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	map_col.add_child(map_hint)
	var map_button := Button.new()
	map_button.text = "SERVICE COVERAGE MAP"
	map_button.pressed.connect(_cycle_service_map)
	map_col.add_child(map_button)

	var status_bar := PanelContainer.new()
	status_bar.name = "ReferenceDashboardStatus"
	status_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	status_bar.offset_left = 10
	status_bar.offset_top = -44
	status_bar.offset_right = -10
	status_bar.offset_bottom = -6
	status_bar.add_theme_stylebox_override("panel", _dashboard_panel_style())
	layer.add_child(status_bar)
	var status_row := HBoxContainer.new()
	status_bar.add_child(status_row)
	var new_status := status_label
	if is_instance_valid(new_status):
		new_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		new_status.reparent(status_row)
	status_row.add_child(_dashboard_label("14:30  •  28°C  ☀", 12, Color(1.0,0.83,0.25)))
	_update_reference_dashboard_metrics()


func _update_reference_dashboard_metrics() -> void:
	var money_node := find_child("DashboardMoney", true, false) as Label
	var population_node := find_child("DashboardPopulation", true, false) as Label
	var income_node := find_child("DashboardIncome", true, false) as Label
	var expenses_node := find_child("DashboardExpenses", true, false) as Label
	var happiness_node := find_child("DashboardHappiness", true, false) as Label
	var level_node := find_child("DashboardLevel", true, false) as Label
	if is_instance_valid(money_node):
		money_node.text = "$ " + _format_compact_number(money)
	if is_instance_valid(population_node):
		population_node.text = _format_compact_number(population)
	if is_instance_valid(income_node):
		income_node.text = "$ " + _format_compact_number(income_per_minute) + "/hr"
	if is_instance_valid(expenses_node):
		expenses_node.text = "$ " + _format_compact_number(expenses_per_minute)
	if is_instance_valid(happiness_node):
		happiness_node.text = str(city_happiness) + "%"
	if is_instance_valid(level_node):
		level_node.text = "LVL " + str(player_level)


func _format_compact_number(value: int) -> String:
	if abs(value) >= 1000000:
		return "%.2fM" % (float(value) / 1000000.0)
	if abs(value) >= 1000:
		return "%.1fK" % (float(value) / 1000.0)
	return str(value)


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
	var display_name := str(entry.get("name", kind))
	# Every catalogue item receives its own rendered 3D thumbnail generated
	# from its own building profile, rather than a shared icon or text-only tile.
	var card := VBoxContainer.new()
	card.name = "BuildingCard_" + kind
	card.custom_minimum_size = Vector2(82, 126)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_constant_override("separation", 3)
	parent.add_child(card)

	var thumb_frame := SubViewportContainer.new()
	thumb_frame.name = "BuildingThumbnail"
	thumb_frame.custom_minimum_size = Vector2(112, 96)
	# Keep the viewport at its authored 112x96 render size instead of stretching
	# to the wider grid cell (which produced 147x96 textures in CI).
	thumb_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	thumb_frame.stretch = true
	card.add_child(thumb_frame)
	var thumb_view := SubViewport.new()
	thumb_view.name = "BuildingThumbnailViewport"
	thumb_view.size = Vector2i(224, 192)
	thumb_view.transparent_bg = false
	# Isolate each preview from the live city world. Without a private World3D,
	# the catalogue can inherit distant city geometry and produce muddy,
	# near-identical silhouettes in the thumbnail grid.
	thumb_view.own_world_3d = true
	thumb_view.msaa_3d = Viewport.MSAA_2X
	thumb_view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	thumb_frame.add_child(thumb_view)

	var preview_root := Node3D.new()
	preview_root.name = "BuildingThumbnailRoot"
	thumb_view.add_child(preview_root)
	var preview_environment := Environment.new()
	preview_environment.background_mode = Environment.BG_COLOR
	preview_environment.background_color = Color(0.055, 0.085, 0.12, 1.0)
	preview_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	preview_environment.ambient_light_color = Color(0.72, 0.78, 0.86)
	preview_environment.ambient_light_energy = 0.85
	preview_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var preview_world_environment := WorldEnvironment.new()
	preview_world_environment.environment = preview_environment
	preview_root.add_child(preview_world_environment)
	var preview_model := Node3D.new()
	preview_model.name = "Preview_" + kind
	_build_progression_building(preview_model, kind)
	preview_root.add_child(preview_model)

	var bounds := _collect_preview_bounds(preview_model)
	if bounds.size.length() < 0.01:
		bounds = AABB(Vector3(-3.0, 0.0, -3.0), Vector3(6.0, 6.0, 6.0))
	var center := bounds.get_center()
	var radius := maxf(bounds.size.length() * 0.5, 1.0)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(maxf(bounds.size.x, bounds.size.y), bounds.size.z) * 1.48
	camera.position = center + Vector3(radius * 1.65, radius * 1.15, radius * 1.9)
	camera.near = 0.01
	camera.far = maxf(300.0, radius * 12.0)
	preview_root.add_child(camera)
	camera.look_at(center, Vector3.UP)
	camera.current = true
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	light.light_energy = 1.55
	preview_root.add_child(light)
	var fill_light := OmniLight3D.new()
	fill_light.position = center + Vector3(-radius, radius * 1.1, radius)
	fill_light.light_energy = 0.65
	fill_light.omni_range = radius * 5.0
	preview_root.add_child(fill_light)

	var button := Button.new()
	button.name = "Build_" + kind
	button.text = display_name + "\nLV " + str(level) + " • " + str(entry.get("cost", 0)) + " coins"
	button.custom_minimum_size = Vector2(78, 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 9)
	var locked := not creative_mode and player_level < level
	button.disabled = locked
	if locked:
		button.modulate = Color(0.58, 0.58, 0.58, 0.9)
	button.tooltip_text = display_name + " • " + category + " • Unlock level " + str(level) + " • " + str(entry.get("cost", 0)) + " coins"
	var category_icon_asset := "building-community"
	if category == "Transport" or category == "Maritime":
		category_icon_asset = "train"
	elif category == "Public Services" or category == "Education":
		category_icon_asset = "hospital"
	elif category == "Leisure":
		category_icon_asset = "chart-bar"
	_set_dashboard_icon(button, category_icon_asset)
	button.add_to_group("catalog_build_button")
	button.set_meta("catalog_level", level)
	button.set_meta("catalog_kind", kind)
	button.set_meta("catalog_thumbnail", true)
	button.pressed.connect(_play_ui_sound)
	button.pressed.connect(_on_build_tool_selected.bind(kind))
	card.add_child(button)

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
	var icon_by_mode := {
		"residential": "building-community", "commercial": "building-community",
		"industrial": "building-community", "power": "bolt", "power_line": "bolt",
		"water": "droplet", "water_pipe": "droplet", "road": "road",
		"road_2lane": "road", "road_4lane": "road", "dirt_road": "road",
		"rail": "train", "station": "train", "hospital": "hospital",
		"clinic": "hospital", "waste": "trash", "erase": "trash",
		"buy_plot": "building-community", "sewer": "droplet"
	}
	if icon_by_mode.has(mode):
		_set_dashboard_icon(button, str(icon_by_mode[mode]))
	button.pressed.connect(_play_ui_sound)
	button.pressed.connect(_on_build_tool_selected.bind(mode))
	parent.add_child(button)

func _set_dashboard_icon(button: Button, icon_name: String) -> void:
	var icon_path := "res://assets/ui/tabler/%s.svg" % icon_name
	if ResourceLoader.exists(icon_path):
		button.icon = load(icon_path) as Texture2D
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER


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
		{"kind": "industrial_workshop", "title": "ADVANCED WORKSHOP", "description": "Specialist manufacturing", "level": 18},
		{"kind": "industrial_grab3d", "title": "GRAB3D FACTORY", "description": "Advanced industrial production", "level": 22}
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
	_set_status("Industry catalogue: %d of %d factories unlocked at city level %d." % [mini(entries.size(), maxi(0, player_level - 1) / 2 + 1), entries.size(), player_level])


func _show_military_catalogue() -> void:
	industry_catalogue_active = false
	if not is_instance_valid(build_scroll):
		return
	for child in build_scroll.get_children():
		if child == build_grid:
			build_grid.visible = false
		else:
			child.queue_free()
	var catalogue := VBoxContainer.new()
	catalogue.name = "MilitaryCatalogue"
	catalogue.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	build_scroll.add_child(catalogue)
	var intro := Label.new()
	intro.text = "MILITARY VEHICLE DEPOT • 7 IMPORTED 3D MODELS\\nChoose a vehicle to inspect its live 3D preview, then tap an owned plot to deploy it at your base."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	catalogue.add_child(intro)
	for entry in MilitaryCatalog.entries():
		var kind := str(entry.kind)
		var model_path := "res://" + str(entry.model)
		var model_available := ResourceLoader.exists(model_path)
		var unlocked := creative_mode or player_level >= int(entry.level)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(0, 142)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_catalogue_card(card, model_available and unlocked)
		catalogue.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)
		var thumb := SubViewportContainer.new()
		thumb.custom_minimum_size = Vector2(112, 120)
		thumb.stretch = true
		row.add_child(thumb)
		var view := SubViewport.new()
		view.size = Vector2i(224, 240)
		view.transparent_bg = false
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		thumb.add_child(view)
		if model_available:
			_mount_military_preview(view, model_path)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var title := Label.new()
		title.text = str(entry.name)
		title.add_theme_font_size_override("font_size", 14)
		details.add_child(title)
		var role := Label.new()
		role.text = str(entry.role)
		role.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.add_child(role)
		var status := Label.new()
		if not model_available:
			status.text = "MODEL FILE MISSING"
		elif not unlocked:
			status.text = "LOCKED • CITY LEVEL %d" % int(entry.level)
		else:
			status.text = "READY • %d COINS" % int(entry.cost)
		status.add_theme_color_override("font_color", Color(0.48, 0.92, 0.68) if model_available and unlocked else Color(0.95, 0.65, 0.36))
		details.add_child(status)
		var select_button := Button.new()
		select_button.text = "SELECT & DEPLOY"
		select_button.disabled = not (model_available and unlocked)
		select_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		select_button.pressed.connect(_on_build_tool_selected.bind(kind))
		details.add_child(select_button)
		if not model_available or not unlocked:
			card.modulate = Color(0.52, 0.52, 0.52, 0.86)
	_set_status("Military catalogue: 7 vehicle models listed; select an unlocked model to preview and deploy.")

func _mount_military_preview(view: SubViewport, model_path: String) -> void:
	for child in view.get_children():
		child.queue_free()
	# A SubViewport normally inherits the game's World3D. That exposed the
	# city buildings behind the catalogue model and made every thumbnail look
	# like the city. Give each vehicle preview a private, model-only world.
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_2X
	var root := Node3D.new()
	root.name = "MilitaryPreviewRoot"
	view.add_child(root)
	var preview_environment := Environment.new()
	preview_environment.background_mode = Environment.BG_COLOR
	preview_environment.background_color = Color(0.075, 0.095, 0.125, 1.0)
	preview_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	preview_environment.ambient_light_color = Color(0.72, 0.76, 0.82)
	preview_environment.ambient_light_energy = 0.8
	preview_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var preview_world_environment := WorldEnvironment.new()
	preview_world_environment.environment = preview_environment
	root.add_child(preview_world_environment)
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_warning("Military preview could not load: " + model_path)
		return
	var model := packed.instantiate() as Node3D
	if model == null:
		push_warning("Military preview root is not Node3D: " + model_path)
		return
	root.add_child(model)
	var bounds := _collect_preview_bounds(model)
	if bounds.size.length() < 0.01:
		push_warning("Military preview contains no measurable mesh bounds: " + model_path)
		return
	var center := bounds.get_center()
	var extent := bounds.size
	var radius := maxf(extent.length() * 0.5, 1.0)
	# Center each imported asset and use a distinct three-quarter view so
	# tanks, artillery, launchers and support vehicles are easy to tell apart.
	var pivot := Node3D.new()
	pivot.name = "MilitaryPreviewModelPivot"
	root.remove_child(model)
	root.add_child(pivot)
	pivot.add_child(model)
	model.position -= center
	var preview_yaw := {
		"type_m1a2": -24.0,
		"type_m109a6": 18.0,
		"type_m777": -42.0,
		"type_pac3": 32.0,
		"type_hq9": 8.0,
		"type_phl03": -12.0,
		"type_plz05": 42.0
	}
	var model_key := model_path.get_file().get_basename()
	pivot.rotation_degrees.y = float(preview_yaw.get(model_key, 22.0))
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(maxf(extent.x, extent.y), extent.z) * 1.2
	cam.position = Vector3(radius * 1.35, radius * 0.9, radius * 1.65)
	cam.near = 0.01
	cam.far = maxf(300.0, radius * 12.0)
	root.add_child(cam)
	# Node3D.look_at() requires the camera to be inside the active scene tree.
	# Calling it before add_child leaves the camera at its default orientation,
	# causing different military assets to render as identical preview images.
	cam.look_at(Vector3.ZERO, Vector3.UP)
	cam.current = true
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -32, 0)
	light.light_energy = 1.6
	root.add_child(light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-radius, radius * 1.4, radius)
	fill.light_energy = 0.8
	fill.omni_range = radius * 5.0
	root.add_child(fill)

func _build_military_post(root: Node3D) -> void:
	var entry := MilitaryCatalog.get_entry("military_post")
	var model_path := "res://" + str(entry.get("model", ""))
	if model_path.is_empty() or not ResourceLoader.exists(model_path):
		push_error("Military Post model resource missing: " + model_path)
		return
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_error("Military Post GLB could not be imported as PackedScene: " + model_path)
		return
	var base := packed.instantiate() as Node3D
	if base == null:
		push_error("Military Post GLB root is not Node3D")
		return
	root.add_child(base)
	_fit_military_model(base, 22.0)
	root.set_meta("military_post", true)
	root.set_meta("military_name", "Military Post Base")
	# Park one of the seven imported vehicles inside the base's internal yard.
	var vehicle_entry := MilitaryCatalog.get_entry("military_m1a2")
	var vehicle_path := "res://" + str(vehicle_entry.get("model", ""))
	if ResourceLoader.exists(vehicle_path):
		var vehicle_scene := load(vehicle_path) as PackedScene
		if vehicle_scene:
			var vehicle := vehicle_scene.instantiate() as Node3D
			if vehicle:
				base.add_child(vehicle)
				_fit_military_model(vehicle, 5.2)
				vehicle.position += Vector3(3.0, 0.0, 0.0)
				vehicle.set_meta("military_vehicle", true)
				vehicle.set_meta("military_kind", "military_m1a2")
				vehicle.set_meta("parked_in_military_post", true)

func _build_military_vehicle(root: Node3D, kind: String) -> void:
	var entry := MilitaryCatalog.get_entry(kind)
	var model_path := "res://" + str(entry.get("model", ""))
	if model_path.is_empty() or not ResourceLoader.exists(model_path):
		push_error("Military model resource missing: " + model_path)
		return
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_error("Military model could not be imported as PackedScene: " + model_path)
		return
	var model := packed.instantiate() as Node3D
	if model == null:
		push_error("Military model root is not Node3D: " + model_path)
		return
	root.add_child(model)
	_fit_military_model(model, 5.2)
	root.set_meta("military_vehicle", true)
	root.set_meta("military_kind", kind)
	root.set_meta("military_name", str(entry.get("name", kind)))

func _fit_military_model(model: Node3D, max_footprint: float) -> void:
	var bounds := AABB()
	var has_bounds := false
	var pending: Array[Node] = [model]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_node := current as MeshInstance3D
			if mesh_node.mesh != null:
				var relative := model.global_transform.affine_inverse() * mesh_node.global_transform
				var local_bounds: AABB = relative * mesh_node.mesh.get_aabb()
				bounds = local_bounds if not has_bounds else bounds.merge(local_bounds)
				has_bounds = true
		for child in current.get_children():
			pending.append(child)
	if not has_bounds or bounds.size.length() < 0.001:
		return
	var footprint := maxf(bounds.size.x, bounds.size.z)
	var scale_factor := max_footprint / maxf(footprint, 0.001)
	model.scale = Vector3.ONE * scale_factor
	model.position = Vector3(-bounds.get_center().x * scale_factor, -bounds.position.y * scale_factor, -bounds.get_center().z * scale_factor)

func _show_ships_catalogue() -> void:
	industry_catalogue_active = false
	if not is_instance_valid(build_scroll):
		return
	for child in build_scroll.get_children():
		if child == build_grid:
			build_grid.visible = false
		else:
			child.queue_free()
	var catalogue := VBoxContainer.new()
	catalogue.name = "ShipsCatalogue"
	catalogue.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	build_scroll.add_child(catalogue)
	var intro := Label.new()
	intro.text = "MARITIME FLEET • CHOOSE YOUR VESSEL\nShips require a verified 3D model before they can be purchased."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	catalogue.add_child(intro)
	for entry in ShipCatalog.entries():
		var kind := str(entry.get("kind", ""))
		var model_path := "res://" + str(entry.get("model", ""))
		var model_available := model_path != "" and ResourceLoader.exists(model_path)
		var unlocked := creative_mode or player_level >= int(entry.get("level", 1))
		var selectable := model_available and unlocked
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(0, 148)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_catalogue_card(card, selectable)
		catalogue.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)
		var thumb := SubViewportContainer.new()
		thumb.custom_minimum_size = Vector2(104, 112)
		thumb.stretch = true
		row.add_child(thumb)
		var view := SubViewport.new()
		view.size = Vector2i(208, 224)
		view.transparent_bg = false
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
		thumb.add_child(view)
		var root := Node3D.new()
		view.add_child(root)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var title := Label.new()
		title.text = str(entry.get("name", kind))
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.add_child(title)
		var description := Label.new()
		description.text = str(entry.get("description", "Maritime vessel"))
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.add_child(description)
		var status := Label.new()
		if not model_available:
			status.text = "MODEL NOT IMPORTED • NOT SELECTABLE"
			status.add_theme_color_override("font_color", Color(1.0, 0.62, 0.35))
		elif not unlocked:
			status.text = "LOCKED • REACH LEVEL %d" % int(entry.get("level", 1))
		else:
			status.text = "READY • %d COINS" % int(entry.get("cost", 0))
		status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.add_child(status)
		if model_available:
			var packed := load(model_path) as PackedScene
			if packed:
				var model := packed.instantiate() as Node3D
				if model:
					model.scale = Vector3.ONE * 0.34
					_orient_asset_forward_x(model)
					root.add_child(model)
					_enhance_model_materials(model)
					var bounds := _collect_preview_bounds(model)
					var center := bounds.get_center()
					var radius := maxf(bounds.size.length() * 0.5, 2.0)
					var cam := Camera3D.new()
					cam.position = center + Vector3(radius * 1.5, radius * 0.9, radius * 1.8)
					cam.look_at(center, Vector3.UP)
					root.add_child(cam)
					cam.current = true
					var light := DirectionalLight3D.new()
					light.rotation_degrees = Vector3(-38, -25, 0)
					light.light_energy = 1.5
					root.add_child(light)
		var choose := Button.new()
		choose.text = "SELECT / DEPLOY" if selectable else ("🔒 LEVEL LOCKED" if model_available else "MODEL REQUIRED")
		choose.disabled = not selectable
		choose.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choose.pressed.connect(_spawn_catalog_ship.bind(kind))
		details.add_child(choose)
		if not selectable:
			card.modulate = Color(0.64, 0.66, 0.68, 0.9)
	_set_status("Ship catalogue: %d vessel types listed; only verified imported models can be deployed." % ShipCatalog.entries().size())


func _spawn_catalog_ship(kind: String) -> void:
	var entry := ShipCatalog.get_entry(kind)
	if entry.is_empty():
		return
	var model_path := "res://" + str(entry.get("model", ""))
	if model_path.is_empty() or not ResourceLoader.exists(model_path):
		_set_status("This vessel is unavailable until its licensed 3D model is imported.")
		return
	var packed := load(model_path) as PackedScene
	if packed == null:
		_set_status("The vessel model could not be loaded.")
		return
	var cost := int(entry.get("cost", 0))
	if not creative_mode and money < cost:
		_set_status("Not enough coins to purchase this vessel.")
		return
	if not creative_mode:
		money -= cost
	var lane_z := 350.0 + float(ships.size() % 3) * 18.0
	var lane_x := -180.0 + float(ships.size() % 8) * 42.0
	_add_city_item(kind, Vector3(lane_x, 0.0, lane_z), true)
	_set_status("%s deployed to the ocean shipping lane." % str(entry.get("name", kind)))
	if not creative_mode:
		_save_city(false)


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
		"industrial_grab3d": return "res://assets/catalogue_verified/models/industrial/factory-grab3d.glb"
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
		"military_m1a2": return "res://assets/models/military/vehicles/type_m1a2.glb"
		"military_m109a6": return "res://assets/models/military/vehicles/type_m109a6.glb"
		"military_m777": return "res://assets/models/military/vehicles/type_m777.glb"
		"military_pac3": return "res://assets/models/military/vehicles/type_pac3.glb"
		"military_hq9": return "res://assets/models/military/vehicles/type_hq9.glb"
		"military_phl03": return "res://assets/models/military/vehicles/type_phl03.glb"
		"military_plz05": return "res://assets/models/military/vehicles/type_plz05.glb"
		_:
			if CITY_ASSET_SCENES.has(kind):
				return ""
	return ""

func _show_asset_preview(kind: String) -> void:
	if not is_instance_valid(preview_subviewport):
		return
	if kind.begins_with("military_"):
		var military_entry := MilitaryCatalog.get_entry(kind)
		asset_preview_title.text = str(military_entry.get("name", kind)).to_upper() + " • MILITARY 3D PREVIEW"
		_mount_military_preview(preview_subviewport, "res://" + str(military_entry.get("model", "")))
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
	elif BuildingCatalog.is_building(kind):
		asset = Node3D.new()
		_build_progression_building(asset, kind)
	elif CITY_ASSET_SCENES.has(kind):
		asset = (CITY_ASSET_SCENES[kind] as PackedScene).instantiate() as Node3D
	if asset == null:
		asset_preview_title.text = kind.replace("_", " ").to_upper() + " • NO MODEL PREVIEW"
		return
	# Direct scene/GLB previews bypass _build_progression_building(); apply the
	# same per-instance surface completion used by catalogue thumbnails before
	# the imported model enters the SubViewport render tree.
	_enhance_model_materials(asset)
	asset.name = "PreviewModel"
	preview_root.add_child(asset)
	var bounds := _collect_preview_bounds(asset)
	if bounds.size.length() < 0.01:
		bounds = AABB(Vector3(-1, 0, -1), Vector3(2, 2, 2))
	var center := bounds.get_center()
	var radius := maxf(bounds.size.length() * 0.5, 1.0)
	var camera_preview := Camera3D.new()
	camera_preview.position = center + Vector3(radius * 1.45, radius * 0.9, radius * 1.65)
	# The camera is intentionally configured before it is added to the preview
	# tree. `look_at()` requires a tree-bound node in Godot 4.4.1, while this
	# variant is explicitly safe for detached nodes and produces the same view.
	camera_preview.look_at_from_position(camera_preview.position, center, Vector3.UP)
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
	# Local transforms are valid before a preview model enters the SceneTree.
	return _collect_preview_bounds_recursive(node, Transform3D.IDENTITY)


func _collect_preview_bounds_recursive(node: Node3D, parent_transform: Transform3D) -> AABB:
	var node_transform := parent_transform * node.transform
	var combined := AABB()
	if node is MeshInstance3D and node.mesh != null:
		combined = node_transform * node.get_aabb()
	for child in node.get_children():
		if child is Node3D:
			var nested := _collect_preview_bounds_recursive(child, node_transform)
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
	camera_pivot.position.x = clampf(camera_pivot.position.x, -WORLD_LIMIT, WORLD_LIMIT)
	camera_pivot.position.z = clampf(camera_pivot.position.z, -WORLD_LIMIT, WORLD_LIMIT)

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
	if absf(point.x) > LAND_LIMIT - GRID or absf(point.z) > LAND_LIMIT - GRID:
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
	# A road crossing is an additional bridge structure, not a replacement for
	# the canal. Keep the canal bed and its water mesh alive below the deck.
	var canal_crossing := false
	if kind in ["road", "road_2lane", "road_4lane"] and occupied.has(key):
		for child in city_items.get_children():
			if child is Node3D and str(child.name).begins_with("Canal_") and _cell_key(child.position) == key:
				canal_crossing = true
				break
		if canal_crossing:
			kind = "bridge"
			free_infrastructure = true
	if not creative_mode and not free_infrastructure and not _is_plot_owned(point):
		_play_sound("error")
		_set_status("Land not owned. Select BUY LAND and purchase this plot first.")
		return
	if occupied.has(key) and not canal_crossing:
		_play_sound("error")
		_set_status("Plot already occupied")
		return
	if _is_building_kind(kind) and _terrain_slope(point) > 0.02:
		_play_sound("error")
		_set_status("This plot is not level enough for construction.")
		return
	if _is_building_kind(kind) and _has_road_clearance(point):
		_play_sound("error")
		_set_status("Cannot build on or directly beside a road. Leave a clear building setback.")
		return
	var catalog_entry := BuildingCatalog.get_entry(kind)
	var military_entry := MilitaryCatalog.get_entry(kind)
	var catalog_cost := int(catalog_entry.get("cost", military_entry.get("cost", BUILD_COSTS.get(kind, 0))))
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
	return BuildingCatalog.is_building(kind) or kind in ["military_post", "residential", "commercial", "industrial", "industrial_food", "industrial_brick", "industrial_modern", "industrial_steel", "industrial_warehouse", "industrial_depot", "industrial_workshop", "skyscraper", "hospital", "school", "school_campus", "police", "fire_station", "clinic", "power", "water", "waste", "water_tower", "sewage_plant", "container_crane"]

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
		"military_post": return 8
		"military_m1a2": return 5
		"military_m777": return 6
		"military_m109a6": return 7
		"military_plz05": return 9
		"military_phl03": return 10
		"military_pac3": return 12
		"military_hq9": return 14
	return 1


func _cell_key(point: Vector3) -> String:
	return str(roundi(point.x / GRID)) + ":" + str(roundi(point.z / GRID))

func _add_city_item(kind: String, point: Vector3, record: bool) -> void:
	var root := Node3D.new()
	# Canal tiles need stable, unique names: Godot silently replaces duplicate
	# sibling names with generated @Node3D@ names, hiding them from canal audits
	# and any systems that enumerate canal segments by name.
	if kind == "canal":
		root.name = "Canal_%d_%d" % [roundi(point.x / GRID), roundi(point.z / GRID)]
	else:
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
		"military_post":
			_build_military_post(root)
		"military_m1a2", "military_m109a6", "military_m777", "military_pac3", "military_hq9", "military_phl03", "military_plz05":
			_build_military_vehicle(root, kind)
		"hospital", "school", "school_campus", "police", "fire_station", "water_tower", "sewage_plant", "wind_turbine", "container_crane", "excavator", "bus_stop", "park_fountain", "power_transformer":
			_build_city_asset(root, kind)
		"residential":
			# Each upgrade is a visibly taller apartment tower, not a single-storey house.
			_build_building(root, [4, 8, 12][item_level - 1], Color(0.77, 0.67, 0.48), "home", kind)
			root.scale = Vector3(1.0 + 0.06 * float(item_level - 1), 1.0, 1.0 + 0.06 * float(item_level - 1))
		"commercial":
			# Retail blocks grow into mid-rise offices and high-rise commercial towers.
			_build_building(root, [4, 8, 12][item_level - 1], Color(0.36, 0.61, 0.76), "shop", kind)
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
			if kind.begins_with("ship_"):
				_build_ship_vessel(root, kind)
				root.set_meta("ocean_ship", true)
				root.set_meta("ship_kind", kind)
				root.set_meta("ocean_lane_z", point.z)
				root.set_meta("water_base_y", root.position.y)
				root.set_meta("water_hull_length", 16.0)
				root.set_meta("water_hull_beam", 4.2)
				ships.append(root)
			elif BuildingCatalog.is_building(kind):
				_build_progression_building(root, kind)
			else:
				root.queue_free()
				return
	occupied[_cell_key(point)] = true
	if kind in ["road", "road_2lane", "road_4lane", "dirt_road", "bridge", "roundabout"]:
		var road_key := _cell_key(point)
		var road_height := _terrain_height(point.x, point.z) + 0.18
		road_network[road_key] = Vector3(point.x, road_height, point.z)
		road_network_revision += 1
		road_nodes[road_key] = root
		root.set_meta("road_kind", kind)
		root.set_meta("road_width", 8.5 if kind == "road_4lane" else 6.55)
		root.set_meta("road_length", GRID)
		_orient_road_neighborhood(point)
		if record:
			_rebuild_road_surface_network()
		var grid_x := roundi(point.x / GRID)
		var grid_z := roundi(point.z / GRID)
		if (grid_x % 4 == 0 and grid_z == 0) or (grid_z % 4 == 0 and grid_x == 0):
			_build_streetlight(root)
	if kind in ["rail", "station"]:
		var rail_key := _cell_key(point)
		var rail_overpass_lift := _starter_rail_overpass_lift(point)
		var rail_overpass_grade := _starter_rail_overpass_grade(point)
		root.position.y = _terrain_height(point.x, point.z) + rail_overpass_lift
		_align_rail_to_terrain(root, point, rail_overpass_grade)
		# Store the railhead elevation (the top of the steel rail), not the tile
		# origin. The train path samples the same analytic curve between tiles.
		var rail_height := root.position.y + 0.415
		if rail_overpass_lift >= 0.55:
			_build_rail_viaduct(root, rail_overpass_lift)
		rail_network[rail_key] = Vector3(point.x, rail_height, point.z)
		if kind == "rail":
			_create_rail_signal(root, rail_key)
	if kind == "canal":
		_schedule_canal_water_rebuild()
	if record:
		placed_items.append({"kind": kind, "x": point.x, "z": point.z})
		_check_tigress_mission()

func _build_ship_vessel(root: Node3D, kind: String) -> void:
	var entry := ShipCatalog.get_entry(kind)
	if entry.is_empty():
		root.queue_free()
		return
	var model_path := "res://" + str(entry.get("model", ""))
	if model_path.is_empty() or not ResourceLoader.exists(model_path):
		root.queue_free()
		return
	var packed := load(model_path) as PackedScene
	if packed == null:
		root.queue_free()
		return
	var model := packed.instantiate() as Node3D
	if model == null:
		root.queue_free()
		return
	_orient_asset_forward_x(model)
	root.add_child(model)


func _collect_road_asset_bounds(node: Node, model_root: Node3D, bounds: Dictionary) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			var box := mesh_instance.get_aabb()
			for corner_index in range(8):
				var corner := Vector3(
					box.position.x + (box.size.x if (corner_index & 1) != 0 else 0.0),
					box.position.y + (box.size.y if (corner_index & 2) != 0 else 0.0),
					box.position.z + (box.size.z if (corner_index & 4) != 0 else 0.0)
				)
				var point := model_root.to_local(mesh_instance.to_global(corner))
				if not bounds.has("min"):
					bounds["min"] = point
					bounds["max"] = point
				else:
					bounds["min"] = (bounds["min"] as Vector3).min(point)
					bounds["max"] = (bounds["max"] as Vector3).max(point)
	for child in node.get_children():
		_collect_road_asset_bounds(child, model_root, bounds)


func _attach_fitted_road_asset(parent: Node3D, asset_path: String, target_width: float, target_length: float, target_height: float, asset_name: String) -> Node3D:
	if not ResourceLoader.exists(asset_path):
		push_error("Road asset is missing: " + asset_path)
		return null
	var packed := load(asset_path) as PackedScene
	if packed == null:
		push_error("Road asset could not be loaded as PackedScene: " + asset_path)
		return null
	var model := packed.instantiate() as Node3D
	if model == null:
		push_error("Road asset root is not Node3D: " + asset_path)
		return null
	model.name = asset_name
	parent.add_child(model)
	var bounds: Dictionary = {}
	_collect_road_asset_bounds(model, model, bounds)
	if not bounds.has("min") or not bounds.has("max"):
		model.queue_free()
		push_error("Road asset contains no mesh instances: " + asset_path)
		return null
	var minimum: Vector3 = bounds["min"]
	var maximum: Vector3 = bounds["max"]
	var dimensions := maximum - minimum
	if dimensions.x <= 0.001 or dimensions.y <= 0.001 or dimensions.z <= 0.001:
		model.queue_free()
		push_error("Road asset has invalid mesh bounds: " + asset_path)
		return null
	var center := (minimum + maximum) * 0.5
	var rotate_long_axis := dimensions.x > dimensions.z
	if rotate_long_axis:
		model.rotation.y = PI * 0.5
		model.scale = Vector3(target_width / dimensions.z, target_height / dimensions.y, target_length / dimensions.x)
	else:
		model.scale = Vector3(target_width / dimensions.x, target_height / dimensions.y, target_length / dimensions.z)
	model.position = -(model.basis * center) + Vector3(0.0, target_height * 0.5, 0.0)
	model.set_meta("road_asset_source", asset_path)
	model.set_meta("road_asset_bounds", dimensions)
	return model


func _refresh_road_tile_asset(road_node: Node3D, point: Vector3) -> void:
	var road_kind := str(road_node.get_meta("road_kind", ""))
	if road_kind not in ["road", "road_2lane", "road_4lane"]:
		return
	var existing := road_node.get_node_or_null("RoadAssetModel")
	if is_instance_valid(existing):
		road_node.remove_child(existing)
		existing.free()
	var neighbor_count := 0
	for direction in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
		if road_network.has(_cell_key(point + direction * GRID)):
			neighbor_count += 1
	if neighbor_count >= 3:
		var junction := _attach_fitted_road_asset(road_node, ROAD_ASSET_PATHS["intersection"], 8.5, 8.5, 0.45, "RoadAssetModel")
		if is_instance_valid(junction):
			_attach_fitted_road_asset(junction, ROAD_ASSET_PATHS["traffic_light"], 5.0, 1.1, 3.6, "TrafficSignalAsset")
	else:
		_attach_fitted_road_asset(road_node, ROAD_ASSET_PATHS["four_lane"], 8.5, GRID, 0.42, "RoadAssetModel")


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
		_refresh_road_tile_asset(road_node, tile_point)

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
	# Detailed imported cast-iron lamp replaces the procedural placeholder.
	var lamp_asset := _attach_fitted_road_asset(root, ROAD_ASSET_PATHS["street_lamp"], 2.0, 2.0, 4.2, "StreetLampAsset")
	if is_instance_valid(lamp_asset):
		var light := SpotLight3D.new()
		light.name = "StreetLightBeam"
		light.position = Vector3(0.0, 3.8, 0.0)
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
			var value := clampf(0.61 + coarse * 0.055 + grain * 0.028 + speckle * 0.014, 0.48, 0.76)
			image.set_pixel(x, y, Color(value, value * 1.012, value * 1.025, 1.0))
	asphalt_material_cache = StandardMaterial3D.new()
	# Use a lighter neutral-grey asphalt albedo so roads read as real daylight
	# pavement instead of near-black strips; retain the PBR normal map for grain.
	var asphalt_normal := load("res://assets/textures/terrain/asphalt_normal.jpg") as Texture2D
	asphalt_material_cache.albedo_texture = ImageTexture.create_from_image(image)
	if asphalt_normal != null:
		asphalt_material_cache.normal_enabled = true
		asphalt_material_cache.normal_texture = asphalt_normal
		asphalt_material_cache.normal_scale = 0.32
	# The albedo map already contains dark asphalt values. A low tint multiplies
	# that map and crushes the road to near-black, so keep the tint near neutral.
	# This preserves the texture while lifting the rendered surface to charcoal grey.
	asphalt_material_cache.albedo_color = Color(0.98, 0.99, 1.0)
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

func _rebuild_road_surface_network() -> void:
	# Construct one continuous union of square-ended road ribbons. Each arm
	# terminates exactly on the tile boundary; matching neighbouring arms share
	# that boundary, while intersections overlap into one connected paved area.
	# Flat end caps prevent the rounded, scalloped cuts made by capsule rasterizing.
	const SAMPLE := 0.05
	var covered: Dictionary = {}
	for road_key in road_nodes.keys():
		var road_node := road_nodes[road_key] as Node3D
		if not is_instance_valid(road_node):
			continue
		var road_kind := str(road_node.get_meta("road_kind", ""))
		# Paved road GLBs now provide the visible surface; retaining the old
		# generated ribbon underneath caused duplicate asphalt and z-fighting.
		# Bridges keep their continuous terrain-conforming approach surface.
		if road_kind != "bridge":
			continue
		var half_width := float(road_node.get_meta("road_width", 6.55)) * 0.5
		var directions: Array[Vector3] = []
		for direction in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
			var neighbor_key := _cell_key(road_node.global_position + direction * GRID)
			if road_network.has(neighbor_key):
				directions.append(direction)
		if directions.is_empty():
			directions = [Vector3.FORWARD, Vector3.BACK]
		elif directions.size() == 1:
			directions.append(-directions[0])
		for direction in directions:
			var center := Vector2(road_node.global_position.x, road_node.global_position.z)
			var axis := Vector2(direction.x, direction.z).normalized()
			var side := Vector2(-axis.y, axis.x)
			var half_length := GRID * 0.5
			var corners := [
				center - axis * half_length - side * half_width,
				center + axis * half_length - side * half_width,
				center + axis * half_length + side * half_width,
				center - axis * half_length + side * half_width
			]
			var min_x: float = float(corners[0].x)
			var max_x: float = float(corners[0].x)
			var min_z: float = float(corners[0].y)
			var max_z: float = float(corners[0].y)
			for corner in corners:
				min_x = minf(min_x, corner.x)
				max_x = maxf(max_x, corner.x)
				min_z = minf(min_z, corner.y)
				max_z = maxf(max_z, corner.y)
			var min_ix := floori(min_x / SAMPLE)
			var max_ix := ceili(max_x / SAMPLE)
			var min_iz := floori(min_z / SAMPLE)
			var max_iz := ceili(max_z / SAMPLE)
			for iz in range(min_iz, max_iz):
				for ix in range(min_ix, max_ix):
					var sample_point := Vector2((float(ix) + 0.5) * SAMPLE, (float(iz) + 0.5) * SAMPLE)
					var relative := sample_point - center
					var along := relative.dot(axis)
					var across := absf(relative.dot(side))
					if absf(along) <= half_length and across <= half_width:
						covered[str(ix) + ":" + str(iz)] = Vector2i(ix, iz)
	var old_surface := city_items.get_node_or_null("ContinuousRoadNetworkSurface")
	if is_instance_valid(old_surface):
		city_items.remove_child(old_surface)
		old_surface.free()
	if covered.is_empty():
		return
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var vertex_lookup: Dictionary = {}
	var quad_keys: Array = covered.keys()
	quad_keys.sort()
	for quad_key in quad_keys:
		var cell: Vector2i = covered[quad_key]
		var corners := [
			Vector2i(cell.x, cell.y), Vector2i(cell.x + 1, cell.y),
			Vector2i(cell.x, cell.y + 1), Vector2i(cell.x + 1, cell.y + 1)
		]
		var quad_indices: Array[int] = []
		for corner in corners:
			var vertex_key := str(corner.x) + ":" + str(corner.y)
			if not vertex_lookup.has(vertex_key):
				var world_x := float(corner.x) * SAMPLE
				var world_z := float(corner.y) * SAMPLE
				var vertex_index := vertices.size()
				vertex_lookup[vertex_key] = vertex_index
				vertices.append(Vector3(world_x, _terrain_height(world_x, world_z) + 0.19, world_z))
				uvs.append(Vector2(world_x / 8.0, world_z / 8.0))
				var normal_sample := 0.35
				var slope_x := (_terrain_height(world_x + normal_sample, world_z) - _terrain_height(world_x - normal_sample, world_z)) / (normal_sample * 2.0)
				var slope_z := (_terrain_height(world_x, world_z + normal_sample) - _terrain_height(world_x, world_z - normal_sample)) / (normal_sample * 2.0)
				normals.append(Vector3(-slope_x, 1.0, -slope_z).normalized())
			quad_indices.append(int(vertex_lookup[vertex_key]))
		indices.append_array(PackedInt32Array([
			quad_indices[0], quad_indices[3], quad_indices[1],
			quad_indices[0], quad_indices[2], quad_indices[3]
		]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var surface := MeshInstance3D.new()
	surface.name = "ContinuousRoadNetworkSurface"
	surface.mesh = mesh
	surface.material_override = _road_asphalt_material()
	city_items.add_child(surface)

func _build_road(root: Node3D) -> void:
	# All new paved starter roads use the approved four-lane GLB.
	# Road-network registration happens later; the fitted model is attached
	# once neighbouring tiles are known so routing data remains unchanged.
	pass
	pass

func _build_road_variant(root: Node3D, kind: String) -> void:
	if kind == "dirt_road":
		_attach_fitted_road_asset(root, ROAD_ASSET_PATHS["dirt_road"], 3.2, GRID, 0.38, "DirtRoadAsset")
		return
	# Paved GLBs are attached after road-network registration.

func _build_roundabout(root: Node3D) -> void:
	var asphalt := MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = 2.15
	disk.bottom_radius = 2.15
	disk.height = 0.18
	asphalt.mesh = disk
	asphalt.position.y = 0.08
	asphalt.material_override = _material(Color(0.10, 0.12, 0.14), 0.0, 0.95)
	root.add_child(asphalt)
	var island := MeshInstance3D.new()
	var island_mesh := CylinderMesh.new()
	island_mesh.top_radius = 0.78
	island_mesh.bottom_radius = 0.92
	island_mesh.height = 0.34
	island.mesh = island_mesh
	island.position.y = 0.18
	island.material_override = _material(Color(0.24, 0.48, 0.22))
	root.add_child(island)
	for angle in [0.0, PI * 0.5, PI, PI * 1.5]:
		var marking := MeshInstance3D.new()
		var mark_mesh := BoxMesh.new()
		mark_mesh.size = Vector3(0.12, 0.025, 0.48)
		marking.mesh = mark_mesh
		marking.position = Vector3(sin(angle) * 1.45, 0.19, cos(angle) * 1.45)
		marking.rotation.y = angle
		marking.material_override = _material(Color(0.92, 0.90, 0.78))
		root.add_child(marking)

func _build_utility_pipe(root: Node3D, pipe_color: Color) -> void:
	var pipe := MeshInstance3D.new()
	var pipe_mesh := CylinderMesh.new()
	pipe_mesh.top_radius = 0.24
	pipe_mesh.bottom_radius = 0.24
	pipe_mesh.height = GRID
	pipe.mesh = pipe_mesh
	pipe.rotation.x = PI * 0.5
	pipe.position.y = -0.38
	pipe.material_override = _material(pipe_color, 0.35, 0.32)
	root.add_child(pipe)
	for z in [-1.45, 1.45]:
		var collar := MeshInstance3D.new()
		var collar_mesh := CylinderMesh.new()
		collar_mesh.top_radius = 0.31
		collar_mesh.bottom_radius = 0.31
		collar_mesh.height = 0.16
		collar.mesh = collar_mesh
		collar.rotation.x = PI * 0.5
		collar.position = Vector3(0, -0.38, z)
		collar.material_override = _material(Color(0.38, 0.40, 0.42), 0.45, 0.35)
		root.add_child(collar)

func _build_culvert(root: Node3D) -> void:
	_box(root, Vector3(GRID, 0.18, GRID), Vector3(0, -0.32, 0), Color(0.34, 0.36, 0.37))
	var outer := MeshInstance3D.new()
	var outer_mesh := CylinderMesh.new()
	outer_mesh.top_radius = 0.68
	outer_mesh.bottom_radius = 0.68
	outer_mesh.height = GRID
	outer.mesh = outer_mesh
	outer.rotation.x = PI * 0.5
	outer.position.y = 0.18
	outer.material_override = _material(Color(0.48, 0.49, 0.47), 0.05, 0.85)
	root.add_child(outer)
	var opening := MeshInstance3D.new()
	var opening_mesh := CylinderMesh.new()
	opening_mesh.top_radius = 0.49
	opening_mesh.bottom_radius = 0.49
	opening_mesh.height = GRID + 0.04
	opening.mesh = opening_mesh
	opening.rotation.x = PI * 0.5
	opening.position.y = 0.18
	opening.material_override = _material(Color(0.025, 0.11, 0.15), 0.0, 0.35)
	root.add_child(opening)
	_box(root, Vector3(0.34, 0.06, GRID), Vector3(0, -0.30, 0), Color(0.07, 0.32, 0.48), 0.1, 0.25)

func _build_tunnel(root: Node3D) -> void:
	# Drive-through mountain tunnel: dark continuous bore, concrete lining,
	# reinforced portal frames, side drains and reflective guide lights.
	var bore_length := GRID * 4.0
	_box(root, Vector3(4.8, 0.22, bore_length), Vector3(0, -0.04, 0), Color(0.18, 0.17, 0.15), 0.0, 0.96)
	_box(root, Vector3(4.8, 3.8, bore_length), Vector3(0, 1.82, 0), Color(0.075, 0.082, 0.09), 0.0, 0.98)
	_box(root, Vector3(0.32, 3.6, bore_length), Vector3(-2.18, 1.78, 0), Color(0.43, 0.44, 0.43), 0.0, 0.9)
	_box(root, Vector3(0.32, 3.6, bore_length), Vector3(2.18, 1.78, 0), Color(0.43, 0.44, 0.43), 0.0, 0.9)
	# Open cutaway crown: spaced reinforced roof ribs keep the bore readable
	# from the elevated gameplay camera while preserving a covered tunnel profile.
	for roof_z in [-6.0, -3.0, 0.0, 3.0, 6.0]:
		_box(root, Vector3(4.8, 0.34, 0.42), Vector3(0, 3.48, roof_z), Color(0.40, 0.41, 0.40), 0.0, 0.92)
	# Raised side parapets frame the crown without hiding the dark drive-through bore.
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.34, 0.42, bore_length), Vector3(side * 2.22, 3.48, 0), Color(0.46, 0.47, 0.45), 0.0, 0.9)
	for end_sign in [-1.0, 1.0]:
		var portal_z: float = end_sign * (bore_length * 0.5 - 0.2)
		_box(root, Vector3(5.5, 0.42, 0.7), Vector3(0, 3.72, portal_z), Color(0.52, 0.53, 0.51), 0.0, 0.88)
		_box(root, Vector3(0.48, 3.6, 0.7), Vector3(-2.52, 1.78, portal_z), Color(0.52, 0.53, 0.51), 0.0, 0.88)
		_box(root, Vector3(0.48, 3.6, 0.7), Vector3(2.52, 1.78, portal_z), Color(0.52, 0.53, 0.51), 0.0, 0.88)
		# Flared retaining wings blend the concrete portal into the roadside earth.
		for side in [-1.0, 1.0]:
			var wing := MeshInstance3D.new()
			var wing_mesh := BoxMesh.new()
			wing_mesh.size = Vector3(2.4, 1.55, 0.34)
			wing.mesh = wing_mesh
			wing.position = Vector3(side * 3.35, 0.78, end_sign * (bore_length * 0.5 + 0.72))
			wing.rotation.y = deg_to_rad(side * -16.0)
			wing.material_override = _material(Color(0.43, 0.44, 0.42), 0.0, 0.92)
			root.add_child(wing)
			_box(root, Vector3(0.09, 0.12, 0.7), Vector3(side * 1.78, 0.18, portal_z), Color(0.94, 0.76, 0.18), 0.15, 0.45)
	for z in [-6.0, -2.0, 2.0, 6.0]:
		_box(root, Vector3(0.10, 0.08, 0.10), Vector3(-1.75, 3.12, z), Color(0.95, 0.82, 0.48), 0.25, 0.28)
		_box(root, Vector3(0.10, 0.08, 0.10), Vector3(1.75, 3.12, z), Color(0.95, 0.82, 0.48), 0.25, 0.28)
	# Drainage channels run along both tunnel walls.
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.22, 0.12, bore_length), Vector3(side * 1.88, 0.02, 0), Color(0.12, 0.20, 0.22), 0.1, 0.38)

func _build_rail(root: Node3D) -> void:
	# Ballast bed, closely spaced sleepers, steel rails and fasteners.
	# Slight overlap between adjacent ballast beds and rail lengths hides seams on the level track.
	_box(root, Vector3(GRID + 0.72, 0.16, GRID + 0.72), Vector3(0, 0.02, 0), Color(0.31, 0.29, 0.25), 0.0, 0.96)
	_box(root, Vector3(1.72, 0.12, GRID + 0.72), Vector3(0, 0.11, 0), Color(0.22, 0.22, 0.21), 0.0, 0.98)
	for z in [-1.85, -1.48, -1.11, -0.74, -0.37, 0.0, 0.37, 0.74, 1.11, 1.48, 1.85]:
		_box(root, Vector3(1.72, 0.13, 0.19), Vector3(0, 0.20, z), Color(0.30, 0.22, 0.15), 0.04, 0.88)
	for x in [-0.62, 0.62]:
		_box(root, Vector3(0.15, 0.19, GRID + 0.72), Vector3(x, 0.32, 0), Color(0.30, 0.33, 0.35), 0.72, 0.38)
		for z in [-1.48, -0.74, 0.0, 0.74, 1.48]:
			_box(root, Vector3(0.27, 0.055, 0.12), Vector3(x, 0.43, z), Color(0.32, 0.34, 0.35), 0.75, 0.3)


func _build_rail_viaduct(root: Node3D, lift: float) -> void:
	# A continuous-looking girder supports the ballast. Keep the underside clear
	# between spans: per-tile transverse caps created repeated white bars across
	# the rails in the camera view and visually read as floating crossbeams.
	var concrete := _material(Color(0.40, 0.44, 0.46), 0.08, 0.9)
	_box_material(root, Vector3(4.45, 0.42, GRID + 0.72), Vector3(0, -0.31, 0), concrete)
	var pier_height: float = maxf(1.0, lift + 0.02)
	for x in [-1.58, 1.58]:
		_box_material(root, Vector3(0.48, pier_height, 0.48), Vector3(x, -pier_height * 0.5 - 0.02, 0), concrete)
	# Slim continuous side parapets; no cross-track beams or end caps.
	for x in [-2.16, 2.16]:
		_box_material(root, Vector3(0.12, 0.38, GRID + 0.72), Vector3(x, 0.06, 0), concrete)


func _create_rail_signal(root: Node3D, rail_key: String) -> void:
	# Compact two-aspect wayside signal: mast, hood and emissive lens remain
	# readable at normal city-camera distance without adding real-time lights.
	_box(root, Vector3(0.12, 1.55, 0.12), Vector3(1.18, 0.88, -1.45), Color(0.16, 0.18, 0.20), 0.72, 0.28)
	_box(root, Vector3(0.48, 0.66, 0.30), Vector3(1.18, 1.86, -1.45), Color(0.055, 0.065, 0.075), 0.55, 0.32)
	var lens := MeshInstance3D.new()
	lens.name = "SignalAspectLens"
	var lens_mesh := SphereMesh.new()
	lens_mesh.radius = 0.19
	lens_mesh.height = 0.38
	lens_mesh.radial_segments = 12
	lens_mesh.rings = 6
	lens.mesh = lens_mesh
	lens.position = Vector3(1.18, 1.88, -1.27)
	var lens_material := StandardMaterial3D.new()
	lens_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lens_material.emission_enabled = true
	lens_material.emission = Color(0.95, 0.035, 0.02)
	lens_material.emission_energy_multiplier = 2.2
	lens.material_override = lens_material
	root.add_child(lens)
	rail_signal_materials[rail_key] = lens_material


func _set_rail_signal_aspect(rail_key: String, aspect: String) -> void:
	if not rail_signal_materials.has(rail_key):
		return
	var lens_material: StandardMaterial3D = rail_signal_materials[rail_key]
	lens_material.emission = Color(0.08, 0.95, 0.20) if aspect == "green" else Color(0.95, 0.035, 0.02)


func _toggle_rail_switch_mode(enabled: bool) -> void:
	rail_switch_mode = enabled
	placement_armed = false
	current_mode = "select"
	var switch_button := find_child("RailSwitchModeButton", true, false) as Button
	if is_instance_valid(switch_button):
		switch_button.text = "RAIL SWITCH MODE: ON" if enabled else "RAIL SWITCH MODE: OFF"
	_set_status("RAIL SWITCH MODE: gusa kwenye makutano ya reli kubadilisha njia" if enabled else "Rail switch control closed")


func _apply_player_rail_switch(point: Vector3) -> void:
	var rail_key := _cell_key(point)
	if not rail_network.has(rail_key):
		_set_status("Gusa sehemu yenye reli ili kubadilisha switch.")
		return
	var selected_route := RailOperations.cycle_switch_route(rail_network, rail_key, str(rail_switch_routes.get(rail_key, "")))
	if selected_route.is_empty():
		_set_status("Hakuna makutano hapa: switch inahitaji angalau njia mbili za kutoka.")
		return
	rail_switch_routes[rail_key] = selected_route
	_save_city(false)
	_set_status("Rail switch %s → %s" % [rail_key, selected_route])


func _starter_rail_overpass_lift(point: Vector3) -> float:
	return RailGeometry.starter_overpass_lift(point, GRID)

func _starter_rail_overpass_grade(point: Vector3) -> float:
	return RailGeometry.starter_overpass_grade(point, GRID)

func _align_rail_to_terrain(rail_node: Node3D, point: Vector3, extra_grade_z: float = 0.0) -> void:
	# Sample terrain locally, then use the same shared tangent implementation
	# exercised by the rail geometry regression tests.
	var sample := 0.8
	var slope_x := (_terrain_height(point.x + sample, point.z) - _terrain_height(point.x - sample, point.z)) / (sample * 2.0)
	var slope_z := (_terrain_height(point.x, point.z + sample) - _terrain_height(point.x, point.z - sample)) / (sample * 2.0)
	RailGeometry.align_rail_to_normal(rail_node, slope_x, slope_z, extra_grade_z)

func _build_drainage(root: Node3D) -> void:
	# Open concrete storm-water channel with a recessed dark wet bed.
	_box(root, Vector3(GRID, 0.12, GRID), Vector3(0, -0.04, 0), Color(0.39, 0.40, 0.38), 0.0, 0.92)
	_box(root, Vector3(0.92, 0.18, GRID), Vector3(0, 0.08, 0), Color(0.43, 0.44, 0.42), 0.0, 0.9)
	_box(root, Vector3(0.52, 0.055, GRID), Vector3(0, 0.13, 0), Color(0.035, 0.19, 0.24), 0.12, 0.18)
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.16, 0.42, GRID), Vector3(side * 0.42, 0.27, 0), Color(0.52, 0.53, 0.50), 0.0, 0.88)
	for z in [-1.5, -0.75, 0.0, 0.75, 1.5]:
		_box(root, Vector3(0.86, 0.035, 0.07), Vector3(0, 0.50, z), Color(0.24, 0.26, 0.26), 0.5, 0.45)

func _build_canal(root: Node3D) -> void:
	# The canal bed and banks remain per tile, but the water itself is rebuilt
	# as one shared world-space mesh so adjacent segments have no blue tile seams.
	_box(root, Vector3(4.0, 0.28, GRID), Vector3(0, -0.34, 0), Color(0.38, 0.32, 0.23), 0.0, 0.98)
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.58, 0.42, GRID), Vector3(side * 1.68, 0.02, 0), Color(0.48, 0.40, 0.28), 0.0, 0.96)
		_box(root, Vector3(0.10, 0.32, GRID), Vector3(side * 1.37, 0.10, 0), Color(0.42, 0.43, 0.40), 0.0, 0.9)


func _schedule_canal_water_rebuild() -> void:
	if canal_water_rebuild_pending:
		return
	canal_water_rebuild_pending = true
	call_deferred("_rebuild_canal_water_surface")


func _rebuild_canal_water_surface() -> void:
	canal_water_rebuild_pending = false
	if not is_instance_valid(city_items):
		return
	var previous := city_items.get_node_or_null("CanalWaterNetworkSurface")
	if is_instance_valid(previous):
		# Detach immediately before queue_free(). A queued node remains in the
		# SceneTree until the frame ends; adding a replacement with the same name
		# during that window can cause Godot to rename the new node and make the
		# visual audit's exact-path lookup miss the live mesh.
		city_items.remove_child(previous)
		previous.queue_free()

	# Build a deterministic indexed ArrayMesh directly. SurfaceTool's
	# index/generate_normals sequence can commit an empty surface in headless
	# imports when all canal quads are submitted as duplicated triangle vertices.
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var segment_count := 0
	const HALF_WIDTH := 1.425
	const HALF_LENGTH := GRID * 0.5
	for child in city_items.get_children():
		if not child is Node3D or not str(child.name).begins_with("Canal_"):
			continue
		var canal := child as Node3D
		var corners := [
			Vector3(-HALF_WIDTH, 0.0, -HALF_LENGTH),
			Vector3(-HALF_WIDTH, 0.0, HALF_LENGTH),
			Vector3(HALF_WIDTH, 0.0, -HALF_LENGTH),
			Vector3(HALF_WIDTH, 0.0, HALF_LENGTH)
		]
		var base_index := vertices.size()
		for corner in corners:
			var world_point: Vector3 = canal.global_transform * corner
			world_point.y = canal.global_position.y + 0.13
			var local_point := city_items.to_local(world_point)
			vertices.append(local_point)
			normals.append(Vector3.UP)
			# World-aligned UVs preserve wave phase across adjacent canal tiles.
			uvs.append(Vector2(world_point.x, world_point.z) * 0.25)
		indices.append_array(PackedInt32Array([
			base_index, base_index + 1, base_index + 2,
			base_index + 2, base_index + 1, base_index + 3
		]))
		segment_count += 1
	if segment_count == 0:
		return
	var mesh_arrays: Array = []
	mesh_arrays.resize(Mesh.ARRAY_MAX)
	mesh_arrays[Mesh.ARRAY_VERTEX] = vertices
	mesh_arrays[Mesh.ARRAY_NORMAL] = normals
	mesh_arrays[Mesh.ARRAY_TEX_UV] = uvs
	mesh_arrays[Mesh.ARRAY_INDEX] = indices
	var canal_mesh := ArrayMesh.new()
	canal_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_arrays)
	if canal_mesh.get_surface_count() < 1:
		push_error("Canal water mesh build failed: segments=%d vertices=%d indices=%d" % [segment_count, vertices.size(), indices.size()])
		return
	var water := MeshInstance3D.new()
	water.name = "CanalWaterNetworkSurface"
	water.mesh = canal_mesh
	var water_material := ShaderMaterial.new()
	water_material.shader = preload("res://shaders/canal_water.gdshader")
	water_material.set_shader_parameter("deep_water", Color(0.012, 0.075, 0.105, 1.0))
	water_material.set_shader_parameter("mid_water", Color(0.025, 0.16, 0.19, 1.0))
	water_material.set_shader_parameter("shallow_water", Color(0.055, 0.25, 0.27, 1.0))
	water_material.set_shader_parameter("wave_height", 0.035)
	water_material.set_shader_parameter("wave_strength", 0.35)
	water_material.set_shader_parameter("wave_speed", 0.28)
	water.material_override = water_material
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	city_items.add_child(water)
	print("CANAL_WATER_MESH_BUILT segments=", segment_count, " vertices=", vertices.size(), " indices=", indices.size(), " surfaces=", canal_mesh.get_surface_count())

func _build_bridge(root: Node3D) -> void:
	# User-approved PBR highway bridge model; the shared road surface remains
	# responsible for a seamless drivable deck through the connected network.
	_attach_fitted_road_asset(root, ROAD_ASSET_PATHS["highway_bridge"], 8.5, GRID + 0.2, 1.35, "HighwayBridgeAsset")


func _build_station(root: Node3D) -> void:
	# Compact single-platform station for the grade-separated starter line.
	# The through track remains clear; passenger facilities sit on its east side.
	var concrete := _material(Color(0.58, 0.61, 0.62), 0.12, 0.82)
	var dark_metal := _material(Color(0.10, 0.16, 0.21), 0.72, 0.28)
	var glazing := _material(Color(0.055, 0.22, 0.30, 0.72), 0.35, 0.12)
	glazing.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_box_material(root, Vector3(4.8, 0.28, 12.0),
		Vector3(3.0, 0.34, 0.0), concrete)
	_box_material(root, Vector3(4.55, 0.10, 11.7),
		Vector3(3.0, 0.53, 0.0), _material(Color(0.28, 0.31, 0.32), 0.1, 0.92))
	# Platform safety strip runs parallel to the rails.
	_box(root, Vector3(0.18, 0.035, 11.4), Vector3(0.62, 0.68, 0.0), Color(0.96, 0.72, 0.12))
	for z in range(-5, 6, 2):
		_box(root, Vector3(0.30, 0.04, 0.42), Vector3(0.88, 0.70, float(z)), Color(0.88, 0.84, 0.66))
	# Small glazed waiting room and a proportionate canopy, fully supported.
	_box_material(root, Vector3(3.0, 2.05, 3.8), Vector3(4.0, 1.72, -2.6), glazing)
	_box_material(root, Vector3(3.45, 0.18, 4.25), Vector3(4.0, 2.84, -2.6), dark_metal)
	for x in [2.45, 5.55]:
		for z in [-4.35, -0.85]:
			_box_material(root, Vector3(0.12, 2.65, 0.12), Vector3(x, 1.55, z), dark_metal)
	_box(root, Vector3(2.25, 0.42, 0.08), Vector3(4.0, 2.05, -0.58), Color(0.025, 0.12, 0.19))
	_box(root, Vector3(1.85, 0.18, 0.06), Vector3(4.0, 2.08, -0.48), Color(0.12, 0.78, 0.88), 0.0, 0.25)
	_build_rail(root)


func _create_canal_boat() -> void:
	var boat := Node3D.new()
	boat.name = "CanalMotorBoat"
	boat.position = Vector3(-43.0, 0.18, 40.0)
	boat.set_meta("canal_boat", true)
	boat.set_meta("canal_distance", 0.0)
	boat.set_meta("water_base_y", boat.position.y)
	boat.set_meta("water_hull_length", 2.65)
	boat.set_meta("water_hull_beam", 1.05)
	_box(boat, Vector3(2.65, 0.34, 1.05), Vector3.ZERO, Color(0.055, 0.12, 0.17), 0.22, 0.28)
	_box(boat, Vector3(1.35, 0.58, 0.82), Vector3(-0.18, 0.42, 0), Color(0.82, 0.83, 0.78), 0.15, 0.35)
	_box(boat, Vector3(0.94, 0.30, 0.86), Vector3(-0.18, 0.50, 0), Color(0.035, 0.16, 0.23), 0.25, 0.12)
	_box(boat, Vector3(0.20, 0.28, 0.22), Vector3(0.78, 0.40, 0), Color(0.78, 0.12, 0.06), 0.12, 0.42)
	city_items.add_child(boat)
	ships.append(boat)

func _build_harbor(root: Node3D) -> void:
	_box(root, Vector3(GRID, 0.35, GRID), Vector3(0, 0.0, 0), Color(0.42, 0.38, 0.29))
	_box(root, Vector3(3.7, 0.10, 1.15), Vector3(0, 0.25, 0.8), Color(0.48, 0.47, 0.42))
	for x in [-1.35, 1.35]:
		_box(root, Vector3(0.16, 1.5, 0.16), Vector3(x, 0.95, 0.8), Color(0.72, 0.52, 0.22), 0.35, 0.45)
	_box(root, Vector3(1.6, 0.45, 0.55), Vector3(0, 0.55, -0.65), Color(0.17, 0.34, 0.46), 0.15, 0.4)
	var basin := MeshInstance3D.new()
	var water_mesh := PlaneMesh.new()
	water_mesh.size = Vector2(3.6, 1.35)
	basin.mesh = water_mesh
	basin.position = Vector3(0, 0.12, -1.15)
	basin.material_override = _material(Color(0.05, 0.34, 0.48, 0.82), 0.25, 0.18)
	root.add_child(basin)
	# The berth is kept clear: the live navigation-controlled cargo vessel docks here.

func _build_progression_building(root: Node3D, kind: String) -> void:
	var profile: Dictionary = BuildingCatalog.profile(kind)
	if profile.is_empty():
		return
	var floors := int(profile.get("floors", 2))
	var paint: Color = profile.get("color", Color(0.55, 0.58, 0.62))
	var style := str(profile.get("style", "civic"))
	if str(profile.get("category", "")) == "Maritime":
		_build_maritime_building(root, kind, floors, paint)
	else:
		_build_catalogue_building(root, kind, floors, paint, style)
	root.set_meta("building_kind", kind)
	root.set_meta("building_level", int(profile.get("level", 1)))
	root.set_meta("building_capacity", int(profile.get("capacity", 0)))
	if not ACQUIRED_CATALOGUE_MODELS.has(kind):
		_add_catalogue_thumbnail_identity(root, kind)


func _add_catalogue_thumbnail_identity(root: Node3D, kind: String) -> void:
	# Give every catalogue item a unique rooftop element. It is deliberately
	# placed from the model bounds so the thumbnail camera always captures it,
	# including maritime facilities and entries sharing a base GLB.
	var catalogue_index := 0
	for entry in BuildingCatalog.CATALOG:
		if str(entry.get("kind", "")) == kind:
			break
		catalogue_index += 1
	var bounds := _collect_preview_bounds(root)
	var top := bounds.position.y + bounds.size.y if bounds.size.y > 0.01 else 4.0
	var marker := MeshInstance3D.new()
	marker.name = "CatalogueIdentity_" + kind
	var marker_mesh := BoxMesh.new()
	var marker_height := 0.9 + float(catalogue_index) * 0.035
	marker_mesh.size = Vector3(1.4 + float(catalogue_index % 5) * 0.16, marker_height, 0.42)
	marker.mesh = marker_mesh
	marker.position = Vector3(0.0, top + marker_height * 0.5 + 0.15, 0.0)
	var marker_material := StandardMaterial3D.new()
	marker_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marker_material.albedo_color = Color.from_hsv(float(catalogue_index) / float(maxi(1, BuildingCatalog.CATALOG.size())), 0.86, 0.96)
	marker.material_override = marker_material
	root.add_child(marker)


func _build_catalogue_building(root: Node3D, kind: String, floors: int, paint: Color, style: String) -> void:
	# Newly acquired source GLBs take precedence for catalogue kinds with a
	# verified one-to-one model assignment. Preserve their authored PBR materials
	# and geometry; do not add synthetic identity markers or substitute boxes.
	var acquired_path := str(ACQUIRED_CATALOGUE_MODELS.get(kind, ""))
	if not acquired_path.is_empty():
		if not ResourceLoader.exists(acquired_path):
			push_error("Required acquired catalogue model is missing for %s: %s" % [kind, acquired_path])
			return
		var acquired_scene := load(acquired_path) as PackedScene
		if acquired_scene == null:
			push_error("Required acquired catalogue model failed to load for %s: %s" % [kind, acquired_path])
			return
		var acquired_model := acquired_scene.instantiate() as Node3D
		if acquired_model == null:
			push_error("Required acquired catalogue model is not a Node3D scene: " + acquired_path)
			return
		_enhance_model_materials(acquired_model)
		root.add_child(acquired_model)
		_normalize_building_model(acquired_model, float(floors) * 2.35)
		_ground_model_on_foundation(root, acquired_model)
		return

	# Existing model assignments remain unchanged until their replacement has
	# passed source, geometry, import and visual review.
	var assets := {
		"residential":"houses/house_bungalow", "residential_bungalow":"houses/house_modern",
		"residential_cottage":"houses/house_cottage", "residential_villa":"houses/house_hip_brick",
		"residential_townhouse":"apartments/townhouse_row", "residential_midrise":"apartments/modern_midrise",
		"residential_walkup":"apartments/walkup_brick", "residential_highrise":"towers/tower_slab",
		"residential_luxury_tower":"towers/tower_glass_balcony", "residential_sky_garden":"towers/tower_twin",
		"commercial":"commercial/corner_store", "commercial_market":"commercial/shop_row",
		"commercial_retail":"commercial/mini_mart", "commercial_office":"commercial/office_loft",
		"mall":"commercial/office_ribbon", "commercial_finance":"commercial/bank",
		"hotel":"commercial/office_stone", "skyscraper":"skyscrapers/sky_deco",
		"commercial_convention":"skyscrapers/sky_grid", "commercial_tech":"skyscrapers/sky_octagon",
		"industrial":"industrial/factory_brick", "industrial_warehouse":"industrial/warehouse_steel",
		"industrial_food":"industrial/plant_food", "industrial_textile":"industrial/workshop_sawtooth",
		"industrial_advanced":"industrial/factory_modern", "industrial_auto":"industrial/factory_steel",
		"industrial_refinery":"industrial/depot_cladded", "industrial_research":"industrial/storage_yard",
		"school":"civic/school", "education_secondary":"civic/university",
		"education_college":"civic/university", "university":"civic/university",
		"hospital":"civic/hospital", "clinic":"civic/hospital", "police":"civic/police_station",
		"fire_station":"civic/fire_station", "water":"civic/water_pump", "sewage_plant":"civic/sewage_plant"
	}
	var relative := str(assets.get(kind, ""))
	if relative.is_empty():
		_build_building(root, floors, paint, style, kind)
		_add_catalogue_identity_geometry(root, kind, floors, paint)
		return
	var asset_path := "res://assets/models/real_city/" + relative + ".glb"
	if not ResourceLoader.exists(asset_path):
		push_warning("Missing catalogue GLB for %s: %s" % [kind, asset_path])
		_build_building(root, floors, paint, style, kind)
		_add_catalogue_identity_geometry(root, kind, floors, paint)
		return
	var packed := load(asset_path) as PackedScene
	if packed == null:
		_build_building(root, floors, paint, style, kind)
		_add_catalogue_identity_geometry(root, kind, floors, paint)
		return
	var model := packed.instantiate() as Node3D
	if model == null:
		_build_building(root, floors, paint, style, kind)
		_add_catalogue_identity_geometry(root, kind, floors, paint)
		return
	_enhance_model_materials(model)
	_enhance_building_materials(model, paint)
	_box(root, Vector3(5.35, 0.22, 5.35), Vector3(0, 0.11, 0), Color(0.38, 0.39, 0.37), 0.0, 0.9)
	root.add_child(model)
	_normalize_building_model(model, float(floors) * 2.35)
	_ground_model_on_foundation(root, model)
	_add_modern_building_finish(root, style, paint, _building_model_top_height(root, model))
	_add_catalogue_identity_geometry(root, kind, floors, paint)


func _add_catalogue_identity_geometry(root: Node3D, kind: String, floors: int, paint: Color) -> void:
	# Distinct functional additions prevent entries sharing a family model from
	# rendering as pixel-identical cards: loading gantries, rooftop plant,
	# service tanks, station canopies, civic entrances and leisure structures.
	var metal := _material(Color(0.19, 0.25, 0.29), 0.72, 0.34)
	var glass := _material(Color(0.045, 0.22, 0.30), 0.42, 0.18)
	var accent := _material(paint.lightened(0.2), 0.22, 0.48)
	var top := maxf(2.8, float(floors) * 2.35)
	# Distinct silhouettes for catalogue entries that intentionally share a
	# broad architectural family. These are functional architectural features,
	# not arbitrary colour-only markers.
	match kind:
		"residential":
			_box_material(root, Vector3(5.9, 0.24, 1.15), Vector3(0, 2.25, 0), accent)
			_box_material(root, Vector3(1.05, 1.0, 0.16), Vector3(-1.65, 1.05, -2.72), glass)
			_box_material(root, Vector3(1.05, 1.0, 0.16), Vector3(1.65, 1.05, -2.72), glass)
		"residential_bungalow":
			_box_material(root, Vector3(6.1, 0.18, 5.8), Vector3(0, 2.5, 0), accent)
			_box_material(root, Vector3(0.18, 1.15, 0.18), Vector3(2.35, 1.0, 2.1), metal)
		"residential_cottage":
			var cottage_roof := PrismMesh.new()
			cottage_roof.size = Vector3(6.2, 1.65, 5.8)
			var cottage_roof_node := MeshInstance3D.new()
			cottage_roof_node.mesh = cottage_roof
			cottage_roof_node.position = Vector3(0, 2.85, 0)
			cottage_roof_node.material_override = accent
			root.add_child(cottage_roof_node)
			_box_material(root, Vector3(0.7, 1.0, 0.16), Vector3(0, 1.0, -2.75), glass)
		"residential_villa":
			_box_material(root, Vector3(6.5, 0.22, 6.5), Vector3(0, 2.6, 0), accent)
			_box_material(root, Vector3(1.4, 1.3, 1.4), Vector3(1.8, 1.0, 1.8), glass)
		"residential_townhouse":
			for bay in range(3):
				_box_material(root, Vector3(1.45, 0.2, 5.5), Vector3(-1.8 + float(bay) * 1.8, 3.4, 0), accent)
		"residential_midrise":
			_box_material(root, Vector3(6.3, 0.3, 1.0), Vector3(0, top + 0.2, 0), accent)
		"residential_walkup":
			for balcony in range(4):
				_box_material(root, Vector3(1.0, 0.16, 0.7), Vector3(2.85, 0.9 + float(balcony) * 1.15, 0), accent)
		"residential_highrise":
			_box_material(root, Vector3(1.0, 2.2, 1.0), Vector3(0, top + 1.1, 0), metal)
		"residential_luxury_tower":
			_box_material(root, Vector3(2.1, 0.3, 2.1), Vector3(0, top + 0.35, 0), accent)
			_box_material(root, Vector3(0.22, 2.8, 0.22), Vector3(0, top + 1.7, 0), glass)
		"residential_sky_garden":
			_box_material(root, Vector3(6.2, 0.24, 2.2), Vector3(0, top * 0.58, 0), accent)
			_box_material(root, Vector3(0.28, 2.0, 0.28), Vector3(-2.2, top + 1.0, 0), metal)
		"education_secondary":
			_box_material(root, Vector3(5.9, 0.22, 1.4), Vector3(0, 3.5, 0), accent)
		"education_college":
			for wing in [-1, 1]:
				_box_material(root, Vector3(1.0, 3.2, 1.0), Vector3(float(wing) * 2.5, 1.8, 0), accent)
		"university":
			_box_material(root, Vector3(2.1, 2.4, 0.5), Vector3(0, 1.5, -2.7), accent)
			_box_material(root, Vector3(0.22, 3.4, 0.22), Vector3(0, 3.4, 0), metal)
		"hospital":
			_box_material(root, Vector3(1.4, 0.5, 0.18), Vector3(0, 3.0, -2.9), accent)
		"clinic":
			_box_material(root, Vector3(0.65, 1.7, 0.18), Vector3(0, 1.6, -2.9), accent)
			_box_material(root, Vector3(1.7, 0.55, 0.18), Vector3(0, 1.6, -2.9), accent)
	match kind:
		"industrial", "industrial_warehouse", "industrial_food", "industrial_textile", "industrial_advanced", "industrial_auto", "industrial_refinery", "industrial_research":
			var count := 2 if kind in ["industrial_food", "industrial_refinery"] else 1
			for i in range(count):
				var tank := CylinderMesh.new()
				tank.top_radius = 0.55 if kind == "industrial_refinery" else 0.38
				tank.bottom_radius = tank.top_radius
				tank.height = 2.0 if kind == "industrial_refinery" else 1.25
				var node := MeshInstance3D.new()
				node.mesh = tank
				node.position = Vector3(-1.4 + float(i) * 2.4, top + tank.height * 0.5, 0.7)
				node.material_override = metal
				root.add_child(node)
			if kind == "industrial_auto":
				_box_material(root, Vector3(3.2, 1.1, 1.0), Vector3(0, top + 0.55, 0), accent)
		"commercial_market", "commercial_retail", "mall", "commercial_convention":
			_box_material(root, Vector3(6.0, 0.22, 1.3), Vector3(0, 2.0, -2.8), accent)
			for i in range(4):
				_box_material(root, Vector3(0.10, 1.4, 0.12), Vector3(-2.25 + float(i) * 1.5, 1.0, -2.65), metal)
		"commercial_finance", "commercial_tech", "skyscraper", "residential_luxury_tower", "residential_sky_garden":
			_box_material(root, Vector3(0.22, 1.7, 0.22), Vector3(0, top + 0.8, 0), metal)
			_box_material(root, Vector3(2.0, 0.16, 2.0), Vector3(0, top + 0.25, 0), accent)
		"school", "education_secondary", "education_college", "university", "education_library", "education_research":
			_box_material(root, Vector3(5.7, 0.18, 1.0), Vector3(0, 1.3, -2.8), accent)
			_box_material(root, Vector3(1.8, 1.4, 0.12), Vector3(0, 1.0, -2.7), glass)
		"hospital", "clinic", "police", "fire_station", "public_ambulance", "public_disaster", "public_courthouse", "public_cityhall":
			_box_material(root, Vector3(5.8, 0.18, 1.0), Vector3(0, 1.15, -2.8), accent)
			_box_material(root, Vector3(1.4, 0.9, 0.12), Vector3(0, 0.8, -2.7), glass)
			if kind == "fire_station":
				_box_material(root, Vector3(1.0, 1.2, 1.0), Vector3(1.9, 0.9, -2.3), accent)
			elif kind == "police":
				_box_material(root, Vector3(0.6, 1.5, 0.6), Vector3(2.2, 1.1, 2.0), metal)
		"water", "water_tower", "sewage_plant", "waste", "utilities_recycling", "utilities_landfill", "utilities_incinerator", "power", "solar_plant", "wind_turbine":
			var tank := CylinderMesh.new()
			tank.top_radius = 0.9 if kind == "water_tower" else 0.55
			tank.bottom_radius = tank.top_radius
			tank.height = 2.4 if kind == "water_tower" else 1.35
			var node := MeshInstance3D.new()
			node.mesh = tank
			node.position = Vector3(1.5, top + tank.height * 0.5, 0.7)
			node.material_override = accent
			root.add_child(node)
			if kind == "solar_plant":
				for i in range(4):
					_box_material(root, Vector3(1.0, 0.08, 1.8), Vector3(-2.0 + float(i) * 1.3, 0.55, 2.0), glass)
			elif kind == "wind_turbine":
				_box_material(root, Vector3(0.16, 3.0, 0.16), Vector3(0, 2.0, 0), metal)
				_box_material(root, Vector3(0.12, 2.2, 0.12), Vector3(0, 3.5, 0), accent)
		"station", "transport_bus_depot", "transport_metro", "transport_airport", "airport", "harbor", "transport_tram_depot", "transport_logistics":
			_box_material(root, Vector3(6.2, 0.18, 1.5), Vector3(0, 0.8, -2.8), accent)
			for x in [-2.4, 2.4]:
				_box_material(root, Vector3(0.16, 2.0, 0.16), Vector3(x, 1.8, -2.8), metal)
			if kind in ["airport", "transport_airport"]:
				_box_material(root, Vector3(8.0, 0.08, 1.2), Vector3(0, 0.28, 4.0), metal)
			elif kind == "harbor":
				_box_material(root, Vector3(1.5, 1.8, 1.5), Vector3(0, 1.2, 1.8), accent)
		"park", "park_playground", "park_botanical", "park_fountain", "stadium", "museum", "leisure_cinema", "leisure_aquarium", "leisure_mountain_resort":
			if kind == "stadium":
				var ring := TorusMesh.new()
				ring.inner_radius = 1.8
				ring.outer_radius = 2.7
				var ring_node := MeshInstance3D.new()
				ring_node.mesh = ring
				ring_node.position.y = 1.0
				ring_node.material_override = accent
				root.add_child(ring_node)
			elif kind == "park_fountain":
				var basin := CylinderMesh.new()
				basin.top_radius = 1.1
				basin.bottom_radius = 1.1
				basin.height = 0.24
				var basin_node := MeshInstance3D.new()
				basin_node.mesh = basin
				basin_node.position.y = 0.35
				basin_node.material_override = glass
				root.add_child(basin_node)
			else:
				for i in range(3 if kind == "park_botanical" else 1):
					_box(root, Vector3(0.22, 1.1, 0.22), Vector3(-1.3 + float(i) * 1.3, 0.75, 0), Color(0.28, 0.19, 0.12))
					_box(root, Vector3(1.1, 1.2, 1.1), Vector3(-1.3 + float(i) * 1.3, 1.85, 0), Color(0.16, 0.42, 0.22))
	root.set_meta("catalogue_visual_identity", kind)


func _build_maritime_building(root: Node3D, kind: String, floors: int, paint: Color) -> void:
	# Port facilities use their own architecture language rather than the generic
	# civic landmark block: marine-grade concrete, steel framing, glazed control
	# rooms, loading doors and equipment silhouettes are separately modelled.
	var concrete := _material(Color(0.43, 0.46, 0.46), 0.04, 0.88)
	var asphalt := _material(Color(0.16, 0.19, 0.20), 0.02, 0.94)
	var steel := _material(Color(0.22, 0.27, 0.29), 0.78, 0.34)
	var glass := _material(Color(0.075, 0.24, 0.31), 0.62, 0.19)
	var trim := _material(paint, 0.22, 0.42)
	var safety := _material(Color(0.94, 0.57, 0.12), 0.32, 0.48)
	var deck := _box(root, Vector3(7.7, 0.34, 7.7), Vector3(0, 0.08, 0), Color(0.34, 0.37, 0.37), 0.05, 0.92)
	deck.material_override = concrete
	_box_material(root, Vector3(7.35, 0.035, 7.35), Vector3(0, 0.27, 0), asphalt)
	# Drain channels and edge safety markings make the paved apron read as a
	# working industrial waterfront rather than a plain coloured foundation.
	for edge in [-3.45, 3.45]:
		_box_material(root, Vector3(0.09, 0.045, 7.0), Vector3(edge, 0.31, 0), safety)
		_box_material(root, Vector3(7.0, 0.045, 0.09), Vector3(0, 0.31, edge), safety)
	for drain_index in range(5):
		_box_material(root, Vector3(0.08, 0.025, 0.52), Vector3(-2.4 + float(drain_index) * 1.2, 0.32, 3.05), steel)
	var height := maxf(2.8, float(floors) * 1.45)
	var body_width := 5.45
	var body_depth := 4.35
	var body_y := 0.34 + height * 0.5
	var body := _box(root, Vector3(body_width, height, body_depth), Vector3(0, body_y, 0.55), paint, 0.08, 0.76)
	body.material_override = trim
	# Continuous glazed bands, deep mullions and a projecting canopy.
	for side in 2:
		var z := -1.68 if side == 0 else 2.78
		_box_material(root, Vector3(4.72, minf(1.05, height * 0.32), 0.055), Vector3(0, 0.34 + minf(1.65, height * 0.48), z), glass)
		for mullion in range(7):
			_box_material(root, Vector3(0.045, minf(1.12, height * 0.34), 0.075), Vector3(-2.25 + float(mullion) * 0.75, 0.34 + minf(1.65, height * 0.48), z), steel)
	_box_material(root, Vector3(6.15, 0.16, 1.15), Vector3(0, 1.85, -2.05), steel)
	_box_material(root, Vector3(5.85, 0.10, 0.95), Vector3(0, 1.96, -2.05), trim)
	# Roof plant, ventilation and antenna equipment.
	for unit_index in range(3):
		_box_material(root, Vector3(0.72, 0.34, 0.62), Vector3(-1.55 + float(unit_index) * 1.55, 0.54 + height, 0.45), steel)
		_box_material(root, Vector3(0.48, 0.08, 0.42), Vector3(-1.55 + float(unit_index) * 1.55, 0.76 + height, 0.45), concrete)
	_box_material(root, Vector3(0.07, 1.45, 0.07), Vector3(2.2, 1.02 + height, 1.75), steel)
	_box_material(root, Vector3(0.48, 0.06, 0.06), Vector3(2.2, 1.55 + height, 1.75), safety)
	# All port variants receive a clear identity through distinct functional
	# equipment; this is intentionally lightweight for mobile rendering.
	match kind:
		"port_container_terminal":
			for row in range(3):
				for column in range(3):
					var container_color := Color(0.68, 0.22, 0.12) if (row + column) % 2 == 0 else Color(0.12, 0.34, 0.48)
					var container := _box(root, Vector3(1.05, 0.72, 0.82), Vector3(-2.35 + float(column) * 1.65, 0.70 + float(row) * 0.76, -2.55 + float(row % 2) * 1.35), container_color, 0.38, 0.55)
					container.material_override = _material(container_color, 0.38, 0.55)
			for x in [-2.65, 2.65]:
				_box_material(root, Vector3(0.22, 3.6, 0.22), Vector3(x, 2.1, 2.75), steel)
			_box_material(root, Vector3(5.65, 0.22, 0.28), Vector3(0, 3.82, 2.75), safety)
			_box_material(root, Vector3(0.18, 0.16, 5.25), Vector3(0, 3.68, 0.15), steel)
		"port_passenger_terminal":
			_box_material(root, Vector3(5.2, 0.18, 1.35), Vector3(0, 0.62, -2.95), glass)
			for gate_index in range(4):
				_box_material(root, Vector3(0.82, 1.25, 0.10), Vector3(-1.65 + float(gate_index) * 1.1, 0.96, -1.69), glass)
			_box_material(root, Vector3(5.7, 0.18, 1.0), Vector3(0, 2.45, 2.85), trim)
		"port_shipyard":
			_box_material(root, Vector3(6.2, 0.18, 1.15), Vector3(0, 0.52, -2.9), steel)
			for support_x in [-2.65, 2.65]:
				_box_material(root, Vector3(0.28, 4.0, 0.28), Vector3(support_x, 2.25, 2.8), safety)
			_box_material(root, Vector3(5.6, 0.3, 0.34), Vector3(0, 4.25, 2.8), steel)
		"port_customs":
			for column in range(5):
				_box_material(root, Vector3(0.12, 2.0, 0.12), Vector3(-2.0 + float(column), 1.35, -1.8), steel)
		"port_lighthouse":
			var tower := CylinderMesh.new()
			tower.top_radius = 0.48
			tower.bottom_radius = 0.78
			tower.height = 6.8
			var tower_node := MeshInstance3D.new()
			tower_node.mesh = tower
			tower_node.position = Vector3(0, 3.72, 0.2)
			tower_node.material_override = _material(Color(0.84, 0.82, 0.72), 0.02, 0.68)
			root.add_child(tower_node)
			_box_material(root, Vector3(1.15, 0.42, 1.15), Vector3(0, 7.18, 0.2), safety)
		"port_fish_market":
			for bay in range(3):
				_box_material(root, Vector3(1.25, 1.25, 0.12), Vector3(-1.65 + float(bay) * 1.65, 1.1, -1.72), glass)
				_box_material(root, Vector3(1.3, 0.12, 0.18), Vector3(-1.65 + float(bay) * 1.65, 1.82, -1.72), safety)
		"port_coast_guard":
			_box_material(root, Vector3(2.2, 0.42, 1.05), Vector3(0, 0.65, -2.85), safety)
			_box_material(root, Vector3(0.12, 2.2, 0.12), Vector3(2.4, 1.55, 2.35), steel)
			_box_material(root, Vector3(0.75, 0.10, 0.75), Vector3(2.4, 2.72, 2.35), glass)
	# Flood-rated exterior lights are low-cost emissive accents, not dynamic lights.
	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(1.0, 0.78, 0.42)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(1.0, 0.48, 0.16)
	lamp_material.emission_energy_multiplier = 0.7
	for lamp_x in [-2.7, 2.7]:
		_box_material(root, Vector3(0.12, 0.12, 0.12), Vector3(lamp_x, 0.48, -2.85), lamp_material)
	root.set_meta("port_facility", true)
	root.set_meta("port_kind", kind)
	root.set_meta("port_floor_area", body_width * body_depth * float(floors))

func _build_civic_landmark(root: Node3D, kind: String, floors: int, paint: Color) -> void:
	var height := float(floors) * 1.9
	_box(root, Vector3(6.2, 0.28, 6.2), Vector3(0, 0.14, 0), Color(0.34, 0.36, 0.37))
	var footprint := Vector3(5.3, height, 4.8)
	_box(root, footprint, Vector3(0, 0.28 + height * 0.5, 0), paint, 0.0, 0.32)
	var glass := _material(Color(0.12, 0.27, 0.34), 0.25, 0.16)
	for floor_index in range(maxi(1, floors)):
		var y := 0.62 + float(floor_index) * 1.9
		for side in 4:
			var size := Vector3(0.72, 0.82, 0.06) if side < 2 else Vector3(0.06, 0.82, 0.72)
			for window_index in 3:
				var offset := -1.45 + float(window_index) * 1.45
				var pos := Vector3(offset, y, -2.43 if side == 0 else 2.43) if side < 2 else Vector3(-2.68 if side == 2 else 2.68, y, offset)
				_box_material(root, size, pos, glass)
	if kind == "stadium":
		var ring := TorusMesh.new()
		ring.inner_radius = 2.1
		ring.outer_radius = 2.8
		var ring_node := MeshInstance3D.new()
		ring_node.mesh = ring
		ring_node.position.y = height + 0.5
		ring_node.material_override = _material(Color(0.28, 0.43, 0.32))
		root.add_child(ring_node)
	elif kind == "airport":
		_box(root, Vector3(8.0, 0.12, 2.0), Vector3(0, 0.24, -4.2), Color(0.25, 0.27, 0.29))
	elif kind == "solar_plant":
		for panel_index in range(5):
			_box(root, Vector3(1.0, 0.08, 2.2), Vector3(-2.2 + float(panel_index) * 1.1, 0.65, -3.0), Color(0.08, 0.22, 0.38), 0.55, 0.2)

func _build_building(root: Node3D, floors: int, paint: Color, style: String, kind: String = "") -> void:
	var asset_path := "res://assets/models/buildings/residential.glb"
	if style == "home":
		var residential_variants: Array[String] = []
		if floors <= 3:
			residential_variants = [
				"res://assets/models/real_city/houses/house_bungalow.glb",
				"res://assets/models/real_city/houses/house_cottage.glb",
				"res://assets/models/real_city/houses/house_gable_yellow.glb",
				"res://assets/models/real_city/houses/house_hip_brick.glb",
				"res://assets/models/real_city/houses/house_modern.glb"
			]
		elif floors <= 6:
			residential_variants = [
				"res://assets/models/real_city/apartments/euro_apartment.glb",
				"res://assets/models/real_city/apartments/modern_midrise.glb",
				"res://assets/models/real_city/apartments/townhouse_row.glb",
				"res://assets/models/real_city/apartments/walkup_brick.glb",
				"res://assets/models/real_city/apartments/walkup_yellow.glb"
			]
		else:
			residential_variants = [
				"res://assets/models/real_city/towers/tower_brick_point.glb",
				"res://assets/models/real_city/towers/tower_glass_balcony.glb",
				"res://assets/models/real_city/towers/tower_slab.glb",
				"res://assets/models/real_city/towers/tower_twin.glb"
			]
		asset_path = residential_variants[absi(kind.hash()) % residential_variants.size()]
	elif style == "shop":
		# Use distinct authored GLB architecture at each upgrade tier.
		if floors <= 4:
			var retail_variants: Array[String] = [
				"res://assets/models/real_city/commercial/corner_store.glb",
				"res://assets/models/real_city/commercial/mini_mart.glb",
				"res://assets/models/real_city/commercial/shop_row.glb",
				"res://assets/models/real_city/commercial/cafe.glb"
			]
			asset_path = retail_variants[absi(kind.hash()) % retail_variants.size()]
		elif floors <= 8:
			var office_variants: Array[String] = [
				"res://assets/models/real_city/commercial/office_loft.glb",
				"res://assets/models/real_city/commercial/office_stone.glb",
				"res://assets/models/real_city/commercial/office_ribbon.glb",
				"res://assets/models/real_city/commercial/bank.glb"
			]
			asset_path = office_variants[absi(kind.hash()) % office_variants.size()]
		else:
			var tower_variants: Array[String] = [
				"res://assets/models/real_city/commercial/office_glass.glb",
				"res://assets/models/real_city/skyscrapers/sky_glass.glb",
				"res://assets/models/real_city/skyscrapers/sky_grid.glb",
				"res://assets/models/real_city/skyscrapers/sky_deco.glb"
			]
			asset_path = tower_variants[absi(kind.hash()) % tower_variants.size()]
	elif style == "factory":
		asset_path = "res://assets/models/buildings/factory.glb"
	elif style == "tower":
		asset_path = "res://assets/models/buildings/skyscraper.glb"
	if ResourceLoader.exists(asset_path):
		var building_scene := load(asset_path) as PackedScene
		if building_scene:
			var building_model := building_scene.instantiate()
			_enhance_model_materials(building_model)
			_enhance_building_materials(building_model, paint)
			_box(root, Vector3(5.35, 0.22, 5.35), Vector3(0, 0.11, 0), Color(0.38, 0.39, 0.37), 0.0, 0.9)
			root.add_child(building_model)
			_normalize_building_model(building_model, float(floors) * 2.35)
			_ground_model_on_foundation(root, building_model)
			# Imported GLBs have different roof heights even after plot normalization.
			# Anchor every procedural roof detail to the actual grounded mesh bounds,
			# not the requested floor count (which left rooftop panels visibly floating).
			var finish_height := _building_model_top_height(root, building_model)
			# Imported GLBs already contain their authored facade detail. Avoid
			# stamping fixed-coordinate glazing over models with different footprints;
			# it creates detached dark panels on narrow towers and apartments.
			_add_modern_building_finish(root, style, paint, finish_height)
			_box(root, Vector3(1.35, 0.045, 0.72), Vector3(0, 0.225, -2.12), Color(0.58, 0.57, 0.52), 0.0, 0.9)
			return
	var height := float(floors) * 2.35
	_box(root, Vector3(3.05, 0.28, 3.05), Vector3(0, 0.16, 0), Color(0.34, 0.34, 0.32))
	_box(root, Vector3(2.75, height, 2.75), Vector3(0, 0.3 + height * 0.5, 0), paint, 0.0, 0.35)
	var window_mat := _material(Color(0.12, 0.25, 0.32), 0.28, 0.18)
	var trim_mat := _material(Color(0.88, 0.84, 0.72))
	for floor_index in floors:
		var y := 0.65 + float(floor_index) * 2.35
		for side in 4:
			for window_index in 2:
				var offset := -0.72 if window_index == 0 else 0.72
				var size := Vector3(0.55, 0.9, 0.07) if side < 2 else Vector3(0.07, 0.9, 0.55)
				var pos := Vector3(offset, y, -1.39 if side == 0 else 1.39) if side < 2 else Vector3(-1.39 if side == 2 else 1.39, y, offset)
				_box_material(root, size, pos, window_mat)
		if style == "home":
			_box_material(root, Vector3(2.9, 0.12, 2.9), Vector3(0, y + 1.05, 0), trim_mat)
	if style == "shop":
		_box(root, Vector3(2.9, 0.8, 0.12), Vector3(0, 0.82, -1.43), Color(0.12, 0.29, 0.38))
		_box(root, Vector3(3.0, 0.22, 3.0), Vector3(0, height + 0.48, 0), Color(0.2, 0.28, 0.34))
	elif style == "factory":
		_box(root, Vector3(0.65, 2.0, 0.65), Vector3(0.8, height + 1.0, 0.8), Color(0.36, 0.37, 0.36))
		_box(root, Vector3(0.9, 0.2, 0.9), Vector3(0.8, height + 2.05, 0.8), Color(0.25, 0.26, 0.25))
		var fan := Node3D.new()
		fan.position = Vector3(0.8, height + 2.18, 0.8)
		root.add_child(fan)
		for blade in 3:
			var angle := float(blade) * TAU / 3.0
			_box(fan, Vector3(0.12, 0.05, 0.78), Vector3(sin(angle) * 0.36, 0, cos(angle) * 0.36), Color(0.24, 0.25, 0.25))
		root.set_meta("fan", fan)
	else:
		var roof := CylinderMesh.new()
		roof.top_radius = 0.0
		roof.bottom_radius = 2.0
		roof.height = 1.0
		var roof_node := MeshInstance3D.new()
		roof_node.mesh = roof
		roof_node.position.y = height + 0.78
		roof_node.material_override = _material(Color(0.52, 0.22, 0.16))
		root.add_child(roof_node)

func _add_tower_glazing(root: Node3D, height: float) -> void:
	# Add a continuous curtain-wall rhythm over tall imported tower facades.
	var glass := _material(Color(0.045, 0.19, 0.27), 0.32, 0.12)
	var mullion := _material(Color(0.72, 0.76, 0.77), 0.72, 0.34)
	var floor_count := maxi(3, int(height / 2.35))
	for floor_index in floor_count:
		var y := 0.92 + float(floor_index) * (height / float(floor_count))
		for x in [-1.78, -0.90, 0.0, 0.90, 1.78]:
			_box_material(root, Vector3(0.70, 1.28, 0.045), Vector3(x, y, -2.69), glass)
			_box_material(root, Vector3(0.70, 1.28, 0.045), Vector3(x, y, 2.69), glass)
			_box_material(root, Vector3(0.045, 1.28, 0.70), Vector3(-2.69, y, x), glass)
			_box_material(root, Vector3(0.045, 1.28, 0.70), Vector3(2.69, y, x), glass)
		for x in [-2.25, -1.34, -0.45, 0.45, 1.34, 2.25]:
			_box_material(root, Vector3(0.055, 1.42, 0.055), Vector3(x, y, -2.72), mullion)
			_box_material(root, Vector3(0.055, 1.42, 0.055), Vector3(x, y, 2.72), mullion)

func _enhance_building_materials(node: Node, paint: Color) -> void:
	# Remove the washed-out white-plastic look from untextured facade materials
	# while preserving authored albedo maps and their detail.
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			for surface_index in mesh_instance.mesh.get_surface_count():
				var source := mesh_instance.get_active_material(surface_index)
				if source is StandardMaterial3D:
					var tuned := (source as StandardMaterial3D).duplicate() as StandardMaterial3D
					if tuned.albedo_texture == null and tuned.albedo_color.r > 0.78 and tuned.albedo_color.g > 0.78 and tuned.albedo_color.b > 0.74:
						var facade_tint := Color(0.78, 0.72, 0.62) if paint.r > 0.55 else Color(0.62, 0.66, 0.67)
						tuned.albedo_color = tuned.albedo_color * facade_tint
					tuned.roughness = maxf(tuned.roughness, 0.62)
					mesh_instance.set_surface_override_material(surface_index, tuned)
	for child in node.get_children():
		_enhance_building_materials(child, paint)

func _transform_to_ancestor(ancestor: Node3D, node: Node3D) -> Transform3D:
	# Compose local transforms; safe for detached preview models.
	var result := Transform3D.IDENTITY
	var current: Node = node
	while current != null and current != ancestor:
		if current is Node3D:
			result = (current as Node3D).transform * result
		current = current.get_parent()
	return result


func _normalize_building_model(model: Node3D, desired_height: float) -> void:
	# Imported architecture varies widely in scale; fit each house/apartment
	# inside its plot while preserving its original proportions and textures.
	var bounds := AABB()
	var has_bounds := false
	var pending: Array[Node] = [model]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_node := current as MeshInstance3D
			if mesh_node.mesh != null:
				var relative_transform := _transform_to_ancestor(model, mesh_node)
				var local_bounds: AABB = relative_transform * mesh_node.get_aabb()
				bounds = local_bounds if not has_bounds else bounds.merge(local_bounds)
				has_bounds = true
		for child in current.get_children():
			pending.append(child)
	if not has_bounds or bounds.size.x <= 0.001 or bounds.size.z <= 0.001 or bounds.size.y <= 0.001:
		return
	var footprint := maxf(bounds.size.x, bounds.size.z)
	var fit_scale := minf(5.25 / footprint, clampf(desired_height + 1.2, 6.2, 31.0) / bounds.size.y)
	model.scale = Vector3.ONE * fit_scale
	model.position = Vector3(-bounds.get_center().x * fit_scale, -bounds.position.y * fit_scale, -bounds.get_center().z * fit_scale)


func _ground_model_on_foundation(root: Node3D, model: Node3D) -> void:
	var lowest_y := INF
	var pending: Array[Node] = [model]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_node := current as MeshInstance3D
			if mesh_node.mesh != null:
				var local_transform := _transform_to_ancestor(root, mesh_node)
				var bounds := local_transform * mesh_node.get_aabb()
				lowest_y = minf(lowest_y, bounds.position.y)
		for child in current.get_children():
			pending.append(child)
	if is_finite(lowest_y):
		model.position.y += 0.20 - lowest_y


func _building_model_top_height(root: Node3D, model: Node3D) -> float:
	# Measure the imported model after normalization and foundation placement.
	# The bounds are transformed into the building root's local space so roof
	# equipment and glazing remain attached regardless of the source GLB origin.
	var highest_y := 0.20
	var pending: Array[Node] = [model]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_node := current as MeshInstance3D
			if mesh_node.mesh != null:
				var local_transform := _transform_to_ancestor(root, mesh_node)
				var bounds: AABB = local_transform * mesh_node.get_aabb()
				highest_y = maxf(highest_y, bounds.position.y + bounds.size.y)
		for child in current.get_children():
			pending.append(child)
	return highest_y

func _build_service(root: Node3D, kind: String) -> void:
	var base_color := Color(0.35, 0.43, 0.52)
	var tower_height := 3.2
	match kind:
		"power":
			base_color = Color(0.83, 0.62, 0.20)
			tower_height = 4.2
			_box(root, Vector3(0.22, 3.4, 0.22), Vector3(0, 1.8, 0), Color(0.28, 0.29, 0.30))
			_box(root, Vector3(2.8, 0.12, 0.12), Vector3(0, 3.0, 0), Color(0.82, 0.78, 0.55))
		"water":
			base_color = Color(0.20, 0.53, 0.76)
			tower_height = 4.0
			var tank := MeshInstance3D.new()
			var tank_mesh := CylinderMesh.new()
			tank_mesh.top_radius = 1.0
			tank_mesh.bottom_radius = 1.0
			tank_mesh.height = 1.4
			tank.mesh = tank_mesh
			tank.position.y = 3.0
			tank.material_override = _material(base_color)
			root.add_child(tank)
		"clinic":
			base_color = Color(0.82, 0.86, 0.84)
		"school":
			base_color = Color(0.78, 0.66, 0.32)
		"police":
			base_color = Color(0.20, 0.32, 0.55)
		"waste":
			base_color = Color(0.34, 0.48, 0.31)
	_box(root, Vector3(3.0, 0.25, 3.0), Vector3(0, 0.14, 0), Color(0.30, 0.31, 0.30))
	if kind != "power" and kind != "water":
		_box(root, Vector3(2.65, tower_height, 2.65), Vector3(0, 0.25 + tower_height * 0.5, 0), base_color)
		_box(root, Vector3(1.1, 0.65, 0.08), Vector3(0, 1.0, -1.36), Color(0.92, 0.90, 0.76))
	else:
		_box(root, Vector3(2.2, 0.35, 2.2), Vector3(0, 0.5, 0), base_color)

func _build_park(root: Node3D) -> void:
	_box(root, Vector3(GRID, 0.12, GRID), Vector3(0, 0.05, 0), Color(0.22, 0.48, 0.22))
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			_build_tree_at(root, Vector3(x, 0.12, z), 0.75)
	_box(root, Vector3(0.55, 0.18, 2.2), Vector3(0, 0.2, 0), Color(0.68, 0.58, 0.4))

func _build_tree(root: Node3D) -> void:
	_build_tree_at(root, Vector3.ZERO, 1.0)
	root.set_meta("sway", true)
	root.set_meta("sway_phase", float(abs(hash(root.name))) * 0.001)

func _build_tree_at(root: Node3D, at: Vector3, scale_value: float) -> void:
	# Fuller park/street tree: tapered bark trunk, visible limbs and layered
	# foliage clusters instead of one oversized primitive sphere.
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.075 * scale_value
	trunk_mesh.bottom_radius = 0.19 * scale_value
	trunk_mesh.height = 1.75 * scale_value
	trunk_mesh.radial_segments = 9
	trunk.mesh = trunk_mesh
	trunk.position = at + Vector3(0, 0.875 * scale_value, 0)
	trunk.material_override = _material(Color(0.29, 0.17, 0.095), 0.0, 0.94)
	root.add_child(trunk)
	var branch_specs := [
		[Vector3(-0.48, 1.55, 0.02), Vector3(-0.12, 2.18, 0.02)],
		[Vector3(0.43, 1.62, 0.08), Vector3(0.12, 2.22, 0.08)],
		[Vector3(0.02, 1.72, -0.42), Vector3(0.02, 2.26, -0.12)],
		[Vector3(-0.05, 1.66, 0.40), Vector3(-0.02, 2.20, 0.12)]
	]
	for spec in branch_specs:
		_add_tree_branch(root, at + spec[0] * scale_value, at + spec[1] * scale_value, scale_value)
	var leaf_colors := [
		Color(0.10, 0.31, 0.12), Color(0.14, 0.40, 0.16),
		Color(0.19, 0.46, 0.19), Color(0.12, 0.35, 0.13),
		Color(0.23, 0.43, 0.16)
	]
	var crown_specs := [
		[Vector3(0, 2.45, 0), 0.76],
		[Vector3(-0.55, 2.22, 0.02), 0.57],
		[Vector3(0.53, 2.28, 0.08), 0.60],
		[Vector3(0.02, 2.25, -0.52), 0.57],
		[Vector3(-0.02, 2.30, 0.50), 0.58],
		[Vector3(0.0, 2.92, 0.02), 0.53]
	]
	for index in crown_specs.size():
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = float(crown_specs[index][1]) * scale_value
		crown_mesh.height = float(crown_specs[index][1]) * 1.55 * scale_value
		crown_mesh.radial_segments = 14
		crown_mesh.rings = 9
		crown.mesh = crown_mesh
		crown.position = at + crown_specs[index][0] * scale_value
		crown.material_override = _material(leaf_colors[index % leaf_colors.size()], 0.0, 0.92)
		root.add_child(crown)

func _add_tree_branch(root: Node3D, start: Vector3, finish: Vector3, scale_value: float) -> void:
	var branch := MeshInstance3D.new()
	var branch_mesh := CylinderMesh.new()
	branch_mesh.top_radius = 0.035 * scale_value
	branch_mesh.bottom_radius = 0.085 * scale_value
	branch_mesh.height = start.distance_to(finish)
	branch_mesh.radial_segments = 7
	branch.mesh = branch_mesh
	branch.position = (start + finish) * 0.5
	branch.quaternion = Quaternion(Vector3.UP, (finish - start).normalized())
	branch.material_override = _material(Color(0.34, 0.21, 0.11), 0.0, 0.95)
	root.add_child(branch)

func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color, metallic := 0.0, roughness := 0.72) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = at
	mesh_instance.material_override = _material(color, metallic, roughness)
	parent.add_child(mesh_instance)
	return mesh_instance

func _box_material(parent: Node3D, size: Vector3, at: Vector3, mat: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = at
	mesh_instance.material_override = mat
	parent.add_child(mesh_instance)

func _make_surface_normal_texture(texture_key: String) -> Texture2D:
	if surface_normal_cache.has(texture_key):
		return surface_normal_cache[texture_key]
	const TEXTURE_SIZE := 128
	var noise := FastNoiseLite.new()
	noise.seed = absi(hash(texture_key)) + 1709
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.075
	noise.fractal_octaves = 3
	noise.fractal_gain = 0.48
	var pixels := Image.create(TEXTURE_SIZE, TEXTURE_SIZE, false, Image.FORMAT_RGBA8)
	for py in TEXTURE_SIZE:
		for px in TEXTURE_SIZE:
			var x := float(px)
			var y := float(py)
			var dx := noise.get_noise_2d(x + 1.0, y) - noise.get_noise_2d(x - 1.0, y)
			var dy := noise.get_noise_2d(x, y + 1.0) - noise.get_noise_2d(x, y - 1.0)
			var normal := Vector3(-dx * 3.2, -dy * 3.2, 1.0).normalized()
			pixels.set_pixel(px, py, Color(normal.x * 0.5 + 0.5, normal.y * 0.5 + 0.5, normal.z * 0.5 + 0.5, 1.0))
	var texture := ImageTexture.create_from_image(pixels)
	surface_normal_cache[texture_key] = texture
	return texture

func _material(color: Color, metallic := 0.0, roughness := 0.72) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic
	mat.roughness = roughness
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(1.35, 1.35, 1.35)
	if roughness >= 0.65 and metallic < 0.2:
		var texture_key := color.to_html(false)
		if not surface_texture_cache.has(texture_key):
			const TEXTURE_SIZE := 128
			var pixels := Image.create(TEXTURE_SIZE, TEXTURE_SIZE, false, Image.FORMAT_RGBA8)
			var noise := FastNoiseLite.new()
			noise.seed = absi(hash(texture_key))
			noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
			noise.frequency = 0.075
			noise.fractal_octaves = 3
			noise.fractal_gain = 0.48
			for py in TEXTURE_SIZE:
				for px in TEXTURE_SIZE:
					var broad := noise.get_noise_2d(float(px), float(py))
					var fine := noise.get_noise_2d(float(px) * 2.7, float(py) * 2.7)
					var grain := clampf(0.88 + broad * 0.11 + fine * 0.045, 0.68, 1.08)
					pixels.set_pixel(px, py, Color(grain, grain, grain, 1.0))
			surface_texture_cache[texture_key] = ImageTexture.create_from_image(pixels)
		mat.albedo_texture = surface_texture_cache[texture_key]
		mat.normal_enabled = true
		mat.normal_texture = _make_surface_normal_texture(texture_key)
		mat.normal_scale = 0.28
	return mat

func _enhance_model_materials(node: Node) -> void:
	# Preserve imported textures while tuning physically based response for
	# consistent daylight and night lighting across the imported GLB library.
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			for surface_index in mesh_instance.mesh.get_surface_count():
				var source_material := mesh_instance.get_active_material(surface_index)
				# A null surface reaches the GLES3 material dependency callbacks and
				# produces "Parameter material is null" at render time. The source
				# audit (scripts/tests/audit_source_surface_materials.gd) currently
				# finds no material-less imported surface, so this is a defensive
				# guard: it fires only when a surface truly has no material, never
				# overrides an authored one, and writes the override to this instance
				# rather than to the shared imported mesh.
				if source_material == null:
					var fallback := StandardMaterial3D.new()
					fallback.albedo_color = Color(0.62, 0.64, 0.66, 1.0)
					fallback.metallic = 0.0
					fallback.roughness = 0.82
					fallback.uv1_triplanar = true
					mesh_instance.set_surface_override_material(surface_index, fallback)
					continue
				if source_material is StandardMaterial3D:
					var tuned := (source_material as StandardMaterial3D).duplicate() as StandardMaterial3D
					tuned.roughness = clampf(tuned.roughness, 0.28, 0.94)
					tuned.metallic = clampf(tuned.metallic, 0.0, 0.82)
					# Add subtle procedural micro-normal detail only when the source
					# material has no authored normal map; preserve imported PBR maps.
					if tuned.normal_texture == null and tuned.roughness >= 0.58 and tuned.metallic < 0.25:
						var detail_key := "imported_" + str(mesh_instance.mesh.resource_path) + "_" + str(surface_index)
						tuned.normal_enabled = true
						tuned.normal_texture = _make_surface_normal_texture(detail_key)
						tuned.normal_scale = 0.16
					mesh_instance.set_surface_override_material(surface_index, tuned)
	for child in node.get_children():
		_enhance_model_materials(child)


func _animate_city(delta: float) -> void:
	var clock := Time.get_ticks_msec() * 0.001
	for item in city_items.get_children():
		if not is_instance_valid(item):
			continue
		if item.has_meta("sway"):
			var phase := float(item.get_meta("sway_phase", 0.0))
			item.rotation.z = sin(clock * 1.35 + phase) * 0.025
		if item.has_meta("fan"):
			var fan: Node3D = item.get_meta("fan")
			if is_instance_valid(fan):
				fan.rotation.y += delta * 2.8

func _grid_cell(world_x: float, world_z: float) -> Vector2i:
	return Vector2i(roundi(world_x / GRID), roundi(world_z / GRID))

func _count_connected_homes(pipe_kind: String, facility_kind: String) -> int:
	# Single pass over placed_items builds lookup tables; the flood fill then
	# runs in O(cells) instead of rescanning every item for every neighbour.
	var pipe_cells: Dictionary = {}
	var connected: Dictionary = {}
	var frontier: Array[Vector2i] = []
	var homes: Array[Vector2i] = []
	for item in placed_items:
		var item_kind := str(item.get("kind", ""))
		var cell := _grid_cell(float(item.get("x", 0.0)), float(item.get("z", 0.0)))
		if item_kind == pipe_kind:
			pipe_cells[cell] = true
		elif item_kind == facility_kind or (facility_kind == "water" and item_kind == "water_tower") or (facility_kind == "waste" and item_kind == "sewage_plant"):
			if not connected.has(cell):
				connected[cell] = true
				frontier.append(cell)
		elif item_kind == "residential":
			homes.append(cell)
	var head := 0
	while head < frontier.size():
		var current: Vector2i = frontier[head]
		head += 1
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var next_cell: Vector2i = current + offset
			if connected.has(next_cell) or not pipe_cells.has(next_cell):
				continue
			connected[next_cell] = true
			frontier.append(next_cell)
	var served := 0
	for home in homes:
		for offset in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if connected.has(home + offset):
				served += 1
				break
	return served

func _erase_at(point: Vector3) -> void:
	var key := _cell_key(point)
	if not occupied.has(key):
		_play_sound("error")
		_set_status("Nothing to remove here")
		return
	for index in range(placed_items.size() - 1, -1, -1):
		var entry: Dictionary = placed_items[index]
		if _cell_key(Vector3(float(entry.x), 0, float(entry.z))) == key:
			money += int(float(BUILD_COSTS.get(str(entry.kind), 0)) * 0.5)
			placed_items.remove_at(index)
			break
	_rebuild_city()
	_play_sound("demolish")
	_refresh_stats()
	_set_status("Removed • 50% refund credited")

func _rebuild_city() -> void:
	for child in city_items.get_children():
		child.queue_free()
	occupied.clear()
	road_network.clear()
	road_nodes.clear()
	rail_network.clear()
	rail_signal_materials.clear()
	ships.clear()
	_create_starting_roads()
	for entry in placed_items:
		_add_city_item(str(entry.kind), Vector3(float(entry.x), 0, float(entry.z)), false)
	_rebuild_road_surface_network()
	_setup_ship_navigation()
	road_network_revision += 1

func _vehicle_wheel(root: Node3D, at: Vector3, radius: float = 0.34) -> void:
	var tire := MeshInstance3D.new()
	var tire_mesh := CylinderMesh.new()
	tire_mesh.top_radius = radius
	tire_mesh.bottom_radius = radius
	tire_mesh.height = 0.20
	tire.mesh = tire_mesh
	tire.rotation.x = PI * 0.5
	tire.position = at
	tire.material_override = _material(Color(0.035, 0.04, 0.045), 0.0, 0.92)
	root.add_child(tire)
	var hub := MeshInstance3D.new()
	var hub_mesh := CylinderMesh.new()
	hub_mesh.top_radius = radius * 0.48
	hub_mesh.bottom_radius = radius * 0.48
	hub_mesh.height = 0.215
	hub.mesh = hub_mesh
	hub.rotation.x = PI * 0.5
	hub.position = at
	hub.material_override = _material(Color(0.62, 0.65, 0.68), 0.78, 0.26)
	root.add_child(hub)

func _build_modern_vehicle(root: Node3D, kind: String, paint: Color) -> void:
	var glass := _material(Color(0.045, 0.12, 0.17), 0.32, 0.12)
	var body := _material(paint, 0.28, 0.24)
	var trim := _material(Color(0.10, 0.12, 0.14), 0.55, 0.32)
	var chrome := _material(Color(0.72, 0.76, 0.78), 0.82, 0.22)
	var lamp := _material(Color(0.92, 0.91, 0.78), 0.12, 0.18)
	lamp.emission_enabled = true
	lamp.emission = Color(0.8, 0.75, 0.55)
	if kind == "bus":
		_box_material(root, Vector3(7.0, 1.45, 1.72), Vector3(0, 1.12, 0), body)
		_box_material(root, Vector3(6.65, 0.82, 1.64), Vector3(0.05, 2.18, 0), glass)
		_box_material(root, Vector3(7.02, 0.16, 1.76), Vector3(0, 0.40, 0), trim)
		for x in [-2.75, -1.85, -0.95, -0.05, 0.85, 1.75, 2.65]:
			_box_material(root, Vector3(0.06, 0.78, 1.70), Vector3(x, 2.18, 0), chrome)
		_box_material(root, Vector3(0.10, 1.20, 1.72), Vector3(2.75, 1.65, 0), trim)
		for x in [-2.45, 2.25]:
			for z in [-0.91, 0.91]:
				_vehicle_wheel(root, Vector3(x, 0.43, z), 0.39)
		_box_material(root, Vector3(0.12, 0.20, 0.08), Vector3(3.52, 0.90, -0.48), lamp)
		_box_material(root, Vector3(0.12, 0.20, 0.08), Vector3(3.52, 0.90, 0.48), lamp)
	else:
		var is_truck := kind == "truck"
		var length := 2.65 if is_truck else 2.15
		_box_material(root, Vector3(length, 0.52, 1.32), Vector3(-0.05, 0.72, 0), body)
		_box_material(root, Vector3(1.28, 0.74, 1.24), Vector3(0.48, 1.30, 0), body)
		_box_material(root, Vector3(1.05, 0.56, 1.17), Vector3(0.52, 1.34, 0), glass)
		_box_material(root, Vector3(0.12, 0.62, 1.28), Vector3(-0.30, 1.32, 0), trim)
		_box_material(root, Vector3(0.18, 0.22, 1.35), Vector3(1.32, 0.60, 0), chrome)
		for x in [-0.92, 0.92]:
			for z in [-0.72, 0.72]:
				_vehicle_wheel(root, Vector3(x, 0.39, z), 0.31)
		for z in [-0.48, 0.48]:
			_box_material(root, Vector3(0.10, 0.18, 0.12), Vector3(1.40, 0.84, z), lamp)
			_box_material(root, Vector3(0.10, 0.16, 0.12), Vector3(-1.36, 0.78, z), _material(Color(0.72, 0.045, 0.025), 0.12, 0.22))
		_box_material(root, Vector3(0.24, 0.20, 0.14), Vector3(0.35, 1.28, -0.78), trim)
		_box_material(root, Vector3(0.24, 0.20, 0.14), Vector3(0.35, 1.28, 0.78), trim)
		if is_truck:
			_box_material(root, Vector3(3.45, 1.28, 1.42), Vector3(-3.02, 1.00, 0), _material(Color(0.12, 0.34, 0.52), 0.28, 0.38))
			_box_material(root, Vector3(3.48, 0.10, 1.46), Vector3(-3.02, 0.34, 0), trim)
			for x in [-4.10, -2.15]:
				for z in [-0.80, 0.80]:
					_vehicle_wheel(root, Vector3(x, 0.36, z), 0.29)

func _add_modern_building_finish(root: Node3D, style: String, _paint: Color, height: float) -> void:
	# Imported building meshes have their own windows, facade bands and roof
	# silhouette. Keep only a compact rooftop service unit within the centre
	# of the normalized footprint; no fixed-width panels are allowed to float
	# beyond the actual GLB facade.
	var concrete := _material(Color(0.68, 0.68, 0.64), 0.0, 0.88)
	var metal := _material(Color(0.22, 0.25, 0.28), 0.72, 0.28)
	var plant_width := 0.72 if style == "tower" else 0.58
	var plant_depth := 0.62 if style == "tower" else 0.48
	_box_material(root, Vector3(plant_width, 0.28, plant_depth),
		Vector3(0.0, height + 0.14, 0.0), concrete)
	_box_material(root, Vector3(plant_width * 0.72, 0.08, plant_depth * 0.72),
		Vector3(0.0, height + 0.32, 0.0), metal)


func _create_traffic() -> void:
	# Detailed mixed fleet: cars, taxis, trucks, buses, emergency and service vehicles.
	var vehicle_paths: Array[String] = [
		# Eight guaranteed heavy vehicles lead the fleet so trucks are visible
		# in the first camera audit instead of being lost in a random shuffle.
		"res://assets/models/vehicles_hd/vehicle.truck.high_detail.glb",
		"res://assets/models/real_city/vehicles/garbage_truck.glb",
		"res://assets/models/real_city/vehicles/firetruck.glb",
		"res://assets/models/real_city/vehicles/backhoe_yellow.glb",
		"res://assets/models/vehicles_hd/vehicle.truck.high_detail.glb",
		"res://assets/models/real_city/vehicles/garbage_truck.glb",
		"res://assets/models/vehicles_hd/vehicle.truck.high_detail.glb",
		"res://assets/models/real_city/vehicles/firetruck.glb",
		"res://assets/models/vehicles_hd/vehicle.bus.glb",
		"res://assets/models/vehicles_hd/vehicle.pickup.glb",
		"res://assets/models/vehicles_hd/vehicle.sedan.glb",
		"res://assets/models/vehicles_hd/vehicle.suv.glb",
		"res://assets/models/vehicles_hd/vehicle.taxi.glb",
		"res://assets/models/real_city/vehicles/ambulance.glb",
		"res://assets/models/real_city/vehicles/bicycle.glb",
		"res://assets/models/real_city/vehicles/coupe_navy.glb",
		"res://assets/models/real_city/vehicles/coupe_yellow.glb",
		"res://assets/models/real_city/vehicles/hatchback_green.glb",
		"res://assets/models/real_city/vehicles/hatchback_red.glb",
		"res://assets/models/real_city/vehicles/hatchback_white.glb",
		"res://assets/models/real_city/vehicles/pickup_grey.glb",
		"res://assets/models/real_city/vehicles/pickup_red.glb",
		"res://assets/models/real_city/vehicles/police.glb",
		"res://assets/models/real_city/vehicles/sedan_blue.glb",
		"res://assets/models/real_city/vehicles/suv_black.glb",
		"res://assets/models/real_city/vehicles/van_minibus.glb"
	]
	var road_keys: Array = road_network.keys()
	road_keys.sort()
	if road_keys.is_empty():
		return
	var used_spawn_points: Array[Vector3] = []
	for index in vehicle_paths.size():
		var vehicle := Node3D.new()
		vehicle.name = "TrafficVehicle_%02d_%s" % [index + 1, "Truck" if index < 8 else "RoadUser"]
		# Assign every vehicle a distinct road node with a real spatial headway.
		# This prevents the startup fleet from stacking at intersections or
		# overlapping long trucks before the traffic controller begins braking.
		var start_key := str(road_keys[posmod(index * maxi(1, int(road_keys.size() / vehicle_paths.size())), road_keys.size())])
		var minimum_spacing := 15.0 if index < 8 else 11.0
		for offset in road_keys.size():
			var candidate_key := str(road_keys[posmod(index * maxi(1, int(road_keys.size() / vehicle_paths.size())) + offset, road_keys.size())])
			var candidate_point: Vector3 = road_network[candidate_key]
			var spawn_is_clear := true
			for other_spawn in used_spawn_points:
				if candidate_point.distance_to(other_spawn) < minimum_spacing:
					spawn_is_clear = false
					break
			if spawn_is_clear:
				start_key = candidate_key
				break
		used_spawn_points.append(road_network[start_key])
		vehicle.set_meta("road_key", start_key)
		vehicle.set_meta("route_cycle", 0)
		var destination_key := _choose_traffic_destination(start_key, index, 0)
		vehicle.set_meta("destination_road_key", destination_key)
		vehicle.set_meta("route_revision", road_network_revision)
		vehicle.set_meta("next_road_key", _choose_next_road_key(start_key, "", index, destination_key))
		vehicle.set_meta("previous_road_key", "")
		vehicle.set_meta("road_progress", 0.0)
		vehicle.set_meta("home_road_key", start_key)
		# The bus shares the public road graph but observes passenger-stop dwell time.
		vehicle.set_meta("public_bus", index == 8)
		vehicle.set_meta("bus_dwell_remaining", 0.0)
		vehicle.set_meta("last_bus_stop_key", "")
		vehicle.set_meta("bus_route_active", false)
		vehicle.set_meta("bus_passengers", 0)
		add_child(vehicle)
		var model_path: String = vehicle_paths[index]
		var vehicle_paints := [Color(0.78, 0.78, 0.74), Color(0.12, 0.28, 0.42), Color(0.72, 0.12, 0.06), Color(0.18, 0.38, 0.22), Color(0.78, 0.58, 0.12)]
		if ResourceLoader.exists(model_path):
			var model_scene := load(model_path) as PackedScene
			if model_scene:
				var model := model_scene.instantiate() as Node3D
				if model:
					_enhance_model_materials(model)
					vehicle.add_child(model)
					# Imported GLB vehicles face local -Z; the traffic spline uses +X.
					_orient_asset_forward_x(model)
					_normalize_vehicle_model(model, index < 8)
		if vehicle.get_child_count() == 0:
			var vehicle_kind := "truck" if index < 8 else ("car" if index < 12 else ("pickup" if index < 14 else ("bus" if index < 16 else ("suv" if index < 18 else "taxi"))))
			_build_modern_vehicle(vehicle, vehicle_kind, vehicle_paints[index % vehicle_paints.size()])
		traffic.append(vehicle)
	print("TRAFFIC_FLEET trucks=8 total=", traffic.size())
	_update_traffic(0.0)

func _orient_asset_forward_x(model: Node3D) -> void:
	# GLB assets in this project use local -Z as their nose; the road/rail spline
	# simulation defines forward as +X. Rotate the imported child, not its mover.
	model.rotation.y = -PI * 0.5

func _orient_train_coach_forward_x(model: Node3D) -> void:
	# Coach assets are not guaranteed to share the locomotive's authored axis.
	# Inspect the unrotated mesh bounds and align the longest horizontal axis to
	# the consist's local X direction before the parent train follows the rails.
	var bounds := _measure_model_bounds(model)
	if bounds.size.x <= 0.001 and bounds.size.z <= 0.001:
		return
	model.rotation.y = 0.0 if bounds.size.x >= bounds.size.z else -PI * 0.5

func _normalize_train_model(model: Node3D, target_length: float = 12.0) -> void:
	var bounds := _measure_model_bounds(model)
	if bounds.size.length() <= 0.001:
		return
	var horizontal_length := maxf(bounds.size.x, bounds.size.z)
	var fit_scale := clampf(target_length / horizontal_length, 0.04, 8.0)
	model.scale = Vector3.ONE * fit_scale
	model.position = Vector3(-bounds.get_center().x * fit_scale, -bounds.position.y * fit_scale, -bounds.get_center().z * fit_scale)

func _measure_model_bounds(model: Node3D) -> AABB:
	# Measure in the model's own local space. Imported GLBs are normalized
	# before the train root enters the scene tree, so global_transform is invalid here.
	var bounds := AABB()
	var has_bounds := false
	var pending: Array[Node] = [model]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_node := current as MeshInstance3D
			if mesh_node.mesh != null:
				var relative_transform := Transform3D.IDENTITY
				var cursor: Node = mesh_node
				while cursor != model and cursor != null:
					if cursor is Node3D:
						relative_transform = (cursor as Node3D).transform * relative_transform
					cursor = cursor.get_parent()
				var local_bounds: AABB = relative_transform * mesh_node.get_aabb()
				bounds = local_bounds if not has_bounds else bounds.merge(local_bounds)
				has_bounds = true
		for child in current.get_children():
			pending.append(child)
	return bounds if has_bounds else AABB()

func _normalize_vehicle_model(model: Node3D, heavy_vehicle: bool) -> void:
	# Imported vehicle packs use inconsistent authoring scales and origins.
	# Fit each GLB to a predictable real-world road footprint and sit its wheels
	# on the asphalt so HD assets remain visible instead of becoming tiny specks.
	var bounds := AABB()
	var has_bounds := false
	var pending: Array[Node] = [model]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_node := current as MeshInstance3D
			if mesh_node.mesh != null:
				var relative_transform := _transform_to_ancestor(model, mesh_node)
				var local_bounds: AABB = relative_transform * mesh_node.get_aabb()
				bounds = local_bounds if not has_bounds else bounds.merge(local_bounds)
				has_bounds = true
		for child in current.get_children():
			pending.append(child)
	if not has_bounds or bounds.size.x <= 0.001 or bounds.size.z <= 0.001:
		return
	var horizontal_length := maxf(bounds.size.x, bounds.size.z)
	var target_length := 7.2 if heavy_vehicle else 3.8
	var fit_scale := clampf(target_length / horizontal_length, 0.08, 12.0)
	model.scale = Vector3.ONE * fit_scale
	model.position = Vector3(-bounds.get_center().x * fit_scale, -bounds.position.y * fit_scale, -bounds.get_center().z * fit_scale)


func _choose_traffic_destination(current_key: String, vehicle_index: int, route_cycle: int) -> String:
	var keys: Array = road_network.keys()
	keys.sort()
	if keys.size() < 2 or not road_network.has(current_key):
		return current_key
	var start_index := posmod(vehicle_index * 7 + route_cycle * 11, keys.size())
	for offset in keys.size():
		var candidate := str(keys[(start_index + offset) % keys.size()])
		if candidate == current_key:
			continue
		var path := RoadRouter.find_path(road_network, current_key, candidate)
		if path.size() > 1:
			return candidate
	return current_key


func _choose_next_road_key(current_key: String, previous_key: String, vehicle_index: int, destination_key: String = "") -> String:
	if not road_network.has(current_key):
		return current_key
	var destination := destination_key
	if destination == "" or not road_network.has(destination):
		destination = _choose_traffic_destination(current_key, vehicle_index, 0)
	if destination == current_key:
		return current_key
	# Prefer a shortest path that does not immediately reverse. Only permit a
	# U-turn when the previous node is the sole viable escape or topology changed.
	var path := RoadRouter.find_path(road_network, current_key, destination, previous_key)
	if path.size() < 2:
		path = RoadRouter.find_path(road_network, current_key, destination)
	return path[1] if path.size() > 1 else current_key


func _create_trains() -> void:
	# Three train classes: passenger, freight and high-speed.
	for index in 3:
		var train := Node3D.new()
		train.name = ["PassengerTrain", "FreightTrain", "HighSpeedTrain"][index]
		train.set_meta("train_class", index)
		train.set_meta("rail_key", "")
		train.set_meta("next_rail_key", "")
		train.set_meta("rail_progress", float(index) * 20.0)
		train.set_meta("dispatch_wait_remaining", RailTimetable.scheduled_delay(index, 2.0))
		# Each consist has a powered locomotive at its head; the express uses the
		# higher-detail variant while passenger/freight use the standard model.
		# Passenger and freight use the detailed standard locomotive; express
		# uses the high-detail locomotive. Each pulls one aligned coach.
		var train_path := "res://assets/models/transit_real/train_locomotive.glb"
		if index == 2:
			train_path = "res://assets/models/transit_real/train_locomotive_hd.glb"
		if ResourceLoader.exists(train_path):
			var train_scene := load(train_path) as PackedScene
			if train_scene:
				var train_model := train_scene.instantiate() as Node3D
				if train_model:
					_enhance_model_materials(train_model)
					# All three imported locomotives use the same local forward axis.
					# Do not reset the high-speed model's orientation after normalization.
					_orient_asset_forward_x(train_model)
					_normalize_train_model(train_model, 12.0)
					train.add_child(train_model)
		# Add exactly one full-size passenger coach behind each power unit.
		var coach_path := "res://assets/models/transit_real/train_coach.glb"
		if ResourceLoader.exists(coach_path):
			var coach_scene := load(coach_path) as PackedScene
			if coach_scene:
				for coach_index in 1:
					var coach_model := coach_scene.instantiate() as Node3D
					if coach_model:
						coach_model.name = "Coach_%02d" % (coach_index + 2)
						_enhance_model_materials(coach_model)
						_orient_train_coach_forward_x(coach_model)
						_normalize_train_model(coach_model, 8.0)
						coach_model.position.x = -10.5 * float(coach_index + 1)
						train.add_child(coach_model)
		else:
			push_warning("Train coach asset missing; train will run without its single passenger coach: " + coach_path)
		if not ResourceLoader.exists(train_path):
			push_warning("Train model missing: " + train_path)
		if train.get_child_count() == 0:
			push_error("Required realistic train asset failed to load: " + train_path)
			train.visible = false
		add_child(train)
		trains.append(train)
	_update_trains(0.0)



func _build_metro_train(parent: Node3D) -> void:
	var metro := Node3D.new()
	metro.name = "DedicatedMetroConsist"
	var body_color := Color(0.82, 0.86, 0.88)
	var belt_color := Color(0.05, 0.30, 0.48)
	var glass := _material(Color(0.025, 0.10, 0.16), 0.25, 0.16)
	for car_index in 3:
		var car := Node3D.new()
		car.position.x = -float(car_index) * 2.25
		_box(car, Vector3(2.18, 0.78, 1.12), Vector3.ZERO, body_color, 0.38, 0.28)
		_box(car, Vector3(2.12, 0.13, 1.135), Vector3(0, -0.22, 0), belt_color, 0.42, 0.24)
		_box(car, Vector3(0.30, 0.34, 1.15), Vector3(0.68, 0.08, 0), glass.albedo_color, 0.2, 0.15)
		for window_index in 3:
			_box_material(car, Vector3(0.42, 0.30, 1.145), Vector3(-0.40 + float(window_index) * 0.48, 0.10, 0), glass)
		for wheel_x in [-0.68, 0.68]:
			for side in [-0.58, 0.58]:
				var wheel := MeshInstance3D.new()
				var cylinder := CylinderMesh.new()
				cylinder.top_radius = 0.16
				cylinder.bottom_radius = 0.16
				cylinder.height = 0.10
				wheel.mesh = cylinder
				wheel.position = Vector3(wheel_x, -0.43, side)
				wheel.rotation.x = PI / 2.0
				wheel.material_override = _material(Color(0.035, 0.04, 0.045), 0.55, 0.48)
				car.add_child(wheel)
		metro.add_child(car)
	parent.add_child(metro)

func _choose_next_rail_key(current_key: String, previous_key: String, train_index: int) -> String:
	return RailOperations.choose_next_key(rail_network, current_key, previous_key, train_index, rail_switch_routes)

func _update_trains(delta: float) -> void:
	# Reserve occupied track blocks and identify station cells before moving any consist.
	const TRAIN_SAFE_GAP := 44.0
	var train_states: Array = []
	for train_index in trains.size():
		var state_train := trains[train_index]
		train_states.append({
			"id": str(train_index),
			"rail_key": str(state_train.get_meta("rail_key", "")),
			"next_rail_key": str(state_train.get_meta("next_rail_key", ""))
		})
	var block_occupancy := RailOperations.build_block_occupancy(train_states)
	for signal_key in rail_signal_materials.keys():
		_set_rail_signal_aspect(str(signal_key), "red")
	var station_keys: Dictionary = {}
	if is_instance_valid(city_items):
		for city_item in city_items.get_children():
			if city_item.name == "Station":
				station_keys[_cell_key(city_item.position)] = true
	for index in trains.size():
		var train := trains[index]
		var keys: Array = rail_network.keys()
		if keys.is_empty():
			train.visible = false
			continue
		train.visible = true
		var current_key := str(train.get_meta("rail_key", ""))
		if not rail_network.has(current_key):
			# Spawn each of the three consists at a separate point on the starter rail.
			var spawn_z := -140.0 + float(index) * 120.0
			var preferred_key := _cell_key(Vector3(12.0, 0.0, spawn_z))
			keys.sort()
			current_key = preferred_key if rail_network.has(preferred_key) else str(keys[mini(index * 5, keys.size() - 1)])
			train.set_meta("rail_key", current_key)
			train.set_meta("next_rail_key", _choose_next_rail_key(current_key, "", index))
			train.set_meta("rail_progress", 0.0)
		var next_key := str(train.get_meta("next_rail_key", current_key))
		if not rail_network.has(next_key):
			next_key = _choose_next_rail_key(current_key, "", index)
		var progress := float(train.get_meta("rail_progress", 0.0))
		var station_stop_key := str(train.get_meta("station_stop_key", ""))
		var station_dwell := float(train.get_meta("station_dwell_remaining", 0.0))
		if station_keys.has(current_key):
			if station_stop_key != current_key:
				station_stop_key = current_key
				station_dwell = RailOperations.start_station_dwell(5.0)
				# Each arrival exchanges passengers once. Demand scales modestly with
				# city population; onboard capacity and fares are enforced centrally.
				var waiting := maxi(0, int(rail_station_waiting.get(current_key, 0)))
				var onboard := maxi(0, int(train.get_meta("passengers_onboard", 0)))
				var demand := clampi(int(population / 20), 3, 12)
				var alight_count := int(round(float(onboard) * 0.25))
				var exchange := RailPassengers.process_station_visit(waiting, onboard, 180, demand, alight_count, 2)
				rail_station_waiting[current_key] = int(exchange.waiting)
				train.set_meta("passengers_onboard", int(exchange.onboard))
				train.set_meta("last_boarded", int(exchange.boarded))
				train.set_meta("last_alighted", int(exchange.alighted))
				rail_fare_revenue += int(exchange.fare_revenue)
			station_dwell = RailOperations.station_dwell_remaining(station_dwell, delta)
		else:
			station_stop_key = ""
			station_dwell = 0.0
		train.set_meta("station_stop_key", station_stop_key)
		train.set_meta("station_dwell_remaining", station_dwell)
		var a: Vector3 = rail_network[current_key]
		var b: Vector3 = rail_network[next_key] if rail_network.has(next_key) else a
		var direction := (b - a).normalized()
		var speed: float = [10.0, 8.0, 15.0][index]
		var signal_aspect := RailOperations.signal_state(current_key, next_key, str(index), block_occupancy)
		train.set_meta("signal_state", signal_aspect)
		_set_rail_signal_aspect(current_key, signal_aspect)
		var dispatch_wait := RailTimetable.tick_wait(float(train.get_meta("dispatch_wait_remaining", 0.0)), delta)
		train.set_meta("dispatch_wait_remaining", dispatch_wait)
		var dispatch_allowed := RailTimetable.can_depart(dispatch_wait, current_key, next_key, str(index), block_occupancy)
		train.set_meta("dispatch_state", "ready" if dispatch_allowed else "held")
		if signal_aspect == "red" or station_dwell > 0.0 or not dispatch_allowed:
			speed = 0.0
		var candidate := a.lerp(b, minf(1.0, (progress + delta * speed) / GRID))
		for other_index in trains.size():
			if other_index == index:
				continue
			var other := trains[other_index]
			if is_instance_valid(other) and candidate.distance_to(other.position) < TRAIN_SAFE_GAP:
				speed = 0.0
				break
		progress += delta * speed
		while progress >= GRID:
			progress -= GRID
			var old_key := current_key
			current_key = next_key
			next_key = _choose_next_rail_key(current_key, old_key, index)
			train.set_meta("rail_key", current_key)
			train.set_meta("next_rail_key", next_key)
		train.set_meta("rail_progress", progress)
		a = rail_network[current_key]
		b = rail_network[next_key] if rail_network.has(next_key) else a
		direction = (b - a).normalized()
		train.position = a.lerp(b, progress / GRID)
		# Correct the linear segment interpolation back onto the exact same
		# continuous grade curve used by the rail geometry.
		train.position.y = _terrain_height(train.position.x, train.position.z) + 0.415 + _starter_rail_overpass_lift(train.position)
		if direction.length_squared() > 0.0:
			# Keep the consist upright. Pitching a 100 m consist as one rigid body
			# made its tail swing tens of metres above/below the rails on mountain grades.
			var train_yaw := atan2(-direction.z, direction.x)
			train.basis = Basis(Vector3.UP, train_yaw)
		# A complete consist vanishes inside the mountain bore and reappears at its exit.
		var tunnel_min_z := 116.0
		var tunnel_max_z := 180.0
		train.visible = not (train.position.z >= tunnel_min_z and train.position.z <= tunnel_max_z)
		train.set_meta("on_rail_height", train.position.y)

func _update_traffic(delta: float) -> void:
	# Traffic rules: stay on lane centre-lines, keep braking distance, and yield
	# whenever the predicted next position would enter another vehicle's space.
	for index in traffic.size():
		var vehicle := traffic[index]
		var current_key := str(vehicle.get_meta("road_key", ""))
		if road_network.is_empty():
			vehicle.visible = false
			continue
		if not road_network.has(current_key):
			var nearest_key := ""
			var nearest_distance := INF
			for candidate_variant in road_network.keys():
				var candidate := str(candidate_variant)
				var candidate_distance := vehicle.position.distance_squared_to(road_network[candidate])
				if candidate_distance < nearest_distance or (is_equal_approx(candidate_distance, nearest_distance) and candidate < nearest_key):
					nearest_distance = candidate_distance
					nearest_key = candidate
			current_key = nearest_key
			vehicle.set_meta("road_key", current_key)
			vehicle.set_meta("road_progress", 0.0)
			vehicle.set_meta("previous_road_key", "")
		var destination_key := str(vehicle.get_meta("destination_road_key", ""))
		if bool(vehicle.get_meta("public_bus", false)) and not bus_routes.is_empty() and bool(bus_routes[0].get("active", false)):
			var stop_count := (bus_routes[0].get("road_keys", []) as Array).size()
			var stop_index := clampi(int(bus_routes[0].get("current_stop", 0)), 0, maxi(0, stop_count - 1))
			if stop_count > 0:
				destination_key = str(bus_routes[0]["road_keys"][stop_index])
				vehicle.set_meta("destination_road_key", destination_key)
			vehicle.set_meta("bus_route_active", stop_count > 0)
		else:
			vehicle.set_meta("bus_route_active", false)
		var route_revision := int(vehicle.get_meta("route_revision", -1))
		if route_revision != road_network_revision or not road_network.has(destination_key):
			if destination_key == "" or not road_network.has(destination_key) or RoadRouter.find_path(road_network, current_key, destination_key).is_empty():
				var cycle := int(vehicle.get_meta("route_cycle", 0))
				destination_key = _choose_traffic_destination(current_key, index, cycle)
				vehicle.set_meta("destination_road_key", destination_key)
			vehicle.set_meta("route_revision", road_network_revision)
		var previous_key := str(vehicle.get_meta("previous_road_key", ""))
		var next_key := str(vehicle.get_meta("next_road_key", current_key))
		if not road_network.has(next_key) or next_key == current_key or (route_revision != road_network_revision):
			next_key = _choose_next_road_key(current_key, previous_key, index, destination_key)
			vehicle.set_meta("next_road_key", next_key)
		# If a route became disconnected after construction/load, select a new
		# reachable destination instead of leaving a vehicle stationary forever.
		if next_key == current_key and not bool(vehicle.get_meta("public_bus", false)):
			destination_key = _choose_traffic_destination(current_key, index, int(vehicle.get_meta("route_cycle", 0)) + 1)
			vehicle.set_meta("destination_road_key", destination_key)
			next_key = _choose_next_road_key(current_key, previous_key, index, destination_key)
			vehicle.set_meta("next_road_key", next_key)
		vehicle.visible = true
		var from_point: Vector3 = road_network[current_key]
		var to_point: Vector3 = road_network[next_key] if road_network.has(next_key) else from_point
		var direction := (to_point - from_point).normalized()
		var lane_offset := 0.92 if index % 2 == 0 else -0.92
		var lane_vector := Vector3(-direction.z, 0.0, direction.x) * lane_offset
		var speed := 5.0 + float(index % 3) * 0.8
		if bool(vehicle.get_meta("public_bus", false)) and not bool(vehicle.get_meta("bus_route_active", false)):
			speed = 0.0
		if bool(vehicle.get_meta("public_bus", false)):
			var dwell_remaining := float(vehicle.get_meta("bus_dwell_remaining", 0.0))
			if dwell_remaining > 0.0:
				vehicle.set_meta("bus_dwell_remaining", maxf(0.0, dwell_remaining - delta))
				speed = 0.0
		var progress := float(vehicle.get_meta("road_progress", 0.0))
		var proposed_progress := minf(GRID, progress + delta * speed)
		var proposed_position := from_point.lerp(to_point, proposed_progress / GRID) + lane_vector
		# Heavy trucks need a longer headway than passenger cars.
		var safe_gap := 9.5 if index < 8 else 6.0
		for other_index in traffic.size():
			if other_index == index:
				continue
			var other := traffic[other_index]
			if not is_instance_valid(other):
				continue
			var separation := other.position - vehicle.position
			var forward_gap := separation.dot(direction)
			var lateral_axis := Vector3(-direction.z, 0.0, direction.x)
			var lateral_gap := absf(separation.dot(lateral_axis))
			var other_current := str(other.get_meta("road_key", ""))
			var other_next := str(other.get_meta("next_road_key", ""))
			var other_direction := Vector3.ZERO
			if road_network.has(other_current) and road_network.has(other_next):
				var other_from: Vector3 = road_network[other_current]
				var other_to: Vector3 = road_network[other_next]
				other_direction = (other_to - other_from).normalized()
			var same_flow := direction.dot(other_direction) > 0.72			# Opposing lanes must not brake one another: only apply headway to
			# vehicles travelling in the same direction and occupying the same lane.
			if same_flow and forward_gap > 0.0 and forward_gap < safe_gap and lateral_gap < 1.45:
				speed = 0.0
				break
			# Only yield when both vehicles are competing for the same junction
			# node or attempting to swap the same two nodes. A global distance check
			# deadlocked perpendicular traffic on the main avenue.
			var other_current_key := str(other.get_meta("road_key", ""))
			var other_next_key := str(other.get_meta("next_road_key", ""))
			var shares_conflict_node := next_key == other_current_key or next_key == other_next_key or current_key == other_next_key
			if shares_conflict_node:
				var other_distance := proposed_position.distance_to(other.position)
				var collision_gap := 8.5 if index < 8 or other_index < 8 else 5.0
				if other_distance < collision_gap:
					speed = 0.0
					break
		progress += delta * speed
		while progress >= GRID:
			progress -= GRID
			var old_key := current_key
			current_key = next_key
			if current_key == destination_key:
				if bool(vehicle.get_meta("public_bus", false)) and not bus_routes.is_empty() and bool(bus_routes[0].get("active", false)):
					var route: Dictionary = bus_routes[0]
					var onboard := int(route.get("passengers", 0))
					var waiting := mini(12, maxi(0, int(population / maxi(1, (route.get("stop_keys", []) as Array).size() * 25))))
					var service: Dictionary = BusTransit.serve_stop(route, waiting, int(onboard / 3))
					route = service["route"]
					bus_fare_revenue += int(service["revenue"])
					money += int(service["revenue"])
					vehicle.set_meta("bus_passengers", int(service["passengers"]))
					route = BusTransit.advance_stop(route)
					bus_routes[0] = route
					destination_key = str(route["road_keys"][int(route["current_stop"])])
					vehicle.set_meta("destination_road_key", destination_key)
					vehicle.set_meta("bus_dwell_remaining", 3.0)
				else:
					var next_cycle := int(vehicle.get_meta("route_cycle", 0)) + 1
					vehicle.set_meta("route_cycle", next_cycle)
					destination_key = _choose_traffic_destination(current_key, index, next_cycle)
					vehicle.set_meta("destination_road_key", destination_key)
				route_revision = road_network_revision
				vehicle.set_meta("route_revision", route_revision)
			next_key = _choose_next_road_key(current_key, old_key, index, destination_key)
			vehicle.set_meta("previous_road_key", old_key)
			vehicle.set_meta("road_key", current_key)
			vehicle.set_meta("next_road_key", next_key)
			if index == 2 and current_key == str(vehicle.get_meta("home_road_key", "")) and old_key != current_key:
				freight_deliveries += 1
				if _mission_kind() == "freight_delivery":
					_show_tigress_mission()
		vehicle.set_meta("road_progress", progress)
		from_point = road_network[current_key]
		to_point = road_network[next_key] if road_network.has(next_key) else from_point
		direction = (to_point - from_point).normalized()
		lane_offset = 0.92 if index % 2 == 0 else -0.92
		lane_vector = Vector3(-direction.z, 0.0, direction.x) * lane_offset
		vehicle.position = from_point.lerp(to_point, progress / GRID) + lane_vector
		# Sample terrain beneath front and rear axles independently. This prevents
		# the nose or tail from cutting into a steep slope and avoids floating bodies.
		var horizontal_forward := Vector3(direction.x, 0.0, direction.z).normalized()
		var axle_half_span := 1.45 if index >= 8 else 0.95
		var front_xz := vehicle.position + horizontal_forward * axle_half_span
		var rear_xz := vehicle.position - horizontal_forward * axle_half_span
		var front_ground := _terrain_height(front_xz.x, front_xz.z)
		var rear_ground := _terrain_height(rear_xz.x, rear_xz.z)
		vehicle.position.y = (front_ground + rear_ground) * 0.5 + 0.12
		if direction.length_squared() > 0.0:
			var vehicle_yaw := atan2(-direction.z, direction.x)
			var vehicle_pitch := atan2(front_ground - rear_ground, axle_half_span * 2.0)
			vehicle.basis = Basis(Vector3.UP, vehicle_yaw) * Basis(Vector3(0, 0, 1), vehicle_pitch)

func _ocean_swell_height(world_xz: Vector2, wave_time: float) -> float:
	# Must remain numerically identical to ocean_swell() in canal_water.gdshader.
	var phase_a := world_xz.dot(Vector2(0.86, 0.50).normalized()) * 0.027 - wave_time * 0.82
	var phase_b := world_xz.dot(Vector2(-0.31, 0.95).normalized()) * 0.043 + wave_time * 0.59
	var phase_c := world_xz.dot(Vector2(0.98, -0.19).normalized()) * 0.061 - wave_time * 1.07
	var phase_d := world_xz.dot(Vector2(0.42, -0.91).normalized()) * 0.092 + wave_time * 0.73
	var phase_e := world_xz.dot(Vector2(-0.77, -0.64).normalized()) * 0.135 - wave_time * 1.21
	return sin(phase_a) * 0.43 + sin(phase_b) * 0.27 + sin(phase_c) * 0.15 + sin(phase_d) * 0.10 + sin(phase_e) * 0.05


func _waterborne_pose(world_position: Vector3, hull_length: float, hull_beam: float, heading_yaw: float, wave_time: float) -> Dictionary:
	# Deterministic pose calculation is shared by runtime buoyancy and the regression audit.
	const WAVE_HEIGHT := 1.65
	var forward := Vector2(cos(heading_yaw), -sin(heading_yaw))
	var starboard := Vector2(sin(heading_yaw), cos(heading_yaw))
	var center := Vector2(world_position.x, world_position.z)
	var half_length := hull_length * 0.5
	var half_beam := hull_beam * 0.5
	var center_wave := _ocean_swell_height(center, wave_time)
	var bow_wave := _ocean_swell_height(center + forward * half_length, wave_time)
	var stern_wave := _ocean_swell_height(center - forward * half_length, wave_time)
	var starboard_wave := _ocean_swell_height(center + starboard * half_beam, wave_time)
	var port_wave := _ocean_swell_height(center - starboard * half_beam, wave_time)
	return {
		"heave": center_wave * WAVE_HEIGHT,
		"pitch": atan2(bow_wave - stern_wave, hull_length),
		"roll": -atan2(starboard_wave - port_wave, hull_beam)
	}


func _apply_waterborne_motion(vessel: Node3D, base_height: float, hull_length: float, hull_beam: float, heading_yaw: float) -> void:
	# Sample the same traveling sea at bow, stern, port and starboard.
	const WAVE_SPEED := 0.62
	var pose := _waterborne_pose(vessel.position, hull_length, hull_beam, heading_yaw, Time.get_ticks_msec() * 0.001 * WAVE_SPEED)
	vessel.position.y = base_height + float(pose.heave)
	vessel.basis = Basis(Vector3.UP, heading_yaw) * Basis(Vector3(0.0, 0.0, 1.0), float(pose.pitch)) * Basis(Vector3(1.0, 0.0, 0.0), float(pose.roll))


func _process(delta: float) -> void:
	_update_traffic(delta)
	_update_trains(delta)
	_animate_city(delta)
	for index in ships.size():
		var ship := ships[index]
		if is_instance_valid(ship):
			var base_height := float(ship.get_meta("water_base_y", 0.16))
			var hull_length := float(ship.get_meta("water_hull_length", 10.0))
			var hull_beam := float(ship.get_meta("water_hull_beam", 3.0))
			var heading_yaw := ship.rotation.y
			if ship.has_meta("navigation_vessel_id") and ship_navigation != null:
				var vessel_id := str(ship.get_meta("navigation_vessel_id"))
				var movement := ship_navigation.advance_vessel(vessel_id, delta, 3.2)
				if bool(movement.get("ok", false)):
					var vessel_position: Vector3 = movement.get("position", ship.position)
					ship.position.x = vessel_position.x
					ship.position.z = vessel_position.z
					var heading: Vector3 = movement.get("direction", Vector3.ZERO)
					if heading.length_squared() > 0.001:
						heading_yaw = atan2(-heading.z, heading.x)
					if int(movement.get("state", -1)) == ShipNavigation.VesselState.BERTHED and not bool(ship.get_meta("return_dispatched", false)):
						ship_navigation.load_berth_cargo(vessel_id, 60)
						ship_navigation.dispatch_return(vessel_id)
						ship.set_meta("return_dispatched", true)
					_apply_waterborne_motion(ship, base_height, hull_length, hull_beam, heading_yaw)
			elif ship.has_meta("canal_boat") and bool(ship.get_meta("canal_boat")):
				ship.position.x = -43.0 + fposmod(float(ship.get_meta("canal_distance", 0.0)) + delta * 3.2, 86.0)
				ship.set_meta("canal_distance", float(ship.get_meta("canal_distance", 0.0)) + delta * 3.2)
				_apply_waterborne_motion(ship, base_height, hull_length, hull_beam, 0.0)
			elif ship.has_meta("ocean_ship") and bool(ship.get_meta("ocean_ship")):
				ship.position.x = -270.0 + fposmod(float(ship.position.x) + 270.0 + delta * (4.5 + float(index)), 540.0)
				heading_yaw = 0.0
				_apply_waterborne_motion(ship, base_height, hull_length, hull_beam, heading_yaw)
			else:
				_apply_waterborne_motion(ship, base_height, hull_length, hull_beam, heading_yaw)
	autosave_elapsed += delta
	economy_elapsed += delta
	day_clock = fposmod(day_clock + delta / 900.0, 1.0)
	if autosave_elapsed >= 60.0:
		autosave_elapsed = 0.0
		_save_city(false)
	if economy_elapsed >= 60.0:
		economy_elapsed = 0.0
		var residents := _count_kind("residential")
		var shops := _count_kind("commercial")
		var factories := _count_kind("industrial")
		_update_city_services()
		_simulate_population_growth()
		_update_city_services()
		# Household tax revenue follows citizens who can actually find work.
		# Commercial and industrial buildings also contribute business taxes.
		var tax_multiplier := 0.35 + float(city_happiness) / 100.0 * 0.65
		var tax_policy_multiplier := float(tax_rate_percent) / 10.0
		income_per_minute = int((_district_tax_base("commercial") + _district_tax_base("industrial") + employed_citizens * 25) * tax_multiplier * tax_policy_multiplier)
		var road_cost := _count_kind("road") * 4 + _count_kind("road_2lane") * 6 + _count_kind("road_4lane") * 10 + _count_kind("dirt_road") * 2
		var transit_cost := _count_kind("rail") * 8 + _count_kind("station") * 35 + _count_kind("bus_stop") * 12 + (BusTransit.operating_cost(bus_routes[0], 1) if not bus_routes.is_empty() else 0)
		# _count_kind() already includes upgraded equivalents (hospital, campus,
		# wind turbine, water tower and sewage plant), so count each service once.
		var utility_cost := _count_kind("power") * 55 + _count_kind("water") * 38 + _count_kind("waste") * 42 + _count_kind("sewer") * 3 + _count_kind("water_pipe") * 2
		var public_service_cost := _count_kind("clinic") * 28 + _count_kind("school") * 24 + _count_kind("police") * 30 + _count_kind("fire_station") * 32
		expenses_per_minute = road_cost + transit_cost + utility_cost + public_service_cost
		money += income_per_minute - expenses_per_minute
		_refresh_stats()
	_update_daylight()

func _update_daylight() -> void:
	var sun_height := sin(day_clock * TAU)
	var night_amount := 1.0 - smoothstep(-0.12, 0.18, sun_height)
	sun.light_energy = 0.25 + maxf(0.0, sun_height) * 0.75
	sun.rotation_degrees = Vector3(-20.0 - sun_height * 55.0, -32, 0)
	for street_light in street_lights:
		if is_instance_valid(street_light):
			street_light.light_energy = night_amount * 1.15
			street_light.visible = night_amount > 0.04

func _count_kind(kind: String) -> int:
	var accepted: Array[String] = [kind]
	match kind:
		"clinic": accepted.append("hospital")
		"school": accepted.append("school_campus")
		"power": accepted.append("wind_turbine")
		"water": accepted.append("water_tower")
		"waste": accepted.append("sewage_plant")
		"industrial":
			accepted.append_array(["industrial_food", "industrial_brick", "industrial_modern", "industrial_steel", "industrial_warehouse", "industrial_depot", "industrial_workshop"])
	var count := 0
	for entry in placed_items:
		if str(entry.kind) in accepted:
			count += 1
	return count

func _update_city_services() -> void:
	var homes := _count_kind("residential")
	var population_capacity := _district_capacity("residential")
	if homes == 0:
		population = 0
	else:
		population = clampi(population, 0, population_capacity)
	var people := population
	# Model a realistic working-age share: children and non-working residents
	# are not incorrectly counted as unemployed job seekers.
	var workforce := int(ceil(float(people) * 0.58))
	jobs_available = _district_capacity("commercial") * 1 + _district_capacity("industrial") * 1
	employed_citizens = mini(workforce, jobs_available)
	unemployed_citizens = maxi(0, workforce - employed_citizens)
	employment_coverage = 100 if workforce == 0 else mini(100, int(float(employed_citizens) / float(workforce) * 100.0))
	var power_capacity := _count_kind("power") * 120
	var connected_power_homes := _count_connected_homes("power_line", "power")
	var water_capacity := _count_kind("water") * 120
	var connected_water_homes := _count_connected_homes("water_pipe", "water")
	var connected_sewer_homes := _count_connected_homes("sewer", "waste")
	var water_network_score := 100 if homes == 0 else mini(100, int(float(connected_water_homes) / float(homes) * 100.0))
	var sewer_network_score := 100 if homes == 0 else mini(100, int(float(connected_sewer_homes) / float(homes) * 100.0))
	var health_capacity := _count_kind("clinic") * 100 + _count_kind("hospital") * 260
	var health_network_score := _count_road_connected_homes(["clinic", "hospital"])
	var school_capacity := _count_kind("school") * 100
	var police_capacity := _count_kind("police") * 120
	var fire_capacity := _count_kind("fire_station") * 120
	var waste_capacity := _count_kind("waste") * 120
	var power_network_score := 100 if homes == 0 else mini(100, int(float(connected_power_homes) / float(homes) * 100.0))
	power_coverage = 100 if people == 0 else mini(100, mini(int(float(power_capacity) / float(people) * 100.0), power_network_score))
	water_coverage = 100 if people == 0 else mini(100, mini(int(float(water_capacity) / float(people) * 100.0), water_network_score))
	sewer_coverage = sewer_network_score
	transit_coverage = _count_transit_connected_homes() if homes > 0 else 100
	var scores: Array[int] = [power_coverage, water_coverage, sewer_network_score]
	if people > 0:
		scores.append(employment_coverage)
		scores.append(transit_coverage)
		scores.append(mini(100, mini(int(float(health_capacity) / float(people) * 100.0), health_network_score)))
		scores.append(mini(100, int(float(school_capacity) / float(people) * 100.0)))
		scores.append(mini(100, int(float(police_capacity) / float(people) * 100.0)))
		scores.append(mini(100, int(float(fire_capacity) / float(people) * 100.0)))
		scores.append(mini(100, int(float(waste_capacity) / float(people) * 100.0)))
	var total_score := 0
	for score in scores:
		total_score += score
	var base_happiness := int(float(total_score) / float(scores.size()))
	# SimCity-style tax pressure: higher rates increase revenue but reduce resident satisfaction.
	var tax_pressure := maxi(0, tax_rate_percent - 10) * 2
	var low_tax_bonus := maxi(0, 10 - tax_rate_percent)
	city_happiness = clampi(base_happiness - tax_pressure + low_tax_bonus, 0, 100)

func _district_capacity(kind: String) -> int:
	var total := 0
	for entry in placed_items:
		var entry_kind := str(entry.get("kind", ""))
		var matches_kind := entry_kind == kind or (kind == "industrial" and entry_kind.begins_with("industrial_"))
		if not matches_kind:
			continue
		var level := clampi(int(entry.get("level", 1)), 1, 3)
		match kind:
			"residential":
				total += [12, 24, 40][level - 1]
			"commercial":
				total += [8, 18, 32][level - 1]
			"industrial":
				total += [18, 30, 48][level - 1]
	return total


func _district_tax_base(kind: String) -> int:
	var total := 0
	for entry in placed_items:
		var entry_kind := str(entry.get("kind", ""))
		var matches_kind := entry_kind == kind or (kind == "industrial" and entry_kind.begins_with("industrial_"))
		if not matches_kind:
			continue
		var level := clampi(int(entry.get("level", 1)), 1, 3)
		var base := 90 if kind == "commercial" else 130
		total += base * [1, 2, 3][level - 1]
	return total


func _land_value_at(point: Vector3) -> int:
	var score := 35
	var nearest_road := 999.0
	for road_point in road_network.values():
		nearest_road = minf(nearest_road, Vector2(point.x, point.z).distance_to(Vector2(road_point.x, road_point.z)))
	if nearest_road <= GRID * 2.0:
		score += 18
	elif nearest_road <= GRID * 4.0:
		score += 8
	var service_score := int((power_coverage + water_coverage + sewer_coverage + transit_coverage + city_happiness) / 25)
	score += service_score
	var nearest_park := 999.0
	for item in placed_items:
		if str(item.get("kind", "")) == "park":
			nearest_park = minf(nearest_park, Vector2(point.x, point.z).distance_to(Vector2(float(item.x), float(item.z))))
	if nearest_park <= 16.0:
		score += 10
	var industry_distance := 999.0
	for item in placed_items:
		if str(item.get("kind", "")).begins_with("industrial"):
			industry_distance = minf(industry_distance, Vector2(point.x, point.z).distance_to(Vector2(float(item.x), float(item.z))))
	if industry_distance <= 12.0:
		score -= 12
	return clampi(score, 0, 100)


func _city_demand(kind: String) -> int:
	var homes := _count_kind("residential")
	var shops := _count_kind("commercial")
	var factories := _count_kind("industrial")
	match kind:
		"residential":
			return clampi(52 + int((employment_coverage - 50) * 0.45) + int((city_happiness - 50) * 0.40) - homes * 3, 0, 100)
		"commercial":
			return clampi(45 + int(float(population) / 5.0) - shops * 7 + int((employment_coverage - 50) * 0.25), 0, 100)
		"industrial":
			return clampi(40 + int(float(unemployed_citizens) / 3.0) - factories * 6 + int((100 - transit_coverage) * 0.12), 0, 100)
	return 0


func _select_city_item(point: Vector3) -> void:
	var best_index := -1
	var best_distance := 5.8
	for index in placed_items.size():
		var entry: Dictionary = placed_items[index]
		var distance := Vector2(point.x, point.z).distance_to(Vector2(float(entry.get("x", 0.0)), float(entry.get("z", 0.0))))
		if distance < best_distance:
			best_distance = distance
			best_index = index
	if best_index < 0:
		selected_item_index = -1
		_update_selected_building_panel()
		_set_status("Tap a building to inspect its level, operation area and upgrade options.")
		return
	selected_item_index = best_index
	_update_selected_building_panel()
	_show_selected_operation_area()
	var item: Dictionary = placed_items[selected_item_index]
	_set_status("Selected %s • Level %d • Land value %d/100" % [str(item.kind).capitalize(), int(item.get("level", 1)), _land_value_at(Vector3(float(item.x), 0, float(item.z)))])
	_play_ui_sound()


func _update_selected_building_panel() -> void:
	var valid := selected_item_index >= 0 and selected_item_index < placed_items.size()
	if not is_instance_valid(selected_item_panel):
		return
	if not valid:
		selected_item_panel.text = "No building selected"
		if is_instance_valid(selected_upgrade_button):
			selected_upgrade_button.disabled = true
		var move_button := find_child("MoveSelectedBuilding", true, false) as Button
		if is_instance_valid(move_button):
			move_button.disabled = true
		var demolish := find_child("DemolishSelectedBuilding", true, false) as Button
		if is_instance_valid(demolish):
			demolish.disabled = true
		return
	var item: Dictionary = placed_items[selected_item_index]
	var kind := str(item.get("kind", "building"))
	var level := clampi(int(item.get("level", 1)), 1, 3)
	var point := Vector3(float(item.get("x", 0.0)), 0.0, float(item.get("z", 0.0)))
	var output := 0
	if kind == "residential":
		output = [12, 24, 40][level - 1]
	elif kind == "commercial":
		output = [8, 18, 32][level - 1]
	elif kind == "industrial" or kind.begins_with("industrial_"):
		output = [18, 30, 48][level - 1]
	var output_label := "Capacity/jobs: %d" % output if output > 0 else "Public service / infrastructure"
	selected_item_panel.text = "%s • LEVEL %d/3\n%s\nLand value: %d/100 • Operation area: 8m plot" % [kind.replace("_", " ").to_upper(), level, output_label, _land_value_at(point)]
	if is_instance_valid(selected_upgrade_button):
		selected_upgrade_button.disabled = level >= 3 or (not creative_mode and money < _upgrade_cost(item))
	var move_button := find_child("MoveSelectedBuilding", true, false) as Button
	if is_instance_valid(move_button):
		move_button.disabled = not _is_building_kind(kind)
	var demolish_button := find_child("DemolishSelectedBuilding", true, false) as Button
	if is_instance_valid(demolish_button):
		demolish_button.disabled = false


func _begin_move_selected_building() -> void:
	if selected_item_index < 0 or selected_item_index >= placed_items.size():
		return
	var item: Dictionary = placed_items[selected_item_index]
	if not _is_building_kind(str(item.get("kind", ""))):
		_set_status("Only buildings can be moved. Roads and network infrastructure must be rebuilt.")
		return
	move_selected_mode = true
	placement_armed = false
	current_mode = "select"
	if is_instance_valid(mode_label):
		mode_label.text = "MODE: MOVE BUILDING • TAP DESTINATION"
	_set_status("Choose an empty owned plot. The building is kept safe until the destination is valid.")


func _relocate_selected_building(raw_point: Vector3) -> void:
	move_selected_mode = false
	if selected_item_index < 0 or selected_item_index >= placed_items.size():
		_set_status("Select a building before moving it.")
		return
	var destination := raw_point
	destination.x = snappedf(destination.x, GRID)
	destination.z = snappedf(destination.z, GRID)
	destination.y = _terrain_height(destination.x, destination.z)
	if absf(destination.x) > LAND_LIMIT - GRID or absf(destination.z) > LAND_LIMIT - GRID:
		_set_status("Destination is outside the city boundary.")
		return
	var old_item: Dictionary = placed_items[selected_item_index].duplicate(true)
	var old_point := Vector3(float(old_item.get("x", 0.0)), 0.0, float(old_item.get("z", 0.0)))
	if _cell_key(old_point) == _cell_key(destination):
		_set_status("The building is already at that location.")
		return
	if not creative_mode and not _is_plot_owned(destination):
		_set_status("Destination plot is locked. Complete a Tigress mission or buy the land first.")
		return
	if occupied.has(_cell_key(destination)):
		_set_status("Destination is occupied. Choose an empty plot.")
		return
	if _has_road_clearance(destination):
		_set_status("Destination is too close to a road. Choose a clear building plot.")
		return
	# Validate first, then move atomically while preserving type and upgrade level.
	placed_items.remove_at(selected_item_index)
	old_item["x"] = destination.x
	old_item["z"] = destination.z
	placed_items.append(old_item)
	selected_item_index = placed_items.size() - 1
	_rebuild_city()
	_show_selected_operation_area()
	_update_selected_building_panel()
	_refresh_stats()
	_save_city(false)
	_play_sound("build")
	_set_status("%s moved. Level %d and building data preserved." % [str(old_item.get("kind", "Building")).capitalize(), int(old_item.get("level", 1))])


func _upgrade_cost(item: Dictionary) -> int:
	var kind := str(item.get("kind", ""))
	return int(float(BUILD_COSTS.get(kind, 500)) * (0.8 + float(int(item.get("level", 1))) * 0.65))


func _upgrade_selected_building() -> void:
	if selected_item_index < 0 or selected_item_index >= placed_items.size():
		return
	var item: Dictionary = placed_items[selected_item_index]
	var level := clampi(int(item.get("level", 1)), 1, 3)
	if level >= 3:
		_set_status("This building has reached maximum level 3.")
		return
	var cost := _upgrade_cost(item)
	if not creative_mode and money < cost:
		_set_status("Not enough coins to upgrade. Required: %d" % cost)
		return
	if not creative_mode:
		money -= cost
	item["level"] = level + 1
	placed_items[selected_item_index] = item
	_rebuild_city()
	_show_selected_operation_area()
	_update_selected_building_panel()
	_refresh_stats()
	_save_city(false)
	_set_status("%s upgraded to LEVEL %d. Capacity, footprint and tax output increased." % [str(item.kind).capitalize(), level + 1])
	_play_sound("build")


func _demolish_selected_building() -> void:
	if selected_item_index < 0 or selected_item_index >= placed_items.size():
		return
	var item: Dictionary = placed_items[selected_item_index]
	var refund := int(float(BUILD_COSTS.get(str(item.kind), 0)) * 0.5 * float(int(item.get("level", 1))))
	money += refund
	placed_items.remove_at(selected_item_index)
	selected_item_index = -1
	_rebuild_city()
	_update_selected_building_panel()
	_refresh_stats()
	_save_city(false)
	_set_status("Building demolished • %d coins refunded." % refund)
	_play_sound("demolish")


func _show_selected_operation_area() -> void:
	if is_instance_valid(selected_area_marker):
		selected_area_marker.queue_free()
		selected_area_marker = null
	if selected_item_index < 0 or selected_item_index >= placed_items.size():
		return
	var item: Dictionary = placed_items[selected_item_index]
	selected_area_marker = MeshInstance3D.new()
	selected_area_marker.name = "SelectedBuildingOperationArea"
	var ring := TorusMesh.new()
	ring.inner_radius = 4.05
	ring.outer_radius = 4.22
	ring.rings = 4
	ring.ring_segments = 48
	selected_area_marker.mesh = ring
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.15, 0.95, 0.55, 0.92)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	selected_area_marker.material_override = material
	var x := float(item.get("x", 0.0))
	var z := float(item.get("z", 0.0))
	selected_area_marker.position = Vector3(x, _terrain_height(x, z) + 0.12, z)
	city_items.add_child(selected_area_marker)


func _simulate_population_growth() -> void:
	# Homes provide capacity; actual residents move in gradually instead of
	# appearing instantly when a building is placed.
	var capacity := _count_kind("residential") * 12
	if capacity <= 0:
		population = 0
		return
	if population >= capacity:
		return
	var happiness_factor := clampf(float(city_happiness - 25) / 75.0, 0.0, 1.0)
	var employment_factor := clampf(float(employment_coverage - 20) / 80.0, 0.0, 1.0)
	var demand := happiness_factor * employment_factor
	if demand >= 0.08:
		var available := capacity - population
		var new_residents := maxi(1, int(ceil(float(available) * 0.012 * demand)))
		population = mini(capacity, population + new_residents)
	elif city_happiness < 18 and population > 0:
		# Severe, sustained service failure causes a small population decline.
		population = maxi(0, population - maxi(1, int(ceil(float(population) * 0.003))))


func _count_road_connected_homes(facility_kinds: Array[String]) -> int:
	# Public health services reach homes only through the connected street network.
	var connected_roads: Dictionary = {}
	var frontier: Array[Vector2i] = []
	for item in placed_items:
		var kind := str(item.get("kind", ""))
		if not facility_kinds.has(kind):
			continue
		var cell := _grid_cell(float(item.get("x", 0.0)), float(item.get("z", 0.0)))
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var adjacent: Vector2i = cell + offset
			var key := str(adjacent.x) + ":" + str(adjacent.y)
			if road_network.has(key) and not connected_roads.has(adjacent):
				connected_roads[adjacent] = true
				frontier.append(adjacent)
	var head := 0
	while head < frontier.size():
		var cell: Vector2i = frontier[head]
		head += 1
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var next_cell: Vector2i = cell + offset
			var next_key := str(next_cell.x) + ":" + str(next_cell.y)
			if road_network.has(next_key) and not connected_roads.has(next_cell):
				connected_roads[next_cell] = true
				frontier.append(next_cell)
	var homes := 0
	var served := 0
	for item in placed_items:
		if str(item.get("kind", "")) != "residential":
			continue
		homes += 1
		var home := _grid_cell(float(item.get("x", 0.0)), float(item.get("z", 0.0)))
		for offset in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if connected_roads.has(home + offset):
				served += 1
				break
	return 100 if homes == 0 else mini(100, int(float(served) / float(homes) * 100.0))


func _count_transit_connected_homes() -> int:
	# A home is transit-served when its adjacent road belongs to a connected
	# road network that reaches at least one bus stop.
	var connected_roads: Dictionary = {}
	var frontier: Array[String] = []
	for item in placed_items:
		if str(item.get("kind", "")) != "bus_stop":
			continue
		var stop_cell := _grid_cell(float(item.get("x", 0.0)), float(item.get("z", 0.0)))
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var road_key := str(stop_cell.x + offset.x) + ":" + str(stop_cell.y + offset.y)
			if road_network.has(road_key) and not connected_roads.has(road_key):
				connected_roads[road_key] = true
				frontier.append(road_key)
	var head := 0
	while head < frontier.size():
		var key: String = frontier[head]
		head += 1
		var parts := key.split(":")
		if parts.size() != 2:
			continue
		var cell := Vector2i(int(parts[0]), int(parts[1]))
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var next_key := str(cell.x + offset.x) + ":" + str(cell.y + offset.y)
			if road_network.has(next_key) and not connected_roads.has(next_key):
				connected_roads[next_key] = true
				frontier.append(next_key)
	var homes := 0
	var served := 0
	for item in placed_items:
		if str(item.get("kind", "")) != "residential":
			continue
		homes += 1
		var home_cell := _grid_cell(float(item.get("x", 0.0)), float(item.get("z", 0.0)))
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var adjacent_key := str(home_cell.x + offset.x) + ":" + str(home_cell.y + offset.y)
			if connected_roads.has(adjacent_key):
				served += 1
				break
	return 100 if homes == 0 else mini(100, int(float(served) / float(homes) * 100.0))


func _configure_bus_route() -> void:
	var stop_keys: Array[String] = []
	var road_keys: Array[String] = []
	var stops: Array[Dictionary] = []
	for item in placed_items:
		if str(item.get("kind", "")) == "bus_stop":
			stops.append(item)
	stops.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return _cell_key(Vector3(float(a.get("x", 0.0)), 0.0, float(a.get("z", 0.0)))) < _cell_key(Vector3(float(b.get("x", 0.0)), 0.0, float(b.get("z", 0.0))))
	)
	for stop in stops:
		var point := Vector3(float(stop.get("x", 0.0)), 0.0, float(stop.get("z", 0.0)))
		var stop_key := _cell_key(point)
		var cell := _grid_cell(point.x, point.z)
		var candidates: Array[String] = []
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var key := str(cell.x + offset.x) + ":" + str(cell.y + offset.y)
			if road_network.has(key):
				candidates.append(key)
		candidates.sort()
		if not candidates.is_empty() and not stop_keys.has(stop_key) and not road_keys.has(candidates[0]):
			stop_keys.append(stop_key)
			road_keys.append(candidates[0])
	var route := BusTransit.create_route(1, stop_keys, road_keys)
	if route.is_empty() or not BusTransit.is_route_reachable(route, road_network):
		_set_status("Bus route needs at least two connected bus stops beside the same road network")
		return
	bus_routes = [route]
	for vehicle in traffic:
		if bool(vehicle.get_meta("public_bus", false)):
			vehicle.set_meta("destination_road_key", str(road_keys[0]))
			vehicle.set_meta("route_revision", -1)
			vehicle.set_meta("bus_route_active", true)
			vehicle.set_meta("bus_dwell_remaining", 2.0)
	_refresh_stats()
	_set_status("Bus Route 01 created • %d stops • capacity 40 • fare 3 coins" % road_keys.size())
	_save_city(false)

func _reverse_bus_route() -> void:
	if bus_routes.is_empty():
		_set_status("Create a bus route first")
		return
	bus_routes[0] = BusTransit.reverse_route(bus_routes[0])
	for vehicle in traffic:
		if bool(vehicle.get_meta("public_bus", false)):
			vehicle.set_meta("destination_road_key", str(bus_routes[0]["road_keys"][0]))
			vehicle.set_meta("route_revision", -1)
	_save_city(false)
	_set_status("Bus route direction reversed")

func _clear_bus_route() -> void:
	bus_routes.clear()
	for vehicle in traffic:
		if bool(vehicle.get_meta("public_bus", false)):
			vehicle.set_meta("bus_route_active", false)
			vehicle.set_meta("bus_passengers", 0)
	_save_city(false)
	_set_status("Bus service stopped")

func _refresh_catalog_unlocks() -> void:
	for node in get_tree().get_nodes_in_group("catalog_build_button"):
		if node is Button:
			var level := int(node.get_meta("catalog_level", 1))
			var locked := not creative_mode and player_level < level
			node.disabled = locked
			node.modulate = Color(0.48, 0.48, 0.48, 0.72) if locked else Color.WHITE

func _refresh_stats() -> void:
	_refresh_catalog_unlocks()
	_update_city_services()
	_update_control_center_report()
	if is_instance_valid(tax_rate_label):
		var policy := "LOW" if tax_rate_percent <= 7 else ("HIGH" if tax_rate_percent >= 16 else "BALANCED")
		tax_rate_label.text = "%d%% • %s" % [tax_rate_percent, policy]
	var tax_slider := find_child("CityTaxRateSlider", true, false) as HSlider
	if is_instance_valid(tax_slider):
		tax_slider.set_value_no_signal(tax_rate_percent)
	if service_label:
		service_label.text = "POWER %d%% | WATER %d%% | SEWER %d%% | TRANSIT %d%% | HEALTH %d%% | SCHOOL %d%% | SAFETY %d%% | WASTE %d%% | HAPPINESS %d%%" % [power_coverage, water_coverage, sewer_coverage, transit_coverage, mini(100, int(float(_count_kind("clinic") * 100) / float(maxi(1, population)))), mini(100, int(float(_count_kind("school") * 100) / float(maxi(1, population)))), mini(100, int(float(_count_kind("police") * 120) / float(maxi(1, population)))), mini(100, int(float(_count_kind("waste") * 120) / float(maxi(1, population)))), city_happiness]
	if money_label:
		money_label.text = "  COINS: " + str(money) + "  |  TAX +%d/min  |  UPKEEP -%d/min" % [income_per_minute, expenses_per_minute]
	_update_reference_dashboard_metrics()
	if population_label:
		population_label.text = "  PEOPLE: %d | JOBS: %d/%d | JOBLESS: %d" % [population, employed_citizens, jobs_available, unemployed_citizens]
	var happiness_node := find_child("HappinessStatus", true, false)
	if happiness_node is Label:
		happiness_node.text = "HAPPINESS " + str(city_happiness) + "%"

func _save_city(show_message := true) -> void:
	var payload := {
		"version": SAVE_VERSION,
		"money": money,
		"population": population,
		"player_level": player_level,
		"player_xp": player_xp,
		"mission_index": mission_index,
		"campaign_complete": campaign_complete,
		"freight_deliveries": freight_deliveries,
		"creative_mode": creative_mode,
		"tax_rate_percent": tax_rate_percent,
		"day_clock": day_clock,
		"items": placed_items,
		"bus_routes": bus_routes,
		"bus_fare_revenue": bus_fare_revenue,
		"rail_station_waiting": rail_station_waiting,
		"rail_switch_routes": rail_switch_routes,
		"rail_fare_revenue": rail_fare_revenue,
		"ship_navigation": ship_navigation.save_state() if ship_navigation != null else {},
		"owned_plots": owned_plots.keys(),
		"saved_at": Time.get_datetime_string_from_system()
	}
	var result: Dictionary = CitySaveStore.write_atomic(payload, SAVE_PATH, SAVE_TMP_PATH, SAVE_BACKUP_PATH)
	if not bool(result.get("ok", false)):
		_play_sound("error")
		_set_status("Save failed: " + str(result.get("error", "unknown storage error")))
		return
	if show_message:
		_play_sound("save")
		_set_status("City saved successfully")

func _load_city() -> void:
	var result: Dictionary = CitySaveStore.read_best(SAVE_PATH, SAVE_BACKUP_PATH)
	if not bool(result.get("ok", false)):
		if not FileAccess.file_exists(SAVE_PATH) and not FileAccess.file_exists(SAVE_BACKUP_PATH):
			_set_status("Welcome Mayor! Build your first district.")
		else:
			_play_sound("error")
			_set_status("Save data and recovery backup are invalid")
		return
	var parsed: Dictionary = result.get("data", {})
	var recovered_backup := str(result.get("source", "")) == SAVE_BACKUP_PATH
	placed_items.clear()
	bus_routes.clear()
	for saved_route in parsed.get("bus_routes", []):
		if typeof(saved_route) == TYPE_DICTIONARY and saved_route.has("road_keys") and saved_route.has("stop_keys"):
			bus_routes.append(saved_route.duplicate(true))
	bus_fare_revenue = maxi(0, int(parsed.get("bus_fare_revenue", 0)))
	rail_station_waiting = parsed.get("rail_station_waiting", {}) if parsed.get("rail_station_waiting", {}) is Dictionary else {}
	rail_switch_routes = parsed.get("rail_switch_routes", {}) if parsed.get("rail_switch_routes", {}) is Dictionary else {}
	rail_fare_revenue = maxi(0, int(parsed.get("rail_fare_revenue", 0)))
	money = int(parsed.get("money", 25000))
	player_level = clampi(int(parsed.get("player_level", 1)), 1, MAX_LEVEL)
	player_xp = maxi(0, int(parsed.get("player_xp", 0)))
	mission_index = clampi(int(parsed.get("mission_index", 0)), 0, 49)
	campaign_complete = bool(parsed.get("campaign_complete", false))
	freight_deliveries = maxi(0, int(parsed.get("freight_deliveries", 0)))
	# Version 4 added creative_mode and day_clock; older saves keep current defaults.
	creative_mode = bool(parsed.get("creative_mode", creative_mode))
	tax_rate_percent = clampi(int(parsed.get("tax_rate_percent", 10)), 5, 20)
	day_clock = clampf(float(parsed.get("day_clock", day_clock)), 0.0, 1.0)
	var creative_button := find_child("CreativeBuildToggle", true, false) as Button
	if is_instance_valid(creative_button):
		creative_button.text = "FREE BUILD: ON" if creative_mode else "FREE BUILD: OFF"
	owned_plots.clear()
	for plot_key in parsed.get("owned_plots", []):
		var saved_parts := str(plot_key).split(":")
		if saved_parts.size() == 2:
			# Older saves used a 192 m land grid centered on the city.
			# Shift those plot indices into the expanded 400 m mountain land grid.
			var saved_x := int(saved_parts[0])
			var saved_z := int(saved_parts[1])
			if saved_x < 24 and saved_z < 24:
				saved_x += 13
				saved_z += 13
			owned_plots[str(saved_x) + ":" + str(saved_z)] = true
	var skipped_items := 0
	# Backward compatibility: protect previously built structures and roads from older saves.
	if owned_plots.is_empty():
		_initialize_starting_plots()
		for saved_item in parsed.items:
			if typeof(saved_item) == TYPE_DICTIONARY and saved_item.has("x") and saved_item.has("z"):
				owned_plots[_plot_key(Vector3(float(saved_item.x), 0.0, float(saved_item.z)))] = true
	_update_plot_overlay()
	for entry in parsed.items:
		if typeof(entry) == TYPE_DICTIONARY and entry.has("kind") and entry.has("x") and entry.has("z"):
			var kind := str(entry.kind)
			if BUILD_COSTS.has(kind):
				placed_items.append({"kind": kind, "x": float(entry.x), "z": float(entry.z), "level": clampi(int(entry.get("level", 1)), 1, 3)})
			else:
				skipped_items += 1
	_rebuild_city()
	var saved_ship_navigation: Variant = parsed.get("ship_navigation", {})
	if saved_ship_navigation is Dictionary and not saved_ship_navigation.is_empty():
		if not ship_navigation.load_state(saved_ship_navigation):
			push_warning("Saved vessel state was invalid; rebuilt navigation from current canals")
	population = clampi(int(parsed.get("population", _count_kind("residential") * 8)), 0, _count_kind("residential") * 12)
	_refresh_stats()
	if skipped_items > 0:
		push_warning("Save load skipped %d item(s) with unknown kind" % skipped_items)
		_set_status("City loaded (%d unknown item(s) skipped)" % skipped_items)
	else:
		_set_status("City recovered from backup" if recovered_backup else "City loaded")

func _mission_kind() -> String:
	return MISSION_KINDS[mission_index % MISSION_KINDS.size()] if not campaign_complete else ""


func _mission_target() -> int:
	return 2 + int(mission_index / 8)


func _mission_count() -> int:
	if campaign_complete:
		return 0
	if _mission_kind() == "freight_delivery":
		return freight_deliveries
	var total := 0
	for entry in placed_items:
		if str(entry.get("kind", "")) == _mission_kind():
			total += 1
	return total


func _mission_description() -> String:
	if campaign_complete:
		return "ALL 50 MISSIONS COMPLETE. TIGRESS congratulates you, City Champion!"
	if _mission_kind() == "freight_delivery":
		return "MISSION %02d / 50: TIGRESS asks you to complete %d full cargo-truck circuits through the city." % [mission_index + 1, _mission_target()]
	var kind := _mission_kind().replace("_", " ").to_upper()
	return "MISSION %02d / 50: TIGRESS asks you to build %d %s structures." % [mission_index + 1, _mission_target(), kind]


func _show_tigress_mission() -> void:
	if campaign_complete:
		if is_instance_valid(mission_label):
			mission_label.text = "TIGRESS - CAMPAIGN COMPLETE - ALL 50 MISSIONS"
		if is_instance_valid(mission_claim_button):
			mission_claim_button.disabled = true
		if is_instance_valid(level_label):
			level_label.text = "LEVEL %d / %d - COMPLETE" % [player_level, MAX_LEVEL]
		return
	var progress := mini(_mission_count(), _mission_target())
	_set_status("TIGRESS: " + _mission_description() + " Progress " + str(progress) + "/" + str(_mission_target()))
	if is_instance_valid(mission_label):
		mission_label.text = "TIGRESS\n" + _mission_description() + "\nProgress: %d / %d\nReward: %d coins + XP" % [progress, _mission_target(), 500 + mission_index * 75]
	if is_instance_valid(mission_claim_button):
		mission_claim_button.disabled = progress < _mission_target()


func _check_tigress_mission() -> void:
	_show_tigress_mission()


func _claim_tigress_mission() -> void:
	if _mission_count() < _mission_target():
		_show_tigress_mission()
		return
	var reward := 500 + mission_index * 75
	money += reward
	player_xp += 1000 + mission_index * 25
	while player_level < MAX_LEVEL and player_xp >= player_level * 30:
		player_xp -= player_level * 30
		player_level += 1
	if mission_index >= 49:
		campaign_complete = true
	else:
		mission_index += 1
	var unlocked_plot := _unlock_adjacent_plot()
	if is_instance_valid(level_label):
		level_label.text = "LEVEL %d / %d  •  XP %d" % [player_level, MAX_LEVEL, player_xp]
	_play_sound("save")
	_refresh_stats()
	_show_tigress_mission()
	_set_status("TIGRESS: Mission complete! +" + str(reward) + " coins. " + ("A new plot is unlocked. " if unlocked_plot else "") + "City level now controls building unlocks.")
	_save_city(false)


func _unlock_adjacent_plot() -> bool:
	var candidates: Array[String] = []
	for owned_key in owned_plots.keys():
		var parts := str(owned_key).split(":")
		if parts.size() != 2:
			continue
		var px := int(parts[0])
		var pz := int(parts[1])
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx: int = px + offset.x
			var nz: int = pz + offset.y
			var key := str(nx) + ":" + str(nz)
			if nx >= 0 and nz >= 0 and nx < int(LAND_LIMIT * 2.0 / PLOT_SIZE) and nz < int(LAND_LIMIT * 2.0 / PLOT_SIZE) and not owned_plots.has(key) and not candidates.has(key):
				candidates.append(key)
	candidates.sort()
	if candidates.is_empty():
		return false
	owned_plots[candidates[0]] = true
	_update_plot_overlay()
	return true


func _play_sound(kind: String) -> void:
	if is_instance_valid(audio_manager):
		audio_manager.play_sfx(kind)

func _set_status(message: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = message

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		_save_city(false)
