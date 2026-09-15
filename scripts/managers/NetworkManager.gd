extends Node

const SUPABASE_URL = "https://zxvhlughktfdepnmrirj.supabase.co"
const SUPABASE_ANON_KEY = "sb_publishable_Ndcc4rofAZdWDpGtk189VQ_-cBX4Kpj"

var access_token: String = ""
var user_id: String = ""

signal auth_success(user_id: String)
signal auth_error(message: String)
signal profile_loaded(profile: Dictionary)

func sign_up(email: String, password: String) -> void:
	_auth_request("/auth/v1/signup", email, password)

func sign_in(email: String, password: String) -> void:
	_auth_request("/auth/v1/token?grant_type=password", email, password)

func _auth_request(endpoint: String, email: String, password: String) -> void:
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_auth_response.bind(http))
	var headers = ["apikey: " + SUPABASE_ANON_KEY, "Content-Type: application/json"]
	var body = JSON.stringify({"email": email, "password": password})
	http.request(SUPABASE_URL + endpoint, headers, HTTPClient.METHOD_POST, body)

func _on_auth_response(result, response_code, headers, body, http_node: HTTPRequest) -> void:
	http_node.queue_free()
	var json = JSON.parse_string(body.get_string_from_utf8())
	if response_code == 200 and json is Dictionary and json.has("access_token"):
		access_token = json["access_token"]
		user_id = json["user"]["id"]
		emit_signal("auth_success", user_id)
		fetch_profile()
	else:
		var msg = "Unbekannter Fehler"
		if json is Dictionary:
			msg = json.get("msg", json.get("error_description", msg))
		emit_signal("auth_error", msg)

func fetch_profile() -> void:
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_profile_response.bind(http))
	var headers = [
		"apikey: " + SUPABASE_ANON_KEY,
		"Authorization: Bearer " + access_token
	]
	http.request(SUPABASE_URL + "/rest/v1/profiles?id=eq." + user_id, headers, HTTPClient.METHOD_GET)

func _on_profile_response(result, response_code, headers, body, http_node: HTTPRequest) -> void:
	http_node.queue_free()
	var json = JSON.parse_string(body.get_string_from_utf8())
	if response_code == 200 and json is Array and json.size() > 0:
		emit_signal("profile_loaded", json[0])

func update_city_name(city_name: String) -> void:
	var http := HTTPRequest.new()
	add_child(http)
	var headers = [
		"apikey: " + SUPABASE_ANON_KEY,
		"Authorization: Bearer " + access_token,
		"Content-Type: application/json"
	]
	var body = JSON.stringify({"city_name": city_name})
	http.request(SUPABASE_URL + "/rest/v1/profiles?id=eq." + user_id, headers, HTTPClient.METHOD_PATCH, body)
