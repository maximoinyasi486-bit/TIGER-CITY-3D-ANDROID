extends SceneTree
## Headless regression: vessel heave, pitch and roll must change with the shared canal/ocean swell.

const MainScript = preload("res://scripts/main.gd")

func _initialize() -> void:
	call_deferred("_run_water_motion_audit")


func _run_water_motion_audit() -> void:
	var controller = MainScript.new()
	var poses: Array[Dictionary] = []
	for wave_time in [0.0, 2.0, 4.0, 6.0, 8.0]:
		poses.append(controller._waterborne_pose(Vector3(20.0, 0.0, 280.0), 16.0, 4.2, 0.0, wave_time))

	var heaves: Array[float] = []
	var pitches: Array[float] = []
	var rolls: Array[float] = []
	for pose in poses:
		heaves.append(float(pose["heave"]))
		pitches.append(float(pose["pitch"]))
		rolls.append(float(pose["roll"]))

	var heave_range := _range_of(heaves)
	var pitch_range := _range_of(pitches)
	var roll_range := _range_of(rolls)
	if heave_range < 0.25:
		_fail("Vessel heave is not visibly changing across wave frames: %.4f" % heave_range)
		return
	if pitch_range < 0.01:
		_fail("Vessel pitch is not responding to bow/stern wave differences: %.4f" % pitch_range)
		return
	if roll_range < 0.005:
		_fail("Vessel roll is not responding to port/starboard wave differences: %.4f" % roll_range)
		return

	var shader_text := FileAccess.get_file_as_string("res://shaders/canal_water.gdshader")
	for phase_name in ["phase_a", "phase_b", "phase_c", "phase_d", "phase_e"]:
		if not shader_text.contains(phase_name):
			_fail("Ocean shader is missing shared swell component " + phase_name)
			return
	var main_text := FileAccess.get_file_as_string("res://scripts/main.gd")
	if not main_text.contains("CanalWaterNetworkSurface") or not main_text.contains("_rebuild_canal_water_surface"):
		_fail("Canal water is not built as a shared continuous surface")
		return
	if main_text.contains('water.name = "CanalWaterSurface"'):
		_fail("Per-tile canal water meshes can reintroduce visible blue seams")
		return
	if not main_text.contains('set_shader_parameter("wave_height", 0.035)'):
		_fail("Canal wave amplitude is not constrained for a stable recessed channel")
		return
	print("WATER_MOTION_AUDIT PASS heave_range=%.4f pitch_range=%.4f roll_range=%.4f frames=5" % [heave_range, pitch_range, roll_range])
	controller.free()
	quit(0)


func _range_of(values: Array[float]) -> float:
	var low := values[0]
	var high := values[0]
	for value in values:
		low = minf(low, value)
		high = maxf(high, value)
	return high - low


func _fail(message: String) -> void:
	push_error("WATER_MOTION_AUDIT FAIL: " + message)
	quit(1)
