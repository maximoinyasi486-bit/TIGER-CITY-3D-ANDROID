extends SceneTree

const MODELS := [
"park_playground","park_botanical","park_fountain","museum","leisure_cinema",
"leisure_aquarium","leisure_mountain_resort","education_library","education_research",
"transport_bus_depot","transport_metro","transport_airport","harbor","transport_tram_depot",
"public_ambulance","public_disaster","public_courthouse","waste","utilities_recycling",
"port_container_terminal","port_passenger_terminal","port_shipyard","port_customs",
"port_fish_market","port_coast_guard",
    "school",
    "education_secondary",
    "education_college",
    "university",
    "utilities_incinerator",
]

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var passed := 0
    for kind in MODELS:
        var path := "res://assets/models/buildings_hd/tiger_custom/%s.glb" % kind
        if not ResourceLoader.exists(path):
            push_error("MISSING_GENERATED_MODEL: " + path)
            quit(1)
            return
        var packed := load(path) as PackedScene
        if packed == null:
            push_error("GLB_NOT_PACKED_SCENE: " + path)
            quit(1)
            return
        var instance := packed.instantiate()
        if instance == null:
            push_error("GLB_INSTANTIATION_FAILED: " + path)
            quit(1)
            return
        var meshes: Array = []
        _collect_meshes(instance, meshes)
        if meshes.is_empty():
            push_error("GLB_HAS_NO_VISIBLE_MESH: " + path)
            quit(1)
            return
        for mesh_instance in meshes:
            if mesh_instance.mesh == null or mesh_instance.mesh.get_surface_count() == 0:
                push_error("GLB_HAS_EMPTY_MESH: " + path)
                quit(1)
                return
        passed += 1
        instance.free()
    print("GENERATED_BUILDING_MODELS_VALIDATED=" + str(passed))
    if passed != 30:
        push_error("Expected 30 validated building models")
        quit(1)
        return
    quit(0)

func _collect_meshes(node: Node, out: Array) -> void:
    if node is MeshInstance3D:
        out.append(node)
    for child in node.get_children():
        _collect_meshes(child, out)
