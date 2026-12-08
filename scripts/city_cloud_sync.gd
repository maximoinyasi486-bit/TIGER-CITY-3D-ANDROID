extends Node
## Supabase RPC transport for the durable SQLite outbox.
## Requires a project URL, anon/publishable key, and authenticated user's access token.
## Never accepts or stores a service-role key.

signal sync_finished(processed: int)
signal conflict_detected(slot: String, local_payload: Dictionary, remote_payload: Dictionary)
signal sync_error(message: String)
signal authentication_completed(user_id: String)
signal authentication_error(message: String)

const CONFIG_PATH := "user://tiger_city_cloud.cfg"
const RPC_PATH := "/rest/v1/rpc/sync_city_save"

var project_url := ""
var anon_key := ""
var access_token := ""
var refresh_token := ""
var _request: HTTPRequest
var _auth_request: HTTPRequest
var _auth_action := ""
var _token_timer: Timer
var _database: Node
var _syncing := false
var _processed := 0
var _active_operation: Dictionary = {}
var _retry_timer: Timer

func _ready() -> void:
	_database = get_node_or_null("/root/CityDatabase")
	_request = HTTPRequest.new()
	_request.timeout = 25.0
	add_child(_request)
	_request.request_completed.connect(_on_request_completed)
	_auth_request = HTTPRequest.new()
	_auth_request.timeout = 25.0
	add_child(_auth_request)
	_auth_request.request_completed.connect(_on_auth_request_completed)
	_token_timer = Timer.new()
	_token_timer.one_shot = true
	add_child(_token_timer)
	_token_timer.timeout.connect(refresh_session)
	_retry_timer = Timer.new()
	_retry_timer.one_shot = true
	add_child(_retry_timer)
	_retry_timer.timeout.connect(sync_pending)
	_load_config()
	if not refresh_token.is_empty() and not project_url.is_empty():
		call_deferred("refresh_session")

func configure_project(url: String, public_anon_key: String, persist := true) -> Dictionary:
	var normalized := url.strip_edges().trim_suffix("/")
	if not normalized.begins_with("https://") or public_anon_key.strip_edges().is_empty():
		return {"ok": false, "error": "A valid HTTPS Supabase URL and anon/publishable key are required"}
	if public_anon_key.to_lower().contains("service_role"):
		return {"ok": false, "error": "Service-role keys are forbidden in the game client"}
	project_url = normalized
	anon_key = public_anon_key.strip_edges()
	if persist:
		_save_config()
	return {"ok": true}

func sign_in_with_password(email: String, password: String) -> Dictionary:
	if not project_url.begins_with("https://") or anon_key.is_empty():
		return {"ok": false, "error": "Configure the Supabase project before signing in"}
	if email.strip_edges().is_empty() or password.is_empty():
		return {"ok": false, "error": "Email and password are required"}
	_auth_action = "sign_in"
	var headers := PackedStringArray(["apikey: " + anon_key, "Content-Type: application/json"])
	var error := _auth_request.request(project_url + "/auth/v1/token?grant_type=password", headers, HTTPClient.METHOD_POST, JSON.stringify({"email": email.strip_edges(), "password": password}))
	if error != OK:
		_auth_action = ""
		return {"ok": false, "error": error_string(error)}
	return {"ok": true, "pending": true}

func refresh_session() -> void:
	if project_url.is_empty() or anon_key.is_empty() or refresh_token.is_empty() or _auth_request == null:
		return
	_auth_action = "refresh"
	var headers := PackedStringArray(["apikey: " + anon_key, "Content-Type: application/json"])
	var error := _auth_request.request(project_url + "/auth/v1/token?grant_type=refresh_token", headers, HTTPClient.METHOD_POST, JSON.stringify({"refresh_token": refresh_token}))
	if error != OK:
		_auth_action = ""
		authentication_error.emit("Could not refresh Supabase session: " + error_string(error))

func _on_auth_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var action := _auth_action
	_auth_action = ""
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		var message := body.get_string_from_utf8()
		authentication_error.emit("Supabase authentication failed (HTTP %d): %s" % [response_code, message])
		return
	var response = JSON.parse_string(body.get_string_from_utf8())
	if typeof(response) != TYPE_DICTIONARY or str(response.get("access_token", "")).is_empty():
		authentication_error.emit("Supabase returned an invalid authentication response")
		return
	access_token = str(response.get("access_token", ""))
	refresh_token = str(response.get("refresh_token", refresh_token))
	_save_config()
	var expires_in := maxi(120, int(response.get("expires_in", 3600)))
	_token_timer.start(maxf(60.0, float(expires_in - 120)))
	var user: Dictionary = response.get("user", {})
	authentication_completed.emit(str(user.get("id", "")))
	if action == "refresh" or action == "sign_in":
		sync_pending()

func configure(url: String, public_anon_key: String, user_access_token: String, persist := true) -> Dictionary:
	var normalized := url.strip_edges().trim_suffix("/")
	if not normalized.begins_with("https://"):
		return {"ok": false, "error": "Cloud project URL must use HTTPS"}
	if public_anon_key.strip_edges().is_empty() or user_access_token.strip_edges().is_empty():
		return {"ok": false, "error": "Anon key and authenticated user access token are required"}
	if public_anon_key.to_lower().contains("service_role") or user_access_token.to_lower().contains("service_role"):
		return {"ok": false, "error": "Service-role credentials are forbidden in the game client"}
	project_url = normalized
	anon_key = public_anon_key.strip_edges()
	access_token = user_access_token.strip_edges()
	if persist:
		var config := ConfigFile.new()
		config.set_value("supabase", "project_url", project_url)
		config.set_value("supabase", "anon_key", anon_key)
		config.set_value("supabase", "access_token", access_token)
		config.set_value("supabase", "refresh_token", refresh_token)
		var save_error := config.save(CONFIG_PATH)
		if save_error != OK:
			return {"ok": false, "error": "Could not save cloud configuration: " + error_string(save_error)}
	if is_inside_tree():
		sync_pending()
	return {"ok": true}

func clear_session() -> void:
	access_token = ""
	refresh_token = ""
	if _token_timer != null:
		_token_timer.stop()
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) == OK:
		config.set_value("supabase", "access_token", "")
		config.set_value("supabase", "refresh_token", "")
		config.save(CONFIG_PATH)

func is_configured() -> bool:
	return project_url.begins_with("https://") and not anon_key.is_empty() and not access_token.is_empty()

func sync_pending() -> void:
	if _syncing or not is_configured() or _database == null or not bool(_database.get("available")):
		return
	if _retry_timer != null and not _retry_timer.is_stopped():
		_retry_timer.stop()
	_syncing = true
	_processed = 0
	_send_next()

func _send_next() -> void:
	var pending: Array = _database.call("pending_operations", 1)
	if pending.is_empty():
		_syncing = false
		sync_finished.emit(_processed)
		return
	_active_operation = pending[0]
	var payload = JSON.parse_string(str(_active_operation.get("payload", "")))
	if typeof(payload) != TYPE_DICTIONARY:
		_database.call("increment_attempt", str(_active_operation.get("operation_id", "")))
		_syncing = false
		sync_error.emit("Local outbox payload is invalid; operation was retained.")
		return
	var request_body := {
		"p_operation_id": str(_active_operation.get("operation_id", "")),
		"p_slot": str(_active_operation.get("slot", "primary")),
		"p_payload": payload,
		"p_base_version": int(_active_operation.get("base_cloud_version", 0))
	}
	var headers := PackedStringArray([
		"apikey: " + anon_key,
		"Authorization: Bearer " + access_token,
		"Content-Type: application/json",
		"Accept: application/json"
	])
	var error := _request.request(
		project_url + RPC_PATH,
		headers,
		HTTPClient.METHOD_POST,
		JSON.stringify(request_body)
	)
	if error != OK:
		_database.call("increment_attempt", str(_active_operation.get("operation_id", "")))
		_syncing = false
		sync_error.emit("Could not start cloud sync request: " + error_string(error))
		_schedule_retry()

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if not _syncing:
		return
	if result != HTTPRequest.RESULT_SUCCESS:
		_retry_later("Network request failed; local save remains queued.")
		return
	var response = JSON.parse_string(body.get_string_from_utf8())
	if response_code < 200 or response_code >= 300 or typeof(response) != TYPE_DICTIONARY:
		_retry_later("Cloud rejected the sync request (HTTP %d); local save remains queued." % response_code)
		return
	var status := str(response.get("status", ""))
	var operation_id := str(_active_operation.get("operation_id", ""))
	if status == "synced" or status == "duplicate":
		var mark_result: Dictionary = _database.call("mark_operation_synced", operation_id, int(response.get("version", 0)))
		if not bool(mark_result.get("ok", false)):
			_retry_later("Cloud accepted the save but local acknowledgement failed; safe retry will use the same operation id.")
			return
		_processed += 1
		_send_next()
		return
	if status == "conflict":
		var local_payload = JSON.parse_string(str(_active_operation.get("payload", "")))
		var remote_payload = response.get("payload", {})
		if typeof(local_payload) == TYPE_DICTIONARY and typeof(remote_payload) == TYPE_DICTIONARY:
			_database.call(
				"record_conflict",
				str(_active_operation.get("slot", "primary")),
				local_payload,
				remote_payload,
				int(_active_operation.get("base_cloud_version", 0)),
				int(response.get("version", 0))
			)
			_syncing = false
			conflict_detected.emit(str(_active_operation.get("slot", "primary")), local_payload, remote_payload)
			return
	_retry_later("Cloud returned an unknown sync response; operation was retained.")

func _retry_later(message: String) -> void:
	if _database != null:
		_database.call("increment_attempt", str(_active_operation.get("operation_id", "")))
	_syncing = false
	sync_error.emit(message)
	_schedule_retry()

func _schedule_retry() -> void:
	if _retry_timer == null or not is_configured():
		return
	var attempts := int(_active_operation.get("attempts", 0)) + 1
	_retry_timer.wait_time = minf(300.0, 5.0 * pow(2.0, minf(float(attempts), 6.0)))
	_retry_timer.start()

func _save_config() -> void:
	var config := ConfigFile.new()
	config.set_value("supabase", "project_url", project_url)
	config.set_value("supabase", "anon_key", anon_key)
	config.set_value("supabase", "access_token", access_token)
	config.set_value("supabase", "refresh_token", refresh_token)
	var error := config.save(CONFIG_PATH)
	if error != OK:
		sync_error.emit("Could not persist cloud session: " + error_string(error))

func _load_config() -> void:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		return
	project_url = str(config.get_value("supabase", "project_url", "")).trim_suffix("/")
	anon_key = str(config.get_value("supabase", "anon_key", ""))
	access_token = str(config.get_value("supabase", "access_token", ""))
	refresh_token = str(config.get_value("supabase", "refresh_token", ""))
	if not project_url.begins_with("https://"):
		project_url = ""
