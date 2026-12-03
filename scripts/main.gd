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
const PBRMaterialLibrary = preload("res://scripts/pbr_material_library.gd")
const PortOperations = preload("res://scripts/port_operations.gd")
const WaterwayRouter = preload("res://scripts/waterway_router.gd")
const MilitaryCatalog = preload("res://scripts/military_catalog.gd")
const MilitaryForce = preload("res://scripts/military_force.gd")
const PLOT_SIZE := 8.0
const PLOT_PRICE := 3500

const BUILD_COSTS := {
	"residential": 1200, "commercial": 1800, "industrial": 2200,
	"road": 120, "park": 650, "tree": 180,
	"power": 4200, "water": 3200, "clinic": 3800,
	"school": 3400, "police": 3600, "waste": 2800,
	"road_2lane": 180, "road_4lane": 320, "dirt_road": 80, "tunnel": 2400,
	# Zero-cost canal pieces are still catalogued here so custom waterways
	# survive save/load and are reconstructed into the navigation graph.
	"canal": 0, "canal_x": 0, "canal_wide": 0, "canal_narrow": 0,
	"canal_x_wide": 0, "canal_x_narrow": 0,
	"canal_corner_ne": 0, "canal_corner_se": 0, "canal_corner_sw": 0, "canal_corner_nw": 0, "canal_junction_t": 0,
	"rail": 520, "drainage": 260, "harbor": 6500,
	"bridge": 900, "station": 4200, "skyscraper": 12000,
	"roundabout": 1400, "water_pipe": 220, "sewer": 240, "culvert": 480,
	"hospital": 6200, "school_campus": 5200, "fire_station": 4800, "water_tower": 3600,
	"sewage_plant": 5600, "wind_turbine": 5200, "container_crane": 4400,
	"port_authority": 6200, "container_terminal": 9800, "port_warehouse": 5200,
	"port_cold_storage": 7600, "ferry_terminal": 8400, "shipyard": 11500,
	"coast_guard": 6800, "tugboat_depot": 5400, "marina": 4600,
	"excavator": 2800, "bus_stop": 900, "park_fountain": 1800, "power_transformer": 2400,
	"military_m1a2_abrams": 18500, "military_m109a6_paladin": 14200, "military_m777_howitzer": 9800,
	"military_patriot_pac3": 22500, "military_hq9_air_defence": 21800, "military_phl03_rocket_artillery": 19800,
	"military_plz05_howitzer": 17600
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
var creative_mode := true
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
var trains: Array[Node3D] = []
var ships: Array[Node3D] = []
var port_state: Dictionary = PortOperations.create_state()
var waterway_network: Dictionary = {}
var waterway_widths: Dictionary = {}
var canal_drag_active := false
var canal_drag_last_cell := Vector2i(2147483647, 2147483647)
var port_simulation_elapsed := 0.0
var military_state: Dictionary = MilitaryForce.create_state()
var military_catalog_panel: VBoxContainer
var military_roster_container: VBoxContainer
var military_selected_instance_id := ""
var military_pending_instance_id := ""
var military_thumbnails_ready := false
var military_thumbnail_building := false
var street_lights: Array[SpotLight3D] = []
var surface_texture_cache: Dictionary = {}
var terrain_broad_noise: FastNoiseLite
var terrain_ridge_noise: FastNoiseLite
var terrain_biome_noise: FastNoiseLite
var placed_items: Array[Dictionary] = []
var occupied: Dictionary = {}
var owned_plots: Dictionary = {}
var plot_overlay: MeshInstance3D
var asphalt_material_cache: StandardMaterial3D
var port_hull_orm_cache: Texture2D
var port_hull_normal_cache: Texture2D
var city_control_panel: PanelContainer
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
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_color = Color(0.72, 0.76, 0.68)
	environment.ambient_light_energy = 0.72
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	environment.tonemap_white = 5.0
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
	_create_city_edge()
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
	var erosion := terrain_ridge_noise.get_noise_2d(world_x * 2.2, world_z * 2.2) * 0.72
	var micro_relief := terrain_broad_noise.get_noise_2d(world_x * 4.8, world_z * 4.8) * 0.24
	return -0.16 + build_edge * (rolling + mountain_belt * mountain_ridge - valley_cut + (erosion + micro_relief) * foothill)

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
	terrain_material.set_shader_parameter("grass_orm_tex", PBRMaterialLibrary.create_orm_texture("vegetation", 128, 23))
	terrain_material.set_shader_parameter("dirt_albedo_tex", load("res://assets/textures/terrain/dirt_albedo.jpg"))
	terrain_material.set_shader_parameter("dirt_normal_tex", load("res://assets/textures/terrain/dirt_normal.jpg"))
	terrain_material.set_shader_parameter("dirt_orm_tex", PBRMaterialLibrary.create_orm_texture("dirt", 128, 29))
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
	for plot_x in plot_count:
		for plot_z in plot_count:
			var x0 := -CITY_LIMIT + float(plot_x) * PLOT_SIZE + 0.12
			var x1 := x0 + PLOT_SIZE - 0.24
			var z0 := -CITY_LIMIT + float(plot_z) * PLOT_SIZE + 0.12
			var z1 := z0 + PLOT_SIZE - 0.24
			var key := str(plot_x) + ":" + str(plot_z)
			var tint := Color(0.20, 0.68, 0.28, 0.13) if owned_plots.has(key) else Color(0.78, 0.55, 0.16, 0.10)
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
		# Leave a clear rail right-of-way instead of laying dirt road over the track.
		if x == 3:
			continue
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
	# The starter neighbourhood is real simulation data, not decorative scenery.
	# This makes its homes, shops, workplaces and services participate in growth,
	# employment, city services, missions and save/load from the first launch.
	var placements := [
		{"kind": "residential", "x": -8.0, "z": -8.0},
		{"kind": "residential", "x": -8.0, "z": 8.0},
		{"kind": "residential", "x": -16.0, "z": -8.0},
		{"kind": "commercial", "x": -16.0, "z": 8.0},
		{"kind": "commercial", "x": -24.0, "z": -8.0},
		{"kind": "industrial", "x": -24.0, "z": 8.0},
		{"kind": "park", "x": 16.0, "z": -8.0},
		{"kind": "tree", "x": 16.0, "z": 8.0},
		{"kind": "tree", "x": -32.0, "z": -8.0},
		{"kind": "tree", "x": -32.0, "z": 8.0},
		{"kind": "residential", "x": 8.0, "z": -8.0},
		{"kind": "residential", "x": 8.0, "z": 8.0},
		{"kind": "commercial", "x": 24.0, "z": -8.0},
		{"kind": "residential", "x": 24.0, "z": 8.0},
		{"kind": "commercial", "x": 32.0, "z": -8.0},
		{"kind": "industrial", "x": 32.0, "z": 8.0},
		{"kind": "residential", "x": 40.0, "z": -8.0},
		{"kind": "commercial", "x": 40.0, "z": 8.0},
		{"kind": "residential", "x": 48.0, "z": -8.0},
		{"kind": "industrial", "x": 48.0, "z": 8.0},
		{"kind": "residential", "x": -40.0, "z": -8.0},
		{"kind": "commercial", "x": -40.0, "z": 8.0},
		{"kind": "residential", "x": -48.0, "z": -8.0},
		{"kind": "commercial", "x": -48.0, "z": 8.0},
		{"kind": "skyscraper", "x": 40.0, "z": 16.0},
		{"kind": "hospital", "x": -40.0, "z": 16.0},
		{"kind": "school", "x": -48.0, "z": 16.0},
		{"kind": "park", "x": 48.0, "z": 16.0}
	]
	for placement in placements:
		var kind := str(placement.kind)
		var point := Vector3(float(placement.x), 0.0, float(placement.z))
		_add_city_item(kind, point, false)
		placed_items.append({"kind": kind, "x": point.x, "z": point.z})
	# New residents begin at two-thirds occupancy; remaining capacity fills
	# gradually as jobs, utilities and public services improve.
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
	var cancel_build_button := Button.new()
	cancel_build_button.text = "CANCEL PLACEMENT / CAMERA MODE"
	cancel_build_button.custom_minimum_size = Vector2(0, 40)
	cancel_build_button.pressed.connect(_cancel_placement)
	side_col.add_child(cancel_build_button)
	var creative_button := Button.new()
	creative_button.name = "CreativeBuildToggle"
	creative_button.text = "FREE BUILD: ON"
	creative_button.custom_minimum_size = Vector2(0, 42)
	creative_button.pressed.connect(_toggle_creative_mode)
	side_col.add_child(creative_button)
	var military_catalogue_button := Button.new()
	military_catalogue_button.name = "MilitaryCatalogueToggle"
	military_catalogue_button.text = "🛡 MILITARY COMMAND / CATALOGUE"
	military_catalogue_button.custom_minimum_size = Vector2(0, 42)
	military_catalogue_button.pressed.connect(_toggle_military_catalogue)
	side_col.add_child(military_catalogue_button)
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
	var build_scroll := ScrollContainer.new()
	build_scroll.name = "BuildCatalogueScroll"
	build_scroll.custom_minimum_size = Vector2(0, 320)
	build_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_col.add_child(build_scroll)
	var build_grid := GridContainer.new()
	build_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	build_grid.columns = 3
	build_grid.add_theme_constant_override("h_separation", 5)
	build_grid.add_theme_constant_override("v_separation", 5)
	build_scroll.add_child(build_grid)
	military_catalog_panel = VBoxContainer.new()
	military_catalog_panel.name = "MilitaryCataloguePanel"
	military_catalog_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	military_catalog_panel.visible = true
	var military_catalog_scroll := ScrollContainer.new()
	military_catalog_scroll.name = "MilitaryCatalogueScroll"
	military_catalog_scroll.custom_minimum_size = Vector2(0, 320)
	military_catalog_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	military_catalog_scroll.visible = false
	side_col.add_child(military_catalog_scroll)
	military_catalog_scroll.add_child(military_catalog_panel)
	var military_heading := Label.new()
	military_heading.text = "MILITARY FORCE CATALOGUE"
	military_heading.add_theme_color_override("font_color", Color(0.95, 0.72, 0.24))
	military_catalog_panel.add_child(military_heading)
	var military_note := Label.new()
	military_note.text = "Select a verified vehicle model, preview it, then deploy on owned clear land. Infantry models are not yet available."
	military_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	military_catalog_panel.add_child(military_note)
	var military_back := Button.new()
	military_back.text = "BACK TO CITY BUILD CATALOGUE"
	military_back.pressed.connect(_toggle_military_catalogue)
	military_catalog_panel.add_child(military_back)
	for military_entry in MilitaryCatalog.entries():
		var military_card := PanelContainer.new()
		military_card.name = "MilitaryCard_" + str(military_entry.id)
		var military_row := HBoxContainer.new()
		military_card.add_child(military_row)
		var thumb_container := SubViewportContainer.new()
		thumb_container.name = "ThumbContainer_" + str(military_entry.id)
		thumb_container.custom_minimum_size = Vector2(94, 66)
		thumb_container.stretch = true
		var thumb_viewport := SubViewport.new()
		thumb_viewport.name = "ThumbViewport"
		thumb_viewport.size = Vector2i(188, 132)
		thumb_viewport.transparent_bg = false
		thumb_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		thumb_container.add_child(thumb_viewport)
		military_row.add_child(thumb_container)
		var military_info := VBoxContainer.new()
		military_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		military_row.add_child(military_info)
		var military_name := Label.new()
		military_name.text = str(military_entry.name)
		military_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		military_info.add_child(military_name)
		var military_meta := Label.new()
		military_meta.text = "%s • %s • %d coins • Lv %d" % [str(military_entry.branch), str(military_entry.role), int(military_entry.cost), int(military_entry.unlock_level)]
		military_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		military_info.add_child(military_meta)
		var deploy_button := Button.new()
		deploy_button.text = "RECRUIT"
		deploy_button.custom_minimum_size = Vector2(72, 44)
		deploy_button.pressed.connect(_recruit_military_unit.bind(str(military_entry.id)))
		military_row.add_child(deploy_button)
		military_catalog_panel.add_child(military_card)
	var roster_title := Label.new()
	roster_title.text = "FORCE ROSTER"
	military_catalog_panel.add_child(roster_title)
	military_roster_container = VBoxContainer.new()
	military_roster_container.name = "MilitaryRoster"
	military_catalog_panel.add_child(military_roster_container)
	var deploy_reserve_button := Button.new()
	deploy_reserve_button.text = "DEPLOY SELECTED RESERVE"
	deploy_reserve_button.pressed.connect(_deploy_selected_military_reserve)
	military_catalog_panel.add_child(deploy_reserve_button)
	var order_row := HBoxContainer.new()
	var hold_button := Button.new()
	hold_button.text = "HOLD"
	hold_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hold_button.pressed.connect(_issue_military_order.bind("hold"))
	order_row.add_child(hold_button)
	var move_button := Button.new()
	move_button.text = "MOVE TO CENTRE"
	move_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	move_button.pressed.connect(_issue_military_order.bind("move"))
	order_row.add_child(move_button)
	var return_button := Button.new()
	return_button.text = "RETURN TO BASE"
	return_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return_button.pressed.connect(_issue_military_order.bind("return_to_base"))
	order_row.add_child(return_button)
	military_catalog_panel.add_child(order_row)
	_refresh_military_roster()
	_add_tool(build_grid, "⌂\nHome", "residential")
	_add_tool(build_grid, "🏙\nTower", "skyscraper")
	_add_tool(build_grid, "▣\nShop", "commercial")
	_add_tool(build_grid, "⚒\nFactory", "industrial")
	_add_tool(build_grid, "⚡\nPower", "power")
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
	_add_tool(build_grid, "🌊\nCanal N–S", "canal")
	_add_tool(build_grid, "🌊\nCanal E–W", "canal_x")
	_add_tool(build_grid, "🌊\nCanal wide", "canal_wide")
	_add_tool(build_grid, "🌊\nCanal narrow", "canal_narrow")
	_add_tool(build_grid, "↱\nCanal corner NE", "canal_corner_ne")
	_add_tool(build_grid, "↳\nCanal corner SE", "canal_corner_se")
	_add_tool(build_grid, "↲\nCanal corner SW", "canal_corner_sw")
	_add_tool(build_grid, "↰\nCanal corner NW", "canal_corner_nw")
	_add_tool(build_grid, "┬\nCanal T-junction", "canal_junction_t")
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
	_add_tool(build_grid, "⚓\nPort authority", "port_authority")
	_add_tool(build_grid, "📦\nContainer terminal", "container_terminal")
	_add_tool(build_grid, "▤\nPort warehouse", "port_warehouse")
	_add_tool(build_grid, "❄\nCold storage", "port_cold_storage")
	_add_tool(build_grid, "⛴\nFerry terminal", "ferry_terminal")
	_add_tool(build_grid, "🏗\nShipyard", "shipyard")
	_add_tool(build_grid, "🛟\nCoast guard", "coast_guard")
	_add_tool(build_grid, "🚤\nTugboat depot", "tugboat_depot")
	_add_tool(build_grid, "⛵\nMarina", "marina")
	var port_dispatch := Button.new()
	port_dispatch.text = "PORT: DISPATCH READY VESSELS"
	port_dispatch.custom_minimum_size = Vector2(0, 40)
	port_dispatch.pressed.connect(_dispatch_ready_port_vessels)
	side_col.add_child(port_dispatch)
	var port_passengers := Button.new()
	port_passengers.text = "QUEUE 24 FERRY PASSENGERS"
	port_passengers.custom_minimum_size = Vector2(0, 40)
	port_passengers.pressed.connect(_queue_port_passengers)
	side_col.add_child(port_passengers)
	var port_status := Label.new()
	port_status.name = "PortOperationsStatus"
	port_status.text = "PORT OPERATIONS | Awaiting facilities"
	port_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	port_status.custom_minimum_size = Vector2(0, 66)
	side_col.add_child(port_status)
	_add_tool(build_grid, "🚢\nCargo ship preview", "vessel_cargo")
	_add_tool(build_grid, "⛴\nFerry preview", "vessel_ferry")
	_add_tool(build_grid, "🚤\nTugboat preview", "vessel_tug")
	_add_tool(build_grid, "🛥\nYacht preview", "vessel_yacht")
	_add_tool(build_grid, "🛟\nPatrol boat preview", "vessel_patrol")
	_add_tool(build_grid, "🚕\nWater taxi preview", "vessel_water_taxi")
	_add_tool(build_grid, "🎣\nFishing boat preview", "vessel_fishing")
	_add_tool(build_grid, "⛵\nTall ship preview", "vessel_tallship")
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
	selected.text = "SELECTED BUILDING"
	selected.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
	side_col.add_child(selected)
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

func _add_tool(parent: Control, caption: String, mode: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(62, 52)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 12)
	button.pressed.connect(_play_ui_sound)
	button.pressed.connect(_on_build_tool_selected.bind(mode))
	parent.add_child(button)

func _toggle_military_catalogue() -> void:
	var build_catalogue := find_child("BuildCatalogueScroll", true, false) as ScrollContainer
	var military_scroll := find_child("MilitaryCatalogueScroll", true, false) as ScrollContainer
	if not is_instance_valid(military_catalog_panel) or not is_instance_valid(military_scroll):
		return
	military_scroll.visible = not military_scroll.visible
	if is_instance_valid(build_catalogue):
		build_catalogue.visible = not military_scroll.visible
	if military_scroll.visible and not military_thumbnails_ready and not military_thumbnail_building:
		call_deferred("_populate_military_catalogue_thumbnails")
	_play_ui_sound()

func _populate_military_catalogue_thumbnails() -> void:
	if military_thumbnail_building or military_thumbnails_ready:
		return
	military_thumbnail_building = true
	await get_tree().process_frame
	for entry in MilitaryCatalog.entries():
		var unit_id := str(entry.id)
		var card := find_child("MilitaryCard_" + unit_id, true, false) as PanelContainer
		if not is_instance_valid(card):
			continue
		var container := card.find_child("ThumbContainer_" + unit_id, true, false) as SubViewportContainer
		if not is_instance_valid(container) or container.get_child_count() == 0:
			continue
		var viewport := container.get_child(0) as SubViewport
		if not is_instance_valid(viewport):
			continue
		var preview_root := Node3D.new()
		preview_root.name = "MilitaryThumbnailRoot"
		viewport.add_child(preview_root)
		var packed := load(str(entry.model_path)) as PackedScene
		if packed == null:
			continue
		var model := packed.instantiate() as Node3D
		if model == null:
			continue
		preview_root.add_child(model)
		# Wait until the model is inside SceneTree before reading global transforms/AABBs.
		await get_tree().process_frame
		var bounds := _collect_preview_bounds(model)
		if bounds.size.length() < 0.01:
			bounds = AABB(Vector3(-1, 0, -1), Vector3(2, 2, 2))
		var center := bounds.get_center()
		var radius := maxf(bounds.size.length() * 0.5, 1.0)
		var thumbnail_camera := Camera3D.new()
		thumbnail_camera.position = center + Vector3(radius * 1.55, radius * 0.95, radius * 1.75)
		thumbnail_camera.look_at(center, Vector3.UP)
		thumbnail_camera.near = 0.01
		thumbnail_camera.far = maxf(300.0, radius * 10.0)
		thumbnail_camera.fov = 42.0
		preview_root.add_child(thumbnail_camera)
		thumbnail_camera.current = true
		var thumbnail_light := DirectionalLight3D.new()
		thumbnail_light.rotation_degrees = Vector3(-42, -28, 0)
		thumbnail_light.light_energy = 1.35
		preview_root.add_child(thumbnail_light)
		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		await get_tree().process_frame
	military_thumbnails_ready = true
	military_thumbnail_building = false

func _recruit_military_unit(unit_id: String) -> void:
	var result := MilitaryForce.recruit(military_state, unit_id, player_level, money)
	if not bool(result.get("ok", false)):
		var reason := str(result.get("reason", "unknown"))
		_set_status("Recruitment blocked: " + reason.replace("_", " "))
		return
	money = int(result.get("treasury_after", money))
	military_selected_instance_id = str(result.get("instance_id", ""))
	_refresh_military_roster()
	_refresh_stats()
	_save_city(false)
	_set_status("Unit recruited into reserve. Select it in FORCE ROSTER, then deploy it on owned clear land.")

func _refresh_military_roster() -> void:
	if not is_instance_valid(military_roster_container):
		return
	for child in military_roster_container.get_children():
		child.queue_free()
	for raw_unit in military_state.get("roster", []):
		var unit: Dictionary = raw_unit
		var entry := MilitaryCatalog.get_unit(str(unit.get("unit_id", "")))
		var unit_button := Button.new()
		unit_button.text = "%s • %s • %s" % [str(entry.get("name", unit.get("unit_id", "Unit"))), str(unit.get("status", "reserve")).to_upper(), str(unit.get("order", "hold")).to_upper()]
		unit_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		unit_button.pressed.connect(_select_military_roster_unit.bind(str(unit.get("instance_id", ""))))
		military_roster_container.add_child(unit_button)
	if military_roster_container.get_child_count() == 0:
		var empty_label := Label.new()
		empty_label.text = "No units recruited yet."
		military_roster_container.add_child(empty_label)

func _select_military_roster_unit(instance_id: String) -> void:
	military_selected_instance_id = instance_id
	for raw_unit in military_state.get("roster", []):
		var unit: Dictionary = raw_unit
		if str(unit.get("instance_id", "")) == instance_id:
			var entry := MilitaryCatalog.get_unit(str(unit.get("unit_id", "")))
			_set_status("Selected %s • status %s • order %s." % [str(entry.get("name", "Unit")), str(unit.get("status", "reserve")), str(unit.get("order", "hold"))])
			return

func _deploy_selected_military_reserve() -> void:
	if military_selected_instance_id.is_empty():
		_set_status("Select a reserve unit first.")
		return
	for raw_unit in military_state.get("roster", []):
		var unit: Dictionary = raw_unit
		if str(unit.get("instance_id", "")) != military_selected_instance_id:
			continue
		if str(unit.get("status", "")) != "reserve":
			_set_status("Only reserve units can be deployed.")
			return
		military_pending_instance_id = military_selected_instance_id
		var mode := "military_" + str(unit.get("unit_id", ""))
		_set_mode(mode)
		_show_asset_preview(mode)
		_set_status("Deployment selected. Tap an owned, clear land tile; roads and occupied plots are rejected.")
		return
	_set_status("Selected unit was not found in the roster.")

func _issue_military_order(order: String) -> void:
	if military_selected_instance_id.is_empty():
		_set_status("Select a deployed unit in FORCE ROSTER first.")
		return
	var bounds := AABB(Vector3(-CITY_LIMIT, -10.0, -CITY_LIMIT), Vector3(CITY_LIMIT * 2.0, 30.0, CITY_LIMIT * 2.0))
	var result := MilitaryForce.issue_order(military_state, military_selected_instance_id, order, Vector3.ZERO, bounds)
	if not bool(result.get("ok", false)):
		_set_status("Order rejected: " + str(result.get("reason", "unknown")).replace("_", " "))
		return
	_refresh_military_roster()
	_save_city(false)
	_set_status("Military order issued: " + order.replace("_", " ").to_upper())

func _toggle_city_control_center() -> void:
	if is_instance_valid(city_control_panel):
		city_control_panel.visible = not city_control_panel.visible
		_play_ui_sound()

func _toggle_creative_mode() -> void:
	creative_mode = not creative_mode
	var button := find_child("CreativeBuildToggle", true, false) as Button
	if is_instance_valid(button):
		button.text = "FREE BUILD: ON" if creative_mode else "FREE BUILD: OFF"
	_set_status("Free Build enabled: unlimited land and no level or coin restrictions." if creative_mode else "Career building enabled: land, level and coin rules apply.")
	_play_ui_sound()

func _on_build_tool_selected(mode: String) -> void:
	if mode.begins_with("vehicle_") or mode.begins_with("preview_") or mode.begins_with("vessel_"):
		_show_asset_preview(mode)
		_set_status("Asset preview: " + mode.replace("vehicle_", "").replace("preview_", "").replace("_", " ").capitalize())
		return
	_set_mode(mode)
	if not mode.begins_with("canal"):
		_show_asset_preview(mode)
	elif is_instance_valid(asset_preview_title):
		asset_preview_title.text = "WATERWAY SEGMENT • " + mode.replace("_", " ").to_upper() + " • FREE PLACEMENT"

func _asset_scene_path(kind: String) -> String:
	if kind.begins_with("military_"):
		var military_entry := MilitaryCatalog.get_unit(kind.trim_prefix("military_"))
		return str(military_entry.get("model_path", ""))
	match kind:
		"residential": return "res://assets/models/real_city/houses/house_modern.glb"
		"rail": return "res://assets/models/transit_real/train.commuter.glb"
		"station": return "res://assets/models/transit/station.glb"
		"canal": return ""
		"hospital": return "res://assets/scenes/hospital.tscn"
		"school": return "res://assets/scenes/school.tscn"
		"fire_station": return "res://assets/scenes/fire_station.tscn"
		"water_tower": return "res://assets/scenes/water_tower.tscn"
		"commercial": return "res://assets/models/buildings/commercial.glb"
		"industrial": return "res://assets/models/buildings/factory.glb"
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
		"vessel_cargo": return "res://assets/models/maritime/vessel.cargo.glb"
		"vessel_ferry": return "res://assets/models/maritime/vessel.liner.glb"
		"vessel_tug": return "res://assets/models/maritime/vessel.tug.glb"
		"vessel_fishing": return "res://assets/models/maritime/vessel.fishing.glb"
		"vessel_tallship": return "res://assets/models/maritime/vessel.tallship.glb"
		"vessel_yacht": return "res://assets/models/maritime/vessel.sailboat.glb"
		"vessel_patrol", "vessel_water_taxi": return "res://assets/models/maritime/vessel.motorboat.glb"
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
	elif kind in ["port_authority", "container_terminal", "port_warehouse", "port_cold_storage", "ferry_terminal", "shipyard", "coast_guard", "tugboat_depot", "marina"]:
		asset = Node3D.new()
		_build_port_facility(asset, kind)
	elif kind.begins_with("vessel_"):
		asset = Node3D.new()
		_build_port_vessel(asset, kind.replace("vessel_", ""))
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
				if placement_armed and current_mode in ["canal", "canal_x", "canal_wide", "canal_narrow"]:
					_place_canal_drag_at(event.position, true)
			else:
				touch_multi = true
				touch_moved = true
				pinch_distance = _current_pinch_distance()
				pinch_midpoint = _current_pinch_midpoint()
		else:
			if canal_drag_active:
				_finish_canal_drag()
			elif touch_points.size() == 1 and not touch_moved and not touch_multi:
				if placement_armed and current_mode in ["canal", "canal_x", "canal_wide", "canal_narrow"]:
					_place_canal_drag_at(event.position, true)
					_finish_canal_drag()
				else:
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
		elif canal_drag_active and touch_points.size() == 1:
			_place_canal_drag_at(event.position)
		elif event.position.distance_to(touch_start) > 12.0:
			touch_moved = true
			_apply_camera_drag(event.relative)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if placement_armed and current_mode in ["canal", "canal_x", "canal_wide", "canal_narrow"]:
				_place_canal_drag_at(event.position, true)
			else:
				_place_at_screen_position(event.position)
		elif canal_drag_active:
			_finish_canal_drag()
	elif event is InputEventMouseMotion and canal_drag_active and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		_place_canal_drag_at(event.position)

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
	if not placement_armed:
		return
	if current_mode in ["canal", "canal_x", "canal_wide", "canal_narrow"]:
		_place_canal_drag_at(screen_position, true)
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

func _place_canal_drag_at(screen_position: Vector2, begin_drag: bool = false) -> void:
	if not placement_armed or current_mode not in ["canal", "canal_x", "canal_wide", "canal_narrow"]:
		return
	var point_result: Variant = _intersect_terrain_ray(screen_position)
	if point_result == null:
		return
	var point: Vector3 = point_result
	var target := Vector2i(roundi(snappedf(point.x, GRID) / GRID), roundi(snappedf(point.z, GRID) / GRID))
	if absf(float(target.x) * GRID) > CITY_LIMIT - GRID or absf(float(target.y) * GRID) > CITY_LIMIT - GRID:
		return
	var cells: Array[Vector2i] = []
	if begin_drag or canal_drag_last_cell.x == 2147483647:
		cells.append(target)
	else:
		var cursor := canal_drag_last_cell
		while cursor.x != target.x:
			cursor.x += 1 if target.x > cursor.x else -1
			cells.append(cursor)
		while cursor.y != target.y:
			cursor.y += 1 if target.y > cursor.y else -1
			cells.append(cursor)
	var base_kind := current_mode
	for index in range(cells.size()):
		var cell := cells[index]
		var kind := base_kind
		if not begin_drag or index > 0:
			var previous := canal_drag_last_cell if index == 0 else cells[index - 1]
			if previous.x != cell.x:
				kind = "canal_x" if base_kind in ["canal", "canal_x"] else ("canal_x_wide" if base_kind == "canal_wide" else ("canal_x_narrow" if base_kind == "canal_narrow" else base_kind))
			else:
				kind = "canal" if base_kind in ["canal", "canal_x"] else base_kind
		var cell_point := Vector3(float(cell.x) * GRID, 0.0, float(cell.y) * GRID)
		if not occupied.has(_cell_key(cell_point)):
			_place_item(kind, cell_point)
			if kind in ["canal_x", "canal_x_wide", "canal_x_narrow"]:
				var placed_root := city_items.get_child(city_items.get_child_count() - 1) as Node3D
				if is_instance_valid(placed_root):
					placed_root.rotation.y = PI * 0.5
		canal_drag_last_cell = cell
	canal_drag_active = true

func _finish_canal_drag() -> void:
	canal_drag_active = false
	canal_drag_last_cell = Vector2i(2147483647, 2147483647)
	placement_armed = false
	current_mode = "select"
	if is_instance_valid(mode_label):
		mode_label.text = "MODE: CAMERA / SELECT"
	if is_instance_valid(asset_preview_title):
		asset_preview_title.text = "CAMERA MODE • HAKUNA JENGO LILILOCHAGULIWA"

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
	var free_infrastructure := kind in ["road", "road_2lane", "road_4lane", "dirt_road", "rail", "tunnel", "bridge", "canal", "canal_x", "canal_wide", "canal_narrow", "canal_x_wide", "canal_x_narrow", "canal_corner_ne", "canal_corner_se", "canal_corner_sw", "canal_corner_nw", "canal_junction_t"]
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
	if kind.begins_with("military_") and road_network.has(key):
		_play_sound("error")
		_set_status("Military vehicles must deploy on clear land, not on a road.")
		return
	if _is_building_kind(kind) and _has_road_clearance(point):
		_play_sound("error")
		_set_status("Cannot build on or directly beside a road. Leave a clear building setback.")
		return
	var military_deployment := kind.begins_with("military_")
	if military_deployment and not _is_plot_owned(point):
		_set_status("Military units may deploy only on owned land.")
		return
	if military_deployment and military_pending_instance_id.is_empty():
		_set_status("Recruit a unit and select it from FORCE ROSTER before deployment.")
		return
	var military_deploy_result: Dictionary = {}
	if military_deployment:
		var base_bounds := AABB(Vector3(-CITY_LIMIT, -10.0, -CITY_LIMIT), Vector3(CITY_LIMIT * 2.0, 30.0, CITY_LIMIT * 2.0))
		military_deploy_result = MilitaryForce.deploy(military_state, military_pending_instance_id, point, base_bounds, occupied, GRID)
		if not bool(military_deploy_result.get("ok", false)):
			_set_status("Deployment rejected: " + str(military_deploy_result.get("reason", "unknown")).replace("_", " "))
			return
	var cost: int = 0 if creative_mode or free_infrastructure or military_deployment else int(BUILD_COSTS.get(kind, 0))
	if money < cost:
		_play_sound("error")
		_set_status("Not enough coins")
		return
	money -= cost
	_add_city_item(kind, point, true)
	if military_deployment and not placed_items.is_empty():
		placed_items[placed_items.size() - 1]["military_instance_id"] = military_pending_instance_id
		var deployed_root := city_items.get_child(city_items.get_child_count() - 1) as Node3D
		if is_instance_valid(deployed_root):
			deployed_root.set_meta("military_instance_id", military_pending_instance_id)
		military_pending_instance_id = ""
		_refresh_military_roster()
		_save_city(false)
	_play_sound("build")
	_refresh_stats()
	_set_status(kind.capitalize() + " built • -" + str(cost) + " coins")

func _is_building_kind(kind: String) -> bool:
	return kind in ["residential", "commercial", "industrial", "skyscraper", "hospital", "school", "school_campus", "police", "fire_station", "clinic", "power", "water", "waste", "water_tower", "sewage_plant", "container_crane", "port_authority", "container_terminal", "port_warehouse", "port_cold_storage", "ferry_terminal", "shipyard", "coast_guard", "tugboat_depot", "marina"]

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
	if kind.begins_with("military_"):
		var military_entry := MilitaryCatalog.get_unit(kind.trim_prefix("military_"))
		return int(military_entry.get("unlock_level", 9999))
	match kind:
		"rail", "station", "bus_stop":
			return 4
		"road_4lane", "bridge", "water_pipe", "sewer":
			return 7
		"hospital", "fire_station", "school", "water_tower":
			return 10
		"harbor", "container_crane", "sewage_plant":
			return 15
		"skyscraper", "wind_turbine":
			return 20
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
	match kind:
		"military_m1a2_abrams", "military_m109a6_paladin", "military_m777_howitzer", "military_patriot_pac3", "military_hq9_air_defence", "military_phl03_rocket_artillery", "military_plz05_howitzer":
			_build_military_asset(root, kind.trim_prefix("military_"))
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
		"canal", "canal_x", "canal_wide", "canal_narrow", "canal_x_wide", "canal_x_narrow":
			_build_canal(root, kind)
			if kind in ["canal_x", "canal_x_wide", "canal_x_narrow"]:
				root.rotation.y = PI * 0.5
		"canal_corner_ne", "canal_corner_se", "canal_corner_sw", "canal_corner_nw", "canal_junction_t":
			_build_canal_connector(root, kind)
		"harbor":
			_build_harbor(root)
		"bridge":
			_build_bridge(root)
		"roundabout":
			_build_roundabout(root)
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
		"port_authority", "container_terminal", "port_warehouse", "port_cold_storage", "ferry_terminal", "shipyard", "coast_guard", "tugboat_depot", "marina":
			_build_port_facility(root, kind)
		"residential":
			_build_building(root, 3, Color(0.77, 0.67, 0.48), "home")
		"commercial":
			_build_building(root, 4, Color(0.36, 0.61, 0.76), "shop")
		"industrial":
			_build_building(root, 3, Color(0.59, 0.61, 0.62), "factory")
		"skyscraper":
			_build_building(root, 12, Color(0.24, 0.38, 0.52), "tower")
		"park":
			_build_park(root)
		"tree":
			_build_tree(root)
		"power", "water", "clinic", "waste":
			_build_service(root, kind)
		_:
			root.queue_free()
			return
	occupied[_cell_key(point)] = true
	if kind in ["port_authority", "container_terminal", "port_warehouse", "port_cold_storage", "ferry_terminal", "shipyard", "coast_guard", "tugboat_depot", "marina"]:
		_register_port_facility(kind, point)
	if kind in ["canal", "canal_x", "canal_wide", "canal_narrow", "canal_x_wide", "canal_x_narrow", "canal_corner_ne", "canal_corner_se", "canal_corner_sw", "canal_corner_nw", "canal_junction_t"]:
		var water_key := _cell_key(point)
		waterway_network[water_key] = Vector3(point.x, _terrain_height(point.x, point.z) + 0.16, point.z)
		waterway_widths[water_key] = _canal_water_width(kind)
		_refresh_port_water_routes()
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
		if kind == "rail" and absf(point.x - 3.0 * GRID) < 0.1 and absf(point.z) <= 16.0:
			var rail_overpass_lift := 4.4 - absf(point.z) * 0.275
			root.position.y += rail_overpass_lift
			rail_height += rail_overpass_lift
		rail_network[rail_key] = Vector3(point.x, rail_height, point.z)
	if record:
		placed_items.append({"kind": kind, "x": point.x, "z": point.z})
		_check_tigress_mission()

func _build_military_asset(root: Node3D, unit_id: String) -> void:
	root.add_to_group("military_units")
	var entry := MilitaryCatalog.get_unit(unit_id)
	var model_path := str(entry.get("model_path", ""))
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
	model.name = str(entry.get("name", unit_id)).replace(" ", "")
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
	# Fit each road tile to the local terrain tangent so its surface follows hills
	# instead of hovering above or cutting through the height-field mesh.
	var sample := 0.8
	var slope_x := (_terrain_height(point.x + sample, point.z) - _terrain_height(point.x - sample, point.z)) / (sample * 2.0)
	var slope_z := (_terrain_height(point.x, point.z + sample) - _terrain_height(point.x, point.z - sample)) / (sample * 2.0)
	var normal := Vector3(-slope_x, 1.0, -slope_z).normalized()
	var terrain_alignment := Basis(Quaternion(Vector3.UP, normal))
	road_node.position.y = _terrain_height(point.x, point.z)
	road_node.basis = terrain_alignment * Basis(Vector3.UP, yaw)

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
	var asphalt_orm := PBRMaterialLibrary.create_orm_texture("asphalt", 128, 41) as Texture2D
	PBRMaterialLibrary.apply_texture_maps(asphalt_material_cache, asphalt_albedo, asphalt_normal, asphalt_orm, 0.32)
	asphalt_material_cache.albedo_color = Color(0.92, 0.92, 0.92)
	asphalt_material_cache.roughness = 0.91
	asphalt_material_cache.metallic = 0.0
	asphalt_material_cache.uv1_scale = Vector3(0.32, 0.32, 0.32)
	return asphalt_material_cache

func _road_surface(root: Node3D, width: float, depth: float, at: Vector3) -> MeshInstance3D:
	# Build a terrain-conforming asphalt crown from sampled world heights.
	# A flat BoxMesh can leave wedge-shaped gaps where adjacent road tiles
	# cross a changing grade; this quad follows the height field at every corner.
	var surface := MeshInstance3D.new()
	surface.name = "TerrainConformingAsphalt"
	var half_w := width * 0.5
	var half_d := depth * 0.5
	var corners := [
		Vector3(-half_w, 0.0, -half_d),
		Vector3(half_w, 0.0, -half_d),
		Vector3(half_w, 0.0, half_d),
		Vector3(-half_w, 0.0, half_d)
	]
	var vertices: Array[Vector3] = []
	for corner in corners:
		var world_corner := root.to_global(at + corner)
		var world_surface := Vector3(world_corner.x, _terrain_height(world_corner.x, world_corner.z) + 0.13, world_corner.z)
		vertices.append(root.to_local(world_surface))
	var mesh := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var packed_vertices := PackedVector3Array([vertices[0], vertices[2], vertices[1], vertices[0], vertices[3], vertices[2]])
	arrays[Mesh.ARRAY_VERTEX] = packed_vertices
	var packed_uv := PackedVector2Array([Vector2(0, 0), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)])
	arrays[Mesh.ARRAY_TEX_UV] = packed_uv
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	surface.mesh = mesh
	surface.position = at
	surface.material_override = _road_asphalt_material()
	root.add_child(surface)
	return surface

func _build_road(root: Node3D) -> void:
	# Asphalt carriageway, concrete sidewalks, raised kerbs and tactile street edges.
	_road_surface(root, 6.55, GRID + 1.6, Vector3(0, 0.02, 0))
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.82, 0.18, GRID + 1.6), Vector3(side * 3.58, 0.035, 0), Color(0.48, 0.48, 0.45), 0.0, 0.92)
		_box(root, Vector3(0.18, 0.24, GRID + 1.6), Vector3(side * 3.18, 0.055, 0), Color(0.62, 0.62, 0.58), 0.0, 0.86)
		_box(root, Vector3(0.06, 0.025, GRID + 1.6), Vector3(side * 2.92, 0.115, 0), Color(0.91, 0.88, 0.76), 0.0, 0.78)
	# Continuous double yellow centre lines with broken white lane guidance.
	for offset in [-0.075, 0.075]:
		_box(root, Vector3(0.045, 0.018, GRID + 1.6), Vector3(offset, 0.112, 0), Color(0.96, 0.72, 0.12), 0.0, 0.48)
	for z in [-2.55, -1.15, 1.15, 2.55]:
		_box(root, Vector3(0.045, 0.018, 0.52), Vector3(-1.48, 0.113, z), Color(0.92, 0.92, 0.86), 0.0, 0.5)
		_box(root, Vector3(0.045, 0.018, 0.52), Vector3(1.48, 0.113, z), Color(0.92, 0.92, 0.86), 0.0, 0.5)
	# Reflective cat-eye studs and drainage grates at the kerb.
	for z in [-2.8, -0.9, 0.9, 2.8]:
		for side in [-1.0, 1.0]:
			_box(root, Vector3(0.13, 0.025, 0.08), Vector3(side * 2.72, 0.125, z), Color(0.92, 0.84, 0.55), 0.25, 0.28)
	for grate_z in [-2.65, 2.65]:
		_box(root, Vector3(0.28, 0.025, 0.34), Vector3(2.78, 0.14, grate_z), Color(0.12, 0.14, 0.15), 0.55, 0.42)
		for slot in [-0.10, 0.0, 0.10]:
			_box(root, Vector3(0.025, 0.012, 0.28), Vector3(2.78, 0.16, grate_z + slot), Color(0.62, 0.64, 0.64), 0.65, 0.32)
	# A recessed cast-iron inspection cover and subtle concrete joints.
	var manhole := MeshInstance3D.new()
	var manhole_mesh := CylinderMesh.new()
	manhole_mesh.top_radius = 0.28
	manhole_mesh.bottom_radius = 0.28
	manhole_mesh.height = 0.025
	manhole.mesh = manhole_mesh
	manhole.position = Vector3(-2.45, 0.115, 2.1)
	manhole.material_override = _material(Color(0.19, 0.20, 0.20), 0.42, 0.58)
	root.add_child(manhole)

func _build_road_variant(root: Node3D, kind: String) -> void:
	if kind == "dirt_road":
		# Broad, uneven laterite track with two wheel ruts, gravel shoulders
		# and scattered stones; no painted lane markings.
		_box(root, Vector3(GRID + 1.6, 0.12, GRID + 1.6), Vector3(0, -0.01, 0), Color(0.31, 0.22, 0.13), 0.0, 1.0)
		_box(root, Vector3(2.75, 0.055, GRID + 1.6), Vector3(0, 0.075, 0), Color(0.48, 0.34, 0.21), 0.0, 0.98)
		for x in [-0.78, 0.78]:
			_box(root, Vector3(0.34, 0.035, GRID + 1.6), Vector3(x, 0.105, 0), Color(0.25, 0.19, 0.13), 0.0, 1.0)
		for z in [-2.7, -1.2, 0.3, 1.8, 3.0]:
			_box(root, Vector3(2.45, 0.018, 0.12), Vector3(0, 0.115, z), Color(0.56, 0.41, 0.27), 0.0, 1.0)
		for stone in 8:
			var stone_mesh := MeshInstance3D.new()
			var pebble := SphereMesh.new()
			pebble.radius = 0.07 + float(stone % 3) * 0.025
			pebble.height = pebble.radius * 0.8
			stone_mesh.mesh = pebble
			stone_mesh.position = Vector3(-1.7 + float((stone * 7) % 9) * 0.42, 0.13, -1.8 + float((stone * 5) % 9) * 0.43)
			stone_mesh.material_override = _material(Color(0.42, 0.38, 0.31), 0.0, 1.0)
			root.add_child(stone_mesh)
		return
	_road_surface(root, 6.55, GRID + 1.6, Vector3(0, 0.02, 0))
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.82, 0.18, GRID + 1.6), Vector3(side * 3.58, 0.035, 0), Color(0.48, 0.48, 0.45), 0.0, 0.92)
		_box(root, Vector3(0.18, 0.24, GRID + 1.6), Vector3(side * 3.18, 0.055, 0), Color(0.62, 0.62, 0.58), 0.0, 0.86)
		_box(root, Vector3(0.06, 0.025, GRID + 1.6), Vector3(side * 2.92, 0.115, 0), Color(0.91, 0.88, 0.76), 0.0, 0.78)
	if kind == "road_4lane":
		for offset in [-0.14, 0.0, 0.14]:
			_box(root, Vector3(0.045, 0.018, GRID), Vector3(offset, 0.113, 0), Color(0.96, 0.72, 0.12), 0.0, 0.48)
		for x in [-2.05, -0.72, 0.72, 2.05]:
			for z in [-2.55, -1.15, 1.15, 2.55]:
				_box(root, Vector3(0.045, 0.018, 0.52), Vector3(x, 0.113, z), Color(0.92, 0.92, 0.86), 0.0, 0.5)
	else:
		for offset in [-0.075, 0.075]:
			_box(root, Vector3(0.045, 0.018, GRID + 1.6), Vector3(offset, 0.112, 0), Color(0.96, 0.72, 0.12), 0.0, 0.48)
		for z in [-2.55, -1.15, 1.15, 2.55]:
			_box(root, Vector3(0.045, 0.018, 0.52), Vector3(-1.48, 0.113, z), Color(0.92, 0.92, 0.86), 0.0, 0.5)
			_box(root, Vector3(0.045, 0.018, 0.52), Vector3(1.48, 0.113, z), Color(0.92, 0.92, 0.86), 0.0, 0.5)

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
	_box(root, Vector3(GRID, 0.16, GRID), Vector3(0, 0.02, 0), Color(0.31, 0.29, 0.25), 0.0, 0.96)
	_box(root, Vector3(1.72, 0.12, GRID), Vector3(0, 0.11, 0), Color(0.22, 0.22, 0.21), 0.0, 0.98)
	for z in [-1.75, -1.4, -1.05, -0.7, -0.35, 0.0, 0.35, 0.7, 1.05, 1.4, 1.75]:
		_box(root, Vector3(1.72, 0.13, 0.19), Vector3(0, 0.20, z), Color(0.30, 0.22, 0.15), 0.04, 0.88)
	for x in [-0.62, 0.62]:
		_box(root, Vector3(0.15, 0.19, GRID), Vector3(x, 0.32, 0), Color(0.62, 0.65, 0.67), 0.82, 0.24)
		for z in [-1.45, -0.72, 0.0, 0.72, 1.45]:
			_box(root, Vector3(0.27, 0.055, 0.12), Vector3(x, 0.43, z), Color(0.32, 0.34, 0.35), 0.75, 0.3)


func _align_rail_to_terrain(rail_node: Node3D, point: Vector3) -> void:
	# Keep the track bed tangent to the sampled ground surface on hills.
	var sample := 0.8
	var slope_x := (_terrain_height(point.x + sample, point.z) - _terrain_height(point.x - sample, point.z)) / (sample * 2.0)
	var slope_z := (_terrain_height(point.x, point.z + sample) - _terrain_height(point.x, point.z - sample)) / (sample * 2.0)
	var normal := Vector3(-slope_x, 1.0, -slope_z).normalized()
	rail_node.basis = Basis(Quaternion(Vector3.UP, normal))

func _build_drainage(root: Node3D) -> void:
	# Open concrete storm-water channel with a recessed dark wet bed.
	_box(root, Vector3(GRID, 0.12, GRID), Vector3(0, -0.04, 0), Color(0.39, 0.40, 0.38), 0.0, 0.92)
	_box(root, Vector3(0.92, 0.18, GRID), Vector3(0, 0.08, 0), Color(0.43, 0.44, 0.42), 0.0, 0.9)
	_box(root, Vector3(0.52, 0.055, GRID), Vector3(0, 0.13, 0), Color(0.035, 0.19, 0.24), 0.12, 0.18)
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.16, 0.42, GRID), Vector3(side * 0.42, 0.27, 0), Color(0.52, 0.53, 0.50), 0.0, 0.88)
	for z in [-1.5, -0.75, 0.0, 0.75, 1.5]:
		_box(root, Vector3(0.86, 0.035, 0.07), Vector3(0, 0.50, z), Color(0.24, 0.26, 0.26), 0.5, 0.45)

func _build_canal(root: Node3D, kind: String = "canal") -> void:
	# Modular canal pieces with matching bed, water and embankments. Widths
	# are deliberately distinct so players can choose a boat-sized channel.
	var water_width := 2.85
	if kind in ["canal_narrow", "canal_x_narrow"]:
		water_width = 2.05
	elif kind in ["canal_wide", "canal_x_wide"]:
		water_width = 4.35
	var bank_width := water_width + 1.15
	_box(root, Vector3(bank_width, 0.28, GRID), Vector3(0, -0.34, 0), Color(0.38, 0.32, 0.23), 0.0, 0.98)
	_box(root, Vector3(water_width, 0.12, GRID), Vector3(0, 0.10, 0), Color(0.035, 0.34, 0.52), 0.18, 0.12)
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.58, 0.42, GRID), Vector3(side * (water_width * 0.5 + 0.29), 0.02, 0), Color(0.48, 0.40, 0.28), 0.0, 0.96)
		_box(root, Vector3(0.10, 0.32, GRID), Vector3(side * (water_width * 0.5 + 0.08), 0.10, 0), Color(0.42, 0.43, 0.40), 0.0, 0.9)

func _build_canal_connector(root: Node3D, kind: String) -> void:
	# Purpose-built modular elbow/T junction. Each arm overlaps the central
	# basin so the water surface and excavated bed remain continuous.
	var width := 2.85
	var bank := width + 0.65
	_box(root, Vector3(bank, 0.28, bank), Vector3(0, -0.34, 0), Color(0.38, 0.32, 0.23), 0.0, 0.98)
	_box(root, Vector3(width, 0.12, width), Vector3(0, 0.10, 0), Color(0.035, 0.34, 0.52), 0.18, 0.12)
	var directions: Array[Vector2i] = []
	match kind:
		"canal_corner_ne": directions = [Vector2i.RIGHT, Vector2i.UP]
		"canal_corner_se": directions = [Vector2i.RIGHT, Vector2i.DOWN]
		"canal_corner_sw": directions = [Vector2i.LEFT, Vector2i.DOWN]
		"canal_corner_nw": directions = [Vector2i.LEFT, Vector2i.UP]
		"canal_junction_t": directions = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]
	for direction in directions:
		var horizontal := direction.x != 0
		# Reach just beyond the cell boundary so the arm overlaps the next straight tile.
		var length := GRID * 0.5 + 0.5
		var center := Vector3(float(direction.x) * GRID * 0.25, 0.10, float(direction.y) * GRID * 0.25)
		var water_size := Vector3(length, 0.12, width) if horizontal else Vector3(width, 0.12, length)
		var bed_size := Vector3(length + 0.65, 0.28, bank) if horizontal else Vector3(bank, 0.28, length + 0.65)
		_box(root, bed_size, Vector3(center.x, -0.34, center.z), Color(0.38, 0.32, 0.23), 0.0, 0.98)
		_box(root, water_size, center, Color(0.035, 0.34, 0.52), 0.18, 0.12)
		var side := Vector3(0.0, 0.02, width * 0.5 + 0.29) if horizontal else Vector3(width * 0.5 + 0.29, 0.02, 0.0)
		var bank_size := Vector3(length + 0.65, 0.42, 0.58) if horizontal else Vector3(0.58, 0.42, length + 0.65)
		_box(root, bank_size, center + side, Color(0.48, 0.40, 0.28), 0.0, 0.96)
		_box(root, bank_size, center - side, Color(0.48, 0.40, 0.28), 0.0, 0.96)

func _build_bridge(root: Node3D) -> void:
	# Repeatable reinforced concrete bridge deck with continuous edge barriers,
	# visible bearings and deep piers that reach down towards the valley floor.
	var concrete := _material(Color(0.39, 0.42, 0.43), 0.12, 0.82)
	var barrier := _material(Color(0.68, 0.70, 0.69), 0.18, 0.66)
	_box_material(root, Vector3(GRID, 0.34, GRID), Vector3(0, 0.68, 0), concrete)
	_box_material(root, Vector3(GRID, 0.12, 0.28), Vector3(0, 0.94, -1.84), barrier)
	_box_material(root, Vector3(GRID, 0.12, 0.28), Vector3(0, 0.94, 1.84), barrier)
	for x in [-1.35, 1.35]:
		for z in [-1.35, 1.35]:
			_box_material(root, Vector3(0.52, 2.8, 0.52), Vector3(x, -0.78, z), concrete)
	_box(root, Vector3(0.12, 0.025, GRID), Vector3(0, 0.87, 0), Color(0.96, 0.78, 0.18))
	for x in [-1.55, 1.55]:
		_box(root, Vector3(0.10, 0.10, GRID), Vector3(x, 1.08, 0), Color(0.88, 0.89, 0.86))

func _build_station(root: Node3D) -> void:
	# Modern elevated concourse with a long covered platform beside the through track.
	var concrete := _material(Color(0.58, 0.61, 0.62), 0.12, 0.82)
	var dark_metal := _material(Color(0.10, 0.16, 0.21), 0.72, 0.28)
	var glazing := _material(Color(0.055, 0.22, 0.30, 0.72), 0.35, 0.12)
	glazing.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_box_material(root, Vector3(7.4, 0.30, 18.0), Vector3(3.25, 0.35, 0.0), concrete)
	_box_material(root, Vector3(7.1, 0.12, 18.0), Vector3(3.25, 0.56, 0.0), _material(Color(0.28, 0.31, 0.32), 0.1, 0.92))
	# Platform edge safety strip and tactile warning tiles.
	_box(root, Vector3(0.24, 0.035, 17.4), Vector3(-0.42, 0.75, 0.0), Color(0.96, 0.72, 0.12))
	for z in range(-8, 9, 2):
		_box(root, Vector3(0.38, 0.045, 0.72), Vector3(-0.12, 0.77, float(z)), Color(0.88, 0.84, 0.66))
	# Glass passenger concourse, roof canopy, columns and LED information board.
	_box_material(root, Vector3(4.8, 2.4, 6.0), Vector3(5.0, 1.85, -5.2), glazing)
	_box_material(root, Vector3(5.2, 0.24, 6.5), Vector3(5.0, 3.18, -5.2), dark_metal)
	for x in [1.0, 5.4]:
		for z in [-8.0, -1.0, 7.0]:
			_box_material(root, Vector3(0.16, 3.0, 0.16), Vector3(x, 1.95, z), dark_metal)
	_box_material(root, Vector3(7.8, 0.22, 18.8), Vector3(3.25, 3.52, 0.0), dark_metal)
	_box(root, Vector3(3.8, 0.58, 0.10), Vector3(5.0, 2.25, -2.0), Color(0.025, 0.12, 0.19))
	_box(root, Vector3(3.2, 0.28, 0.08), Vector3(5.0, 2.28, -1.92), Color(0.12, 0.78, 0.88), 0.0, 0.25)
	_box(root, Vector3(0.8, 0.42, 0.12), Vector3(3.25, 4.02, -9.35), Color(0.02, 0.10, 0.16))
	_box(root, Vector3(0.58, 0.18, 0.14), Vector3(3.25, 4.04, -9.26), Color(0.95, 0.76, 0.18))
	_build_rail(root)

func _create_canal_boat() -> void:
	var boat := Node3D.new()
	boat.name = "CanalMotorBoat"
	boat.position = Vector3(-43.0, 0.18, 40.0)
	boat.set_meta("canal_boat", true)
	boat.set_meta("vessel_beam", 0.9)
	boat.set_meta("water_route_index", 0)
	boat.set_meta("water_route_direction", 1)
	_box(boat, Vector3(2.65, 0.34, 1.05), Vector3.ZERO, Color(0.055, 0.12, 0.17), 0.22, 0.28)
	_box(boat, Vector3(1.35, 0.58, 0.82), Vector3(-0.18, 0.42, 0), Color(0.82, 0.83, 0.78), 0.15, 0.35)
	_box(boat, Vector3(0.94, 0.30, 0.86), Vector3(-0.18, 0.50, 0), Color(0.035, 0.16, 0.23), 0.25, 0.12)
	_box(boat, Vector3(0.20, 0.28, 0.22), Vector3(0.78, 0.40, 0), Color(0.78, 0.12, 0.06), 0.12, 0.42)
	city_items.add_child(boat)
	ships.append(boat)
	_refresh_port_water_routes()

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
	var ship := Node3D.new()
	ship.name = "HarborShip"
	ship.position = Vector3(0, 0.22, -1.15)
	var ship_path := "res://assets/models/maritime/vessel.cargo.glb"
	if ResourceLoader.exists(ship_path):
		var ship_scene := load(ship_path) as PackedScene
		if ship_scene:
			ship.add_child(ship_scene.instantiate())
			ship.scale = Vector3.ONE * 0.025
			_enhance_model_materials(ship)
	if ship.get_child_count() == 0:
		_box(ship, Vector3(1.65, 0.28, 0.58), Vector3.ZERO, Color(0.12, 0.18, 0.23), 0.25, 0.3)
		_box(ship, Vector3(0.62, 0.48, 0.48), Vector3(-0.22, 0.34, 0), Color(0.86, 0.86, 0.80))
		_box(ship, Vector3(0.72, 0.08, 0.54), Vector3(-0.2, 0.62, 0), Color(0.82, 0.24, 0.12))
	root.add_child(ship)
	ships.append(ship)
	var ferry := Node3D.new()
	ferry.name = "ModernPassengerFerry"
	ferry.position = Vector3(-1.0, 0.25, 0.28)
	ferry.scale = Vector3(0.48, 0.48, 0.48)
	_load_port_vessel(ferry, "res://assets/models/maritime/vessel.liner.glb", 0.02, "ferry")
	root.add_child(ferry)
	ships.append(ferry)
	var tug := Node3D.new()
	tug.name = "HarborTugboat"
	tug.position = Vector3(1.1, 0.20, 0.48)
	tug.scale = Vector3(0.32, 0.32, 0.32)
	_load_port_vessel(tug, "res://assets/models/maritime/vessel.tug.glb", 0.05, "tug")
	root.add_child(tug)
	ships.append(tug)
	var berth_suffix := str(roundi(root.position.x)) + "_" + str(roundi(root.position.z))
	ship.set_meta("port_vessel_id", "cargo_ship_" + berth_suffix)
	ferry.set_meta("port_vessel_id", "ferry_" + berth_suffix)
	ship.set_meta("vessel_beam", 1.15)
	ferry.set_meta("vessel_beam", 0.82)
	tug.set_meta("vessel_beam", 0.68)
	port_state = PortOperations.add_berth(port_state, "cargo_" + berth_suffix, "cargo")
	port_state = PortOperations.add_berth(port_state, "ferry_" + berth_suffix, "passenger")
	port_state = PortOperations.dock_vessel(port_state, "cargo_ship_" + berth_suffix, "cargo", "cargo_" + berth_suffix, 60)
	var ferry_id := "ferry_" + berth_suffix
	var ferry_registered := false
	for vessel_data in port_state.get("vessels", []):
		if str(vessel_data.get("id", "")) == ferry_id:
			ferry_registered = true
			break
	if not ferry_registered:
		port_state = PortOperations.queue_passengers(port_state, 18)
	port_state = PortOperations.dock_vessel(port_state, ferry_id, "ferry", ferry_id, 40)
	_refresh_port_water_routes()



func _register_port_facility(kind: String, point: Vector3) -> void:
	var facility_id := kind + "_" + _cell_key(point)
	port_state = PortOperations.add_facility(port_state, facility_id, kind)
	var berth_id := ""
	var berth_type := ""
	match kind:
		"container_terminal":
			berth_id = "cargo_" + facility_id
			berth_type = "cargo"
		"ferry_terminal":
			berth_id = "passenger_" + facility_id
			berth_type = "passenger"
		"marina", "tugboat_depot", "coast_guard", "shipyard":
			berth_id = "service_" + facility_id
			berth_type = "service"
	if not berth_id.is_empty():
		port_state = PortOperations.add_berth(port_state, berth_id, berth_type)

func _dispatch_ready_port_vessels() -> void:
	var dispatched := 0
	for vessel in port_state.get("vessels", []):
		if str(vessel.get("status", "")) == "ready_to_depart":
			port_state = PortOperations.depart(port_state, str(vessel.get("id", "")))
			dispatched += 1
	_save_city(false)
	_set_status("PORT OPERATIONS: %d vessel(s) dispatched; berth turnaround is running." % dispatched if dispatched > 0 else "PORT OPERATIONS: no vessel is ready to depart yet.")

func _queue_port_passengers() -> void:
	port_state = PortOperations.queue_passengers(port_state, 24)
	_save_city(false)
	_set_status("PORT OPERATIONS: 24 passengers added to the ferry queue.")


func _refresh_port_water_routes() -> void:
	if waterway_network.size() < 2:
		return
	for ship in ships:
		if not is_instance_valid(ship):
			continue
		var canal_boat := bool(ship.get_meta("canal_boat", false))
		if not canal_boat and not ship.has_meta("port_vessel_id"):
			continue
		ship.set_meta("water_home_position", ship.global_position)
		var start_key := WaterwayRouter.nearest_key(waterway_network, ship.global_position)
		if start_key.is_empty() or (not canal_boat and ship.global_position.distance_to(waterway_network[start_key]) > GRID * 2.5):
			ship.remove_meta("water_route")
			continue
		if canal_boat:
			ship.global_position = waterway_network[start_key]
		var vessel_beam := float(ship.get_meta("vessel_beam", 1.0))
		var end_key := WaterwayRouter.farthest_reachable_key(waterway_network, start_key)
		var route_keys := WaterwayRouter.find_path(waterway_network, start_key, end_key)
		if route_keys.size() < 2 or not _waterway_path_fits(route_keys, vessel_beam):
			ship.remove_meta("water_route")
			continue
		var route: Array[Vector3] = []
		for route_key in route_keys:
			route.append(waterway_network[route_key])
		# Verify the channel reaches the berth through a real, aligned approach leg.
		var berth_approach: Array[Vector3] = route.duplicate()
		berth_approach.reverse()
		if not WaterwayRouter.has_berth_approach(berth_approach, route[0], route[0] - route[1], GRID * 0.65, 35.0):
			ship.remove_meta("water_route")
			continue
		ship.set_meta("water_route", route)
		ship.set_meta("water_route_index", 0)
		ship.set_meta("water_route_direction", 1)

func _canal_water_width(kind: String) -> float:
	match kind:
		"canal_narrow", "canal_x_narrow": return 2.05
		"canal_wide", "canal_x_wide": return 4.35
		_: return 2.85

func _waterway_path_fits(route_keys: Array, vessel_beam: float) -> bool:
	return WaterwayRouter.path_has_width_clearance(route_keys, waterway_widths, vessel_beam, 0.45)

func _plan_waterway_route(start: Vector3, destination: Vector3) -> Array[Vector3]:
	var route: Array[Vector3] = []
	if waterway_network.size() < 2:
		return route
	var start_key := WaterwayRouter.nearest_key(waterway_network, start)
	var destination_key := WaterwayRouter.nearest_key(waterway_network, destination)
	if start_key.is_empty() or destination_key.is_empty():
		return route
	if start.distance_to(waterway_network[start_key]) > GRID * 2.5 or destination.distance_to(waterway_network[destination_key]) > GRID * 2.5:
		return route
	var route_keys := WaterwayRouter.find_path(waterway_network, start_key, destination_key)
	if not _waterway_path_fits(route_keys, 1.0):
		return route
	for key in route_keys:
		route.append(waterway_network[key])
	return route

func _build_port_facility(root: Node3D, kind: String) -> void:
	var concrete := _material(Color(0.48, 0.51, 0.52), 0.05, 0.88)
	var steel := _material(Color(0.14, 0.19, 0.23), 0.78, 0.34)
	var glass := _material(Color(0.055, 0.22, 0.30, 0.88), 0.22, 0.16)
	var safety := _material(Color(0.92, 0.48, 0.08), 0.18, 0.48)
	var white := _material(Color(0.78, 0.82, 0.82), 0.08, 0.62)
	_box_material(root, Vector3(3.9, 0.22, 3.9), Vector3(0, 0.11, 0), concrete)
	match kind:
		"port_authority":
			_box_material(root, Vector3(3.35, 1.85, 2.8), Vector3(0, 1.08, 0), white)
			_box_material(root, Vector3(3.42, 0.18, 2.9), Vector3(0, 2.06, 0), steel)
			for x in [-1.15, -0.38, 0.38, 1.15]:
				_box_material(root, Vector3(0.52, 1.05, 0.06), Vector3(x, 1.30, -1.43), glass)
			_box_material(root, Vector3(0.12, 2.2, 0.12), Vector3(1.52, 3.0, 1.1), steel)
			_box_material(root, Vector3(1.1, 0.08, 0.08), Vector3(1.52, 4.05, 1.1), safety)
		"container_terminal":
			_box_material(root, Vector3(3.55, 1.45, 2.25), Vector3(0, 0.95, 0), white)
			_box_material(root, Vector3(3.7, 0.16, 2.4), Vector3(0, 1.76, 0), steel)
			for x in [-1.15, 0.0, 1.15]:
				_box_material(root, Vector3(0.92, 0.78, 0.82), Vector3(x, 0.62, 1.35), _material(Color(0.72, 0.20, 0.10) if x < 0 else (Color(0.12, 0.34, 0.55) if x > 0 else Color(0.78, 0.58, 0.12)), 0.12, 0.72))
			_box_material(root, Vector3(0.10, 2.8, 0.10), Vector3(-1.72, 1.55, -1.0), steel)
			_box_material(root, Vector3(0.10, 2.8, 0.10), Vector3(1.72, 1.55, -1.0), steel)
			_box_material(root, Vector3(3.5, 0.10, 0.10), Vector3(0, 2.92, -1.0), safety)
		"port_warehouse", "port_cold_storage":
			_box_material(root, Vector3(3.55, 1.55, 2.8), Vector3(0, 0.98, 0), white)
			_box_material(root, Vector3(3.72, 0.16, 2.95), Vector3(0, 1.82, 0), steel)
			for x in [-1.1, 0.0, 1.1]:
				_box_material(root, Vector3(0.78, 1.05, 0.08), Vector3(x, 0.82, -1.44), glass if kind == "port_cold_storage" else steel)
			if kind == "port_cold_storage":
				for x in [-1.1, 1.1]:
					_box_material(root, Vector3(0.55, 0.38, 0.55), Vector3(x, 2.08, 0.72), steel)
					_box_material(root, Vector3(0.35, 0.10, 0.35), Vector3(x, 2.32, 0.72), white)
		"ferry_terminal":
			_box_material(root, Vector3(3.5, 1.35, 2.0), Vector3(0, 0.85, 0), glass)
			_box_material(root, Vector3(3.9, 0.18, 2.4), Vector3(0, 1.62, 0), steel)
			for x in [-1.55, 1.55]:
				_box_material(root, Vector3(0.12, 2.3, 0.12), Vector3(x, 1.25, 0.0), steel)
			_box_material(root, Vector3(3.7, 0.12, 1.1), Vector3(0, 0.32, 1.42), concrete)
			_box_material(root, Vector3(3.3, 0.06, 0.12), Vector3(0, 0.38, 1.95), safety)
		"shipyard":
			_box_material(root, Vector3(3.7, 0.14, 3.5), Vector3(0, 0.22, 0), steel)
			for x in [-1.4, 1.4]:
				_box_material(root, Vector3(0.16, 2.5, 0.16), Vector3(x, 1.35, -0.8), safety)
				_box_material(root, Vector3(0.16, 2.5, 0.16), Vector3(x, 1.35, 0.8), safety)
			_box_material(root, Vector3(3.0, 0.18, 0.18), Vector3(0, 2.62, 0), steel)
			_box_material(root, Vector3(1.5, 0.48, 0.65), Vector3(0, 0.55, 0), _material(Color(0.08, 0.18, 0.25), 0.35, 0.34))
		"coast_guard":
			_box_material(root, Vector3(3.1, 1.25, 2.7), Vector3(0, 0.82, 0), white)
			_box_material(root, Vector3(1.25, 1.0, 1.15), Vector3(0.82, 1.95, 0.45), glass)
			_box_material(root, Vector3(1.5, 0.12, 1.4), Vector3(0.82, 2.52, 0.45), safety)
			_box_material(root, Vector3(0.08, 1.25, 0.08), Vector3(1.25, 3.18, 0.45), steel)
			var patrol := Node3D.new()
			patrol.position = Vector3(0.0, 0.18, 1.2)
			_load_port_vessel(patrol, "res://assets/models/maritime/vessel.motorboat.glb", 0.18, "patrol")
			root.add_child(patrol)
		"tugboat_depot":
			_box_material(root, Vector3(3.2, 1.25, 2.8), Vector3(0, 0.82, 0), white)
			_box_material(root, Vector3(3.5, 0.16, 3.0), Vector3(0, 1.52, 0), steel)
			_build_port_vessel(root, "tug")
		"marina":
			for z in [-1.25, 0.0, 1.25]:
				_box_material(root, Vector3(0.72, 0.18, 1.0), Vector3(0, 0.35, z), _material(Color(0.43, 0.35, 0.24), 0.0, 0.84))
				for x in [-0.38, 0.38]:
					_box_material(root, Vector3(0.08, 0.5, 0.08), Vector3(x, 0.60, z), steel)
			var yacht := Node3D.new()
			yacht.position = Vector3(0.9, 0.28, 0.0)
			_load_port_vessel(yacht, "res://assets/models/maritime/vessel.sailboat.glb", 0.12, "yacht")
			root.add_child(yacht)
			var water_taxi := Node3D.new()
			water_taxi.position = Vector3(-0.9, 0.25, 0.9)
			_load_port_vessel(water_taxi, "res://assets/models/maritime/vessel.motorboat.glb", 0.18, "patrol")
			root.add_child(water_taxi)

func _load_port_vessel(root: Node3D, asset_path: String, model_scale: float, fallback_type: String) -> void:
	if ResourceLoader.exists(asset_path):
		var packed := load(asset_path) as PackedScene
		if packed:
			root.add_child(packed.instantiate())
			root.scale = Vector3.ONE * model_scale
			_enhance_model_materials(root)
			if port_hull_orm_cache == null:
				port_hull_orm_cache = PBRMaterialLibrary.create_orm_texture("hull_paint", 96, 73)
			if port_hull_normal_cache == null:
				port_hull_normal_cache = PBRMaterialLibrary.create_normal_texture(96, 79, 0.22)
			_apply_port_vessel_pbr(root, port_hull_normal_cache, port_hull_orm_cache)
			return
	_build_port_vessel(root, fallback_type)

func _apply_port_vessel_pbr(node: Node, normal_map: Texture2D, orm_map: Texture2D) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			for surface_index in mesh_instance.mesh.get_surface_count():
				var source_material := mesh_instance.get_active_material(surface_index)
				if source_material is StandardMaterial3D:
					var tuned := (source_material as StandardMaterial3D).duplicate() as StandardMaterial3D
					tuned.roughness = clampf(tuned.roughness, 0.28, 0.86)
					tuned.metallic = clampf(tuned.metallic, 0.0, 0.72)
					PBRMaterialLibrary.apply_texture_maps(tuned, null, normal_map, orm_map, 0.22)
					mesh_instance.set_surface_override_material(surface_index, tuned)
	for child in node.get_children():
		_apply_port_vessel_pbr(child, normal_map, orm_map)

func _build_port_vessel(root: Node3D, vessel_type: String) -> void:
	var hull_color := Color(0.035, 0.16, 0.22)
	var cabin_color := Color(0.82, 0.86, 0.84)
	var accent := Color(0.92, 0.28, 0.08)
	var length := 2.7
	var width := 0.95
	if vessel_type == "ferry":
		length = 3.55
		width = 1.28
		hull_color = Color(0.045, 0.20, 0.34)
	elif vessel_type == "yacht":
		length = 2.5
		width = 0.82
		hull_color = Color(0.92, 0.92, 0.88)
		accent = Color(0.08, 0.30, 0.48)
	elif vessel_type == "patrol":
		length = 2.4
		width = 0.82
		hull_color = Color(0.08, 0.18, 0.26)
	elif vessel_type == "tug":
		length = 2.2
		width = 1.05
		accent = Color(0.95, 0.62, 0.08)
	_box(root, Vector3(length, 0.34, width), Vector3.ZERO, hull_color, 0.25, 0.34)
	_box(root, Vector3(length * 0.48, 0.54, width * 0.72), Vector3(-length * 0.12, 0.40, 0), cabin_color, 0.08, 0.48)
	_box(root, Vector3(length * 0.40, 0.27, width * 0.74), Vector3(-length * 0.12, 0.50, 0), Color(0.045, 0.18, 0.25), 0.18, 0.16)
	_box_material(root, Vector3(0.16, 0.28, 0.16), Vector3(-length * 0.38, 0.78, 0), _material(Color(0.14, 0.18, 0.20), 0.72, 0.32))
	_box_material(root, Vector3(length * 0.22, 0.10, width * 0.72), Vector3(length * 0.28, 0.22, 0), _material(accent, 0.22, 0.38))
	for side in [-1.0, 1.0]:
		_box_material(root, Vector3(0.08, 0.10, 0.08), Vector3(length * 0.38, 0.28, side * width * 0.34), _material(Color(1.0, 0.82, 0.48), 0.0, 0.24))

func _build_building(root: Node3D, floors: int, paint: Color, style: String) -> void:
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
		asset_path = residential_variants[randi_range(0, residential_variants.size() - 1)]
	elif style == "shop":
		asset_path = "res://assets/models/buildings/commercial.glb"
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
			var finish_height := float(floors) * 2.35
			_add_modern_building_finish(root, style, paint, finish_height)
			if floors >= 7 or style == "tower":
				_add_tower_glazing(root, finish_height)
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
				var relative_transform := model.global_transform.affine_inverse() * mesh_node.global_transform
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
				var local_transform := root.global_transform.affine_inverse() * mesh_node.global_transform
				var bounds := local_transform * mesh_node.get_aabb()
				lowest_y = minf(lowest_y, bounds.position.y)
		for child in current.get_children():
			pending.append(child)
	if is_finite(lowest_y):
		model.position.y += 0.20 - lowest_y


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

func _material(color: Color, metallic := 0.0, roughness := 0.72) -> StandardMaterial3D:
	var mat := PBRMaterialLibrary.create_material("concrete", color)
	PBRMaterialLibrary.apply_response(mat, metallic, roughness)
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(1.8, 1.8, 1.8)
	if roughness >= 0.65 and metallic < 0.2:
		var texture_key := color.to_html(false)
		if not surface_texture_cache.has(texture_key):
			var pixels := Image.create(96, 96, false, Image.FORMAT_RGBA8)
			var noise := FastNoiseLite.new()
			noise.seed = absi(hash(texture_key))
			noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
			noise.frequency = 0.075
			noise.fractal_octaves = 3
			noise.fractal_gain = 0.48
			for py in 96:
				for px in 96:
					var broad := noise.get_noise_2d(float(px), float(py))
					var fine := noise.get_noise_2d(float(px) * 2.7, float(py) * 2.7)
					var grain := clampf(0.88 + broad * 0.11 + fine * 0.045, 0.68, 1.08)
					pixels.set_pixel(px, py, Color(grain, grain, grain, 1.0))
			surface_texture_cache[texture_key] = ImageTexture.create_from_image(pixels)
		mat.albedo_texture = surface_texture_cache[texture_key]
	return mat

func _enhance_model_materials(node: Node) -> void:
	# Preserve imported textures while tuning physically based response for
	# consistent daylight and night lighting across the imported GLB library.
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			for surface_index in mesh_instance.mesh.get_surface_count():
				var source_material := mesh_instance.get_active_material(surface_index)
				if source_material is StandardMaterial3D:
					var tuned := (source_material as StandardMaterial3D).duplicate() as StandardMaterial3D
					tuned.roughness = clampf(tuned.roughness, 0.28, 0.94)
					tuned.metallic = clampf(tuned.metallic, 0.0, 0.82)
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
	waterway_network.clear()
	waterway_widths.clear()
	ships.clear()
	_create_starting_roads()
	for entry in placed_items:
		_add_city_item(str(entry.kind), Vector3(float(entry.x), 0, float(entry.z)), false)
		if entry.has("military_instance_id") and city_items.get_child_count() > 0:
			var restored_unit_node := city_items.get_child(city_items.get_child_count() - 1) as Node3D
			if is_instance_valid(restored_unit_node):
				restored_unit_node.set_meta("military_instance_id", str(entry.military_instance_id))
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

func _add_modern_building_finish(root: Node3D, style: String, paint: Color, height: float) -> void:
	var glass := _material(Color(0.08, 0.20, 0.27), 0.38, 0.12)
	var metal := _material(Color(0.22, 0.25, 0.28), 0.72, 0.28)
	var concrete := _material(Color(0.68, 0.68, 0.64), 0.0, 0.88)
	# Finished podium, glazed entrance, facade fins and rooftop equipment.
	_box_material(root, Vector3(3.82, 0.12, 3.82), Vector3(0, 0.23, 0), concrete)
	_box_material(root, Vector3(1.18, 1.72, 0.08), Vector3(0, 1.02, -1.94), glass)
	_box_material(root, Vector3(1.38, 0.10, 0.10), Vector3(0, 1.92, -1.94), metal)
	if style == "tower":
		for x in [-1.72, -0.88, 0.0, 0.88, 1.72]:
			_box_material(root, Vector3(0.045, height * 0.92, 0.06), Vector3(x, height * 0.50 + 0.30, -1.88), metal)
		_box_material(root, Vector3(3.92, 0.18, 3.92), Vector3(0, height + 0.34, 0), metal)
		for x in [-1.15, 1.15]:
			_box_material(root, Vector3(0.65, 0.22, 0.65), Vector3(x, height + 0.54, 0.65), concrete)
	elif style == "factory":
		for x in [-1.2, 1.2]:
			_box_material(root, Vector3(0.18, 2.2, 0.18), Vector3(x, 1.35, -1.70), metal)
		_box_material(root, Vector3(1.10, 0.28, 1.10), Vector3(0.9, height + 0.55, 0.8), metal)
	else:
		for floor_index in range(maxi(1, int(height / 2.35))):
			var y := 0.70 + float(floor_index) * 2.35
			for x in [-1.05, 1.05]:
				_box_material(root, Vector3(0.72, 0.92, 0.07), Vector3(x, y, -1.90), glass)
				_box_material(root, Vector3(0.80, 0.07, 0.18), Vector3(x, y - 0.52, -1.96), metal)
		_box_material(root, Vector3(0.82, 0.22, 0.82), Vector3(1.28, height + 0.52, 1.18), concrete)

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
	for index in vehicle_paths.size():
		var vehicle := Node3D.new()
		vehicle.name = "TrafficVehicle_%02d_%s" % [index + 1, "Truck" if index < 8 else "RoadUser"]
		# Keep the heavy fleet visible on the main east-west avenue at launch;
		# cars and service vehicles use the north-south avenue. Both are real road tiles.
		var start_key := ""
		if index < 8:
			start_key = _cell_key(Vector3(-68.0 + float(index) * 16.0, 0.0, 0.0))
		else:
			start_key = _cell_key(Vector3(0.0, 0.0, -36.0 + float(index - 8) * 4.0))
		if not road_network.has(start_key):
			var slot := int(float(index) * float(road_keys.size()) / float(vehicle_paths.size()))
			start_key = str(road_keys[slot % road_keys.size()])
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
				var relative_transform := model.global_transform.affine_inverse() * mesh_node.global_transform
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
		# Distinct detailed CC0 rail models: metro passenger unit, rail locomotive
		# for freight, and the separately sourced detailed locomotive for express.
		var train_path := "res://assets/models/transit_real/subway_train.glb"
		if index == 1:
			train_path = "res://assets/models/transit_real/train_locomotive.glb"
		elif index == 2:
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
				for coach_index in 3:
					var coach_model := coach_scene.instantiate() as Node3D
					if coach_model:
						coach_model.name = "Coach_%02d" % (coach_index + 1)
						_enhance_model_materials(coach_model)
						_orient_asset_forward_x(coach_model)
						_normalize_train_model(coach_model, 8.0)
						coach_model.position.x = -10.5 * float(coach_index + 1)
						train.add_child(coach_model)
		else:
			push_warning("Train coach asset missing; train will run without the requested ten coaches: " + coach_path)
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
			station_dwell = RailOperations.station_dwell_remaining(station_dwell, delta)
		else:
			station_stop_key = ""
			station_dwell = 0.0
		train.set_meta("station_stop_key", station_stop_key)
		train.set_meta("station_dwell_remaining", station_dwell)
		var a: Vector3 = rail_network[current_key]
		var b: Vector3 = rail_network[next_key] if rail_network.has(next_key) else a
		var direction := (b - a).normalized()
		var speed := 7.0
		var signal_aspect := RailOperations.signal_state(current_key, next_key, str(index), block_occupancy)
		train.set_meta("signal_state", signal_aspect)
		if signal_aspect == "red" or station_dwell > 0.0:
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
		if not road_network.has(next_key) or (route_revision != road_network_revision):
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
			var lateral_gap := absf(separation.dot(Vector3(-direction.z, 0.0, direction.x)))
			# Following-distance rule: brake before the truck/car reaches the vehicle ahead.
			if forward_gap > 0.0 and forward_gap < safe_gap and lateral_gap < 2.4:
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

func _update_military_units(delta: float) -> void:
	var roster: Array = military_state.get("roster", [])
	var order_completed := false
	for index in range(roster.size()):
		var unit: Dictionary = roster[index]
		if str(unit.get("status", "")) != "deployed":
			continue
		var order := str(unit.get("order", "hold"))
		if order not in ["move", "return_to_base"]:
			continue
		var instance_id := str(unit.get("instance_id", ""))
		var unit_node: Node3D
		for candidate in get_tree().get_nodes_in_group("military_units"):
			if candidate is Node3D and str(candidate.get_meta("military_instance_id", "")) == instance_id:
				unit_node = candidate as Node3D
				break
		if not is_instance_valid(unit_node):
			continue
		var target_x := 0.0 if order == "return_to_base" else float(unit.get("target_x", 0.0))
		var target_z := 0.0 if order == "return_to_base" else float(unit.get("target_z", 0.0))
		var target := Vector3(target_x, _terrain_height(target_x, target_z), target_z)
		unit_node.position = unit_node.position.move_toward(target, delta * 4.0)
		unit["x"] = unit_node.position.x
		unit["z"] = unit_node.position.z
		if Vector2(unit_node.position.x, unit_node.position.z).distance_to(Vector2(target_x, target_z)) < 0.45:
			unit["order"] = "hold"
			order_completed = true
		roster[index] = unit
		for placed_index in range(placed_items.size()):
			if str(placed_items[placed_index].get("military_instance_id", "")) == instance_id:
				placed_items[placed_index]["x"] = unit_node.position.x
				placed_items[placed_index]["z"] = unit_node.position.z
	military_state["roster"] = roster
	if order_completed:
		_refresh_military_roster()
		_save_city(false)

func _process(delta: float) -> void:
	_update_military_units(delta)
	_update_traffic(delta)
	_update_trains(delta)
	_animate_city(delta)
	for index in ships.size():
		var ship := ships[index]
		if is_instance_valid(ship):
			if ship.has_meta("canal_boat") and bool(ship.get_meta("canal_boat")):
				var canal_route: Array = ship.get_meta("water_route", [])
				if canal_route.size() >= 2:
					var canal_index := clampi(int(ship.get_meta("water_route_index", 0)), 0, canal_route.size() - 1)
					var canal_target: Vector3 = canal_route[canal_index]
					var canal_current := ship.global_position
					var canal_flat_target := Vector3(canal_target.x, canal_current.y, canal_target.z)
					var canal_movement := canal_flat_target - canal_current
					ship.global_position = canal_current.move_toward(canal_flat_target, delta * 2.8)
					if canal_movement.length_squared() > 0.0001:
						ship.rotation.y = atan2(-canal_movement.z, canal_movement.x)
					if ship.global_position.distance_to(canal_flat_target) < 0.55:
						var canal_direction := int(ship.get_meta("water_route_direction", 1))
						canal_index += canal_direction
						if canal_index < 0 or canal_index >= canal_route.size():
							canal_direction *= -1
							canal_index = clampi(canal_index, 0, canal_route.size() - 1)
						ship.set_meta("water_route_direction", canal_direction)
						ship.set_meta("water_route_index", canal_index)
					ship.global_position.y = canal_target.y + sin(Time.get_ticks_msec() * 0.0018) * 0.035
				else:
					ship.position.y = 0.18 + sin(Time.get_ticks_msec() * 0.0018) * 0.035
			elif ship.has_meta("water_route") and ship.has_meta("port_vessel_id"):
				var vessel_id := str(ship.get_meta("port_vessel_id", ""))
				var vessel_status := "docked"
				for vessel_data in port_state.get("vessels", []):
					if str(vessel_data.get("id", "")) == vessel_id:
						vessel_status = str(vessel_data.get("status", "docked"))
						break
				var home: Vector3 = ship.get_meta("water_home_position", ship.global_position)
				if vessel_status != "underway":
					ship.global_position = home
					ship.global_position.y += sin(Time.get_ticks_msec() * 0.0018 + float(index)) * 0.035
				else:
					var route: Array = ship.get_meta("water_route", [])
					if route.size() >= 2:
						var route_index := clampi(int(ship.get_meta("water_route_index", 0)), 0, route.size() - 1)
						var target: Vector3 = route[route_index]
						var current := ship.global_position
						var flat_target := Vector3(target.x, current.y, target.z)
						var movement := flat_target - current
						var candidate := current.move_toward(flat_target, delta * 2.8)
						var underway_positions: Array[Vector3] = []
						for other in ships:
							if other == ship or not is_instance_valid(other) or not other.has_meta("port_vessel_id"):
								continue
							for other_data in port_state.get("vessels", []):
								if str(other_data.get("id", "")) == str(other.get_meta("port_vessel_id", "")) and str(other_data.get("status", "")) == "underway":
									underway_positions.append(other.global_position)
									break
						var vessel_beam := float(ship.get_meta("vessel_beam", 1.0))
						var target_key := WaterwayRouter.nearest_key(waterway_network, target)
						var target_width := float(waterway_widths.get(target_key, 0.0))
						var blocked := not WaterwayRouter.has_clearance(candidate, underway_positions, maxf(2.2, vessel_beam + 0.9))
						blocked = blocked or not WaterwayRouter.has_width_clearance(vessel_beam, target_width, 0.45)
						if not blocked:
							ship.global_position = candidate
							if movement.length_squared() > 0.0001:
								ship.rotation.y = atan2(-movement.z, movement.x)
						if ship.global_position.distance_to(flat_target) < 0.55:
							var direction := int(ship.get_meta("water_route_direction", 1))
							route_index += direction
							if route_index < 0 or route_index >= route.size():
								direction *= -1
								route_index = clampi(route_index, 0, route.size() - 1)
							ship.set_meta("water_route_direction", direction)
							ship.set_meta("water_route_index", route_index)
						ship.global_position.y = target.y + sin(Time.get_ticks_msec() * 0.0018 + float(index)) * 0.035
			else:
				ship.position.y = 0.22 + sin(Time.get_ticks_msec() * 0.0018 + float(index)) * 0.045
				ship.rotation.y = sin(Time.get_ticks_msec() * 0.0007 + float(index)) * 0.035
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
		income_per_minute = int((shops * 90 + factories * 130 + employed_citizens * 25) * tax_multiplier)
		var road_cost := _count_kind("road") * 4 + _count_kind("road_2lane") * 6 + _count_kind("road_4lane") * 10 + _count_kind("dirt_road") * 2
		var transit_cost := _count_kind("rail") * 8 + _count_kind("station") * 35 + _count_kind("bus_stop") * 12 + (BusTransit.operating_cost(bus_routes[0], 1) if not bus_routes.is_empty() else 0)
		# _count_kind() already includes upgraded equivalents (hospital, campus,
		# wind turbine, water tower and sewage plant), so count each service once.
		var utility_cost := _count_kind("power") * 55 + _count_kind("water") * 38 + _count_kind("waste") * 42 + _count_kind("sewer") * 3 + _count_kind("water_pipe") * 2
		var public_service_cost := _count_kind("clinic") * 28 + _count_kind("school") * 24 + _count_kind("police") * 30 + _count_kind("fire_station") * 32
		var port_upkeep := _count_kind("harbor") * 25 + _count_kind("port_authority") * 18 + _count_kind("container_terminal") * 35 + _count_kind("port_warehouse") * 12 + _count_kind("port_cold_storage") * 25 + _count_kind("ferry_terminal") * 30 + _count_kind("shipyard") * 40 + _count_kind("coast_guard") * 22 + _count_kind("tugboat_depot") * 16 + _count_kind("marina") * 8
		expenses_per_minute = road_cost + transit_cost + utility_cost + public_service_cost + port_upkeep
		money += income_per_minute - expenses_per_minute
		_refresh_stats()
	port_simulation_elapsed += delta
	if port_simulation_elapsed >= 1.0:
		port_simulation_elapsed = 0.0
		var previous_port_income := int(port_state.get("cargo_revenue", 0)) + int(port_state.get("passenger_revenue", 0))
		var previous_deliveries := int(port_state.get("cargo_deliveries", 0))
		port_state = PortOperations.advance(port_state, 1.0)
		var current_port_income := int(port_state.get("cargo_revenue", 0)) + int(port_state.get("passenger_revenue", 0))
		var income_delta := current_port_income - previous_port_income
		freight_deliveries += int(port_state.get("cargo_deliveries", 0)) - previous_deliveries
		if income_delta > 0:
			money += income_delta
			_refresh_stats()
			_set_status("PORT LOGISTICS: +%d coins • cargo stock %d • passengers waiting %d" % [income_delta, int(port_state.get("cargo_stock", 0)), int(port_state.get("passengers_waiting", 0))])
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
	var count := 0
	for entry in placed_items:
		if str(entry.kind) in accepted:
			count += 1
	return count

func _update_city_services() -> void:
	var homes := _count_kind("residential")
	var population_capacity := homes * 12
	if homes == 0:
		population = 0
	else:
		population = clampi(population, 0, population_capacity)
	var people := population
	# Model a realistic working-age share: children and non-working residents
	# are not incorrectly counted as unemployed job seekers.
	var workforce := int(ceil(float(people) * 0.58))
	jobs_available = _count_kind("commercial") * 8 + _count_kind("industrial") * 18
	employed_citizens = mini(workforce, jobs_available)
	unemployed_citizens = maxi(0, workforce - employed_citizens)
	employment_coverage = 100 if workforce == 0 else mini(100, int(float(employed_citizens) / float(workforce) * 100.0))
	var power_capacity := _count_kind("power") * 120
	var water_capacity := _count_kind("water") * 120
	var connected_water_homes := _count_connected_homes("water_pipe", "water")
	var connected_sewer_homes := _count_connected_homes("sewer", "waste")
	var water_network_score := 100 if homes == 0 else mini(100, int(float(connected_water_homes) / float(homes) * 100.0))
	var sewer_network_score := 100 if homes == 0 else mini(100, int(float(connected_sewer_homes) / float(homes) * 100.0))
	var health_capacity := _count_kind("clinic") * 100
	var school_capacity := _count_kind("school") * 100
	var police_capacity := _count_kind("police") * 120
	var fire_capacity := _count_kind("fire_station") * 120
	var waste_capacity := _count_kind("waste") * 120
	power_coverage = 100 if people == 0 else mini(100, int(float(power_capacity) / float(people) * 100.0))
	water_coverage = 100 if people == 0 else mini(100, mini(int(float(water_capacity) / float(people) * 100.0), water_network_score))
	sewer_coverage = sewer_network_score
	transit_coverage = _count_transit_connected_homes() if homes > 0 else 100
	var scores: Array[int] = [power_coverage, water_coverage, sewer_network_score]
	if people > 0:
		scores.append(employment_coverage)
		scores.append(transit_coverage)
		scores.append(mini(100, int(float(health_capacity) / float(people) * 100.0)))
		scores.append(mini(100, int(float(school_capacity) / float(people) * 100.0)))
		scores.append(mini(100, int(float(police_capacity) / float(people) * 100.0)))
		scores.append(mini(100, int(float(fire_capacity) / float(people) * 100.0)))
		scores.append(mini(100, int(float(waste_capacity) / float(people) * 100.0)))
	var total_score := 0
	for score in scores:
		total_score += score
	city_happiness = int(float(total_score) / float(scores.size()))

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

func _refresh_stats() -> void:
	_update_city_services()
	if service_label:
		service_label.text = "POWER %d%% | WATER %d%% | SEWER %d%% | TRANSIT %d%% | HEALTH %d%% | SCHOOL %d%% | SAFETY %d%% | WASTE %d%% | HAPPINESS %d%%" % [power_coverage, water_coverage, sewer_coverage, transit_coverage, mini(100, int(float(_count_kind("clinic") * 100) / float(maxi(1, population)))), mini(100, int(float(_count_kind("school") * 100) / float(maxi(1, population)))), mini(100, int(float(_count_kind("police") * 120) / float(maxi(1, population)))), mini(100, int(float(_count_kind("waste") * 120) / float(maxi(1, population)))), city_happiness]
	if money_label:
		money_label.text = "  COINS: " + str(money) + "  |  TAX +%d/min  |  UPKEEP -%d/min" % [income_per_minute, expenses_per_minute]
	if population_label:
		population_label.text = "  PEOPLE: %d | JOBS: %d/%d | JOBLESS: %d" % [population, employed_citizens, jobs_available, unemployed_citizens]
	var happiness_node := find_child("HappinessStatus", true, false)
	if happiness_node is Label:
		happiness_node.text = "HAPPINESS " + str(city_happiness) + "%"
	var port_status_node := find_child("PortOperationsStatus", true, false)
	if port_status_node is Label:
		var occupied_berths := 0
		for berth in port_state.get("berths", []):
			if not str(berth.get("occupied_by", "")).is_empty():
				occupied_berths += 1
		var vessels_docked := 0
		var vessels_underway := 0
		for vessel in port_state.get("vessels", []):
			if str(vessel.get("status", "")) == "underway":
				vessels_underway += 1
			else:
				vessels_docked += 1
		var storage_capacity := int(port_state.get("cargo_capacity", 0))
		var storage_text := str(port_state.get("cargo_stock", 0)) + "/" + (str(storage_capacity) if storage_capacity > 0 else "∞")
		port_status_node.text = "PORT OPERATIONS | Facilities %d | Berths %d/%d | Vessels %d docked / %d underway | Cargo %s | Waiting passengers %d" % [port_state.get("facilities", []).size(), occupied_berths, port_state.get("berths", []).size(), vessels_docked, vessels_underway, storage_text, int(port_state.get("passengers_waiting", 0))]

func _save_city(show_message := true) -> void:
	var payload := {
		"version": SAVE_VERSION,
		"military_force": MilitaryForce.save_payload(military_state),
		"money": money,
		"population": population,
		"player_level": player_level,
		"player_xp": player_xp,
		"mission_index": mission_index,
		"campaign_complete": campaign_complete,
		"freight_deliveries": freight_deliveries,
		"creative_mode": creative_mode,
		"day_clock": day_clock,
		"items": placed_items,
		"port_state": port_state,
		"bus_routes": bus_routes,
		"bus_fare_revenue": bus_fare_revenue,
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
	military_state = MilitaryForce.restore(parsed.get("military_force", {}))
	military_pending_instance_id = ""
	military_selected_instance_id = ""
	port_state = PortOperations.sanitize_state(parsed.get("port_state", {}))
	var recovered_backup := str(result.get("source", "")) == SAVE_BACKUP_PATH
	placed_items.clear()
	bus_routes.clear()
	for saved_route in parsed.get("bus_routes", []):
		if typeof(saved_route) == TYPE_DICTIONARY and saved_route.has("road_keys") and saved_route.has("stop_keys"):
			bus_routes.append(saved_route.duplicate(true))
	bus_fare_revenue = maxi(0, int(parsed.get("bus_fare_revenue", 0)))
	money = int(parsed.get("money", 25000))
	player_level = clampi(int(parsed.get("player_level", 1)), 1, MAX_LEVEL)
	player_xp = maxi(0, int(parsed.get("player_xp", 0)))
	mission_index = clampi(int(parsed.get("mission_index", 0)), 0, 49)
	campaign_complete = bool(parsed.get("campaign_complete", false))
	freight_deliveries = maxi(0, int(parsed.get("freight_deliveries", 0)))
	# Version 4 added creative_mode and day_clock; older saves keep current defaults.
	creative_mode = bool(parsed.get("creative_mode", creative_mode))
	day_clock = clampf(float(parsed.get("day_clock", day_clock)), 0.0, 1.0)
	var creative_button := find_child("CreativeBuildToggle", true, false) as Button
	if is_instance_valid(creative_button):
		creative_button.text = "FREE BUILD: ON" if creative_mode else "FREE BUILD: OFF"
	owned_plots.clear()
	for plot_key in parsed.get("owned_plots", []):
		owned_plots[str(plot_key)] = true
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
				var restored_item := {"kind": kind, "x": float(entry.x), "z": float(entry.z)}
				if entry.has("military_instance_id"):
					restored_item["military_instance_id"] = str(entry.military_instance_id)
				placed_items.append(restored_item)
			else:
				skipped_items += 1
	_rebuild_city()
	_refresh_military_roster()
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
	if is_instance_valid(level_label):
		level_label.text = "LEVEL %d / %d  •  XP %d" % [player_level, MAX_LEVEL, player_xp]
	_play_sound("save")
	_refresh_stats()
	_show_tigress_mission()
	_set_status("TIGRESS: Mission complete! +" + str(reward) + " coins. New assignment unlocked.")
	_save_city(false)


func _play_sound(kind: String) -> void:
	if is_instance_valid(audio_manager):
		audio_manager.play_sfx(kind)

func _set_status(message: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = message

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		_save_city(false)