extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("CITY CLOUD SYNC TEST FAILED: " + message)

func _run() -> void:
	var cloud := root.get_node_or_null("CityCloudSync")
	_check(cloud != null, "cloud sync autoload must exist")
	if cloud == null:
		quit(1)
		return
	var insecure: Dictionary = cloud.call("configure_project", "http://example.supabase.co", "public-anon-key", false)
	_check(not bool(insecure.get("ok", false)), "cloud endpoint must require HTTPS")
	var privileged: Dictionary = cloud.call("configure_project", "https://example.supabase.co", "service_role-secret", false)
	_check(not bool(privileged.get("ok", false)), "service-role keys must be rejected by the client")
	var no_project: Dictionary = cloud.call("sign_in_with_password", "mayor@example.com", "not-a-real-password")
	_check(not bool(no_project.get("ok", false)), "sign-in must require configured project credentials")
	if failures > 0:
		quit(1)
	else:
		print("CITY_CLOUD_SYNC_TESTS_PASSED")
		quit(0)
