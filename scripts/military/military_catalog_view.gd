extends Control
class_name MilitaryCatalogView
## Image-first catalogue: every entry previews its own licensed GLB model in a live 3D thumbnail.
## The caller supplies MilitaryCatalog.get_catalog(city_level) and handles item_selected.

signal item_selected(item_id: String)

const CARD_MIN_WIDTH := 190
const PREVIEW_SIZE := Vector2i(256, 144)

var _items: Array[Dictionary] = []
var _city_level: int = 1
var _grid: GridContainer
var _title: Label

func _ready() -> void:
	_build_shell()
	_rebuild()

func set_catalog(items: Array[Dictionary], city_level: int) -> void:
	_items = items.duplicate(true)
	_city_level = maxi(1, city_level)
	if is_inside_tree():
		_rebuild()

func _build_shell() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 10)
	add_child(root)
	_title = Label.new()
	_title.text = "MILITARY COMMAND  /  UNIT & BUILDING CATALOGUE"
	_title.add_theme_font_size_override("font_size", 20)
	root.add_child(_title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(_grid)

func _rebuild() -> void:
	if _grid == null:
		return
	for child in _grid.get_children():
		child.queue_free()
	for item in _items:
		_add_item_card(item)

func _add_item_card(item: Dictionary) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(CARD_MIN_WIDTH, 270)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	card.add_child(column)
	var preview := SubViewportContainer.new()
	preview.custom_minimum_size = Vector2(PREVIEW_SIZE)
	preview.stretch = true
	column.add_child(preview)
	var viewport := SubViewport.new()
	viewport.size = PREVIEW_SIZE
	viewport.own_world_3d = true
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	preview.add_child(viewport)
	_add_model_preview(viewport, str(item.get("model", "")))
	var name_label := Label.new()
	name_label.text = str(item.get("name", "Unknown unit"))
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 15)
	column.add_child(name_label)
	var meta := Label.new()
	meta.text = "%s  •  $%s  •  Level %s" % [str(item.get("domain", "land")).to_upper(), _format_number(int(item.get("cost", 0))), str(item.get("unlock_level", 1))]
	meta.add_theme_font_size_override("font_size", 12)
	column.add_child(meta)
	var quality := Label.new()
	var model_path := str(item.get("model", ""))
	var model_available := not model_path.is_empty() and ResourceLoader.exists(model_path)
	if not model_available:
		quality.text = "MODEL MISSING"
	elif bool(item.get("model_shared", false)):
		quality.text = "PROTOTYPE • SHARED MODEL"
	else:
		quality.text = "PROTOTYPE • LOW-POLY • NOT ART-APPROVED"
	quality.add_theme_font_size_override("font_size", 10)
	quality.add_theme_color_override("font_color", Color(1.0, 0.72, 0.35))
	quality.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(quality)
	var locked := _city_level < int(item.get("unlock_level", 1))
	var choose := Button.new()
	choose.text = "LOCKED — REACH LEVEL %d" % int(item.get("unlock_level", 1)) if locked else "SELECT"
	choose.disabled = locked or not model_available
	choose.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var item_id := str(item.get("id", ""))
	choose.pressed.connect(func() -> void: item_selected.emit(item_id))
	column.add_child(choose)
	_grid.add_child(card)

func _add_model_preview(viewport: SubViewport, model_path: String) -> void:
	var world := Node3D.new()
	viewport.add_child(world)
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.075, 0.095, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.88)
	env.ambient_light_energy = 0.8
	environment.environment = env
	world.add_child(environment)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48, -32, 0)
	key_light.light_energy = 1.5
	world.add_child(key_light)
	if model_path.is_empty() or not ResourceLoader.exists(model_path):
		return
	var packed := load(model_path) as PackedScene
	if packed == null:
		return
	var model := packed.instantiate()
	world.add_child(model)
	var bounds := _collect_bounds(model)
	var center := bounds.get_center() if bounds.size.length() > 0.001 else Vector3.ZERO
	model.position -= center
	var extent := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	var distance := maxf(2.5, extent * 2.3)
	var camera := Camera3D.new()
	camera.position = Vector3(distance * 0.9, distance * 0.65, distance * 1.15)
	camera.fov = 38
	world.add_child(camera)
	# Catalogue cards are assembled before their parent Control enters the tree,
	# so the SubViewport camera is not inside the SceneTree at this point.
	# look_at() reads get_global_transform() and emits Node-not-in-tree errors.
	# Set its orientation directly from the known local/world position instead.
	camera.look_at_from_position(camera.position, Vector3.ZERO, Vector3.UP)
	camera.current = true

func _collect_bounds(node: Node) -> AABB:
	var result := AABB()
	var found := false
	if node is MeshInstance3D and node.mesh != null:
		result = node.global_transform * node.mesh.get_aabb()
		found = true
	for child in node.get_children():
		var child_bounds := _collect_bounds(child)
		if child_bounds.size.length() > 0.001:
			result = child_bounds if not found else result.merge(child_bounds)
			found = true
	return result if found else AABB()

func _format_number(value: int) -> String:
	var raw := str(value)
	var output := ""
	for index in raw.length():
		if index > 0 and (raw.length() - index) % 3 == 0:
			output += ","
		output += raw.substr(index, 1)
	return output
