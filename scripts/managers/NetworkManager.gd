extends Node

# Seit 15.12.2026 liegt das Spiel in der Homearchive-Datenbank (eigenes Schema "greentycoon")
const SUPABASE_URL = "https://yahvzxcjthiayfemmrvd.supabase.co"
const SUPABASE_ANON_KEY = "sb_publishable_vCb4PuG_vIbyxr36SBXGHg_9O2l67hK"
const DB_SCHEMA = "greentycoon"

var access_token: String = ""
var user_id: String = ""
var user_email: String = ""
var _pending_city: String = ""

signal auth_success(user_id: String)
signal auth_error(message: String)
signal profile_loaded(profile: Dictionary)

var refresh_token: String = ""
var token_ablauf: float = 0.0       # Unix-Zeit, ab der der Zugangsschluessel nicht mehr gilt (meist nach 1 Stunde)
var _erneuert_gerade: bool = false
signal _token_erneuert

func _token_merken(json: Dictionary) -> void:
	access_token = String(json["access_token"])
	refresh_token = String(json.get("refresh_token", refresh_token))
	token_ablauf = Time.get_unix_time_from_system() + float(json.get("expires_in", 3600))

# true, wenn ein gueltiger Zugangsschluessel da ist (erneuert ihn bei Bedarf selbst)
func token_pruefen() -> bool:
	if access_token == "":
		return false
	if Time.get_unix_time_from_system() < token_ablauf - 60.0:
		return true
	if refresh_token == "":
		return false
	if _erneuert_gerade:   # nur eine Erneuerung zur Zeit, der Schluessel wird dabei ausgetauscht
		await _token_erneuert
		return Time.get_unix_time_from_system() < token_ablauf - 60.0
	_erneuert_gerade = true
	var http := HTTPRequest.new()
	http.timeout = 20.0
	add_child(http)
	var headers = ["apikey: " + SUPABASE_ANON_KEY, "Content-Type: application/json"]
	http.request(SUPABASE_URL + "/auth/v1/token?grant_type=refresh_token", headers, HTTPClient.METHOD_POST, JSON.stringify({"refresh_token": refresh_token}))
	var antwort: Array = await http.request_completed
	http.queue_free()
	var json = JSON.parse_string((antwort[3] as PackedByteArray).get_string_from_utf8())
	var ok: bool = antwort[1] == 200 and json is Dictionary and json.has("access_token")
	if ok:
		_token_merken(json)
	_erneuert_gerade = false
	_token_erneuert.emit()
	return ok

func sign_up(email: String, password: String) -> void:
	_auth_request("/auth/v1/signup", email, password)

func sign_in(email: String, password: String) -> void:
	_auth_request("/auth/v1/token?grant_type=password", email, password)

func _auth_request(endpoint: String, email: String, password: String) -> void:
	user_email = email
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_auth_response.bind(http))
	var headers = ["apikey: " + SUPABASE_ANON_KEY, "Content-Type: application/json"]
	var body = JSON.stringify({"email": email, "password": password})
	http.request(SUPABASE_URL + endpoint, headers, HTTPClient.METHOD_POST, body)

func _on_auth_response(result, response_code, headers, body, http_node: HTTPRequest) -> void:
	http_node.queue_free()
	if result != HTTPRequest.RESULT_SUCCESS:
		emit_signal("auth_error", "Keine Verbindung zum Server. Prüfe dein Internet und versuche es noch einmal.")
		return
	var json = JSON.parse_string(body.get_string_from_utf8())
	if response_code == 200 and json is Dictionary and json.has("access_token"):
		_token_merken(json)
		user_id = json["user"]["id"]
		emit_signal("auth_success", user_id)
		fetch_profile()
	elif response_code == 200 and json is Dictionary and not json.has("access_token"):
		# Registrieren ohne Anmeldeschluessel: die Adresse hat schon ein Konto, oder die Mail muss erst bestaetigt werden
		emit_signal("auth_error", "Mit dieser E-Mail gibt es schon ein Konto, oder sie muss noch bestätigt werden. Versuche „Login“. Sonst schau in dein Postfach, auch im Spam-Ordner.")
	else:
		var msg: String = "Unbekannter Fehler"
		if json is Dictionary:
			msg = str(json.get("msg", json.get("error_description", json.get("message", msg))))
		emit_signal("auth_error", _deutsch(msg))

# Meldungen von Supabase fuer Kinder verstaendlich auf Deutsch
func _deutsch(msg: String) -> String:
	var m := msg.to_lower()
	if m.contains("invalid login credentials"):
		return "E-Mail oder Passwort stimmt nicht. Schau auch, ob in der Adresse ein Punkt statt eines Kommas steht."
	if m.contains("invalid format") or m.contains("unable to validate email"):
		return "Die E-Mail-Adresse sieht nicht richtig aus. Steht vor „com“ oder „de“ ein Punkt?"
	if m.contains("email not confirmed"):
		return "Die E-Mail ist noch nicht bestätigt. Klicke auf den Link in der Mail, die wir dir geschickt haben."
	if m.contains("already registered"):
		return "Mit dieser E-Mail gibt es schon ein Konto. Versuche „Login“."
	if m.contains("at least") and m.contains("character"):
		return "Das Passwort ist zu kurz. Nimm mindestens 6 Zeichen."
	if m.contains("rate limit") or m.contains("too many"):
		return "Zu viele Versuche. Warte ein paar Minuten und versuche es noch einmal."
	if m.contains("password") and m.contains("weak") or m.contains("pwned") or m.contains("easy to guess"):
		return "Dieses Passwort ist zu leicht zu erraten. Nimm ein anderes."
	return "Das hat nicht geklappt (%s)." % msg

func fetch_profile() -> void:
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_profile_response.bind(http))
	var headers = [
		"apikey: " + SUPABASE_ANON_KEY,
		"Authorization: Bearer " + access_token,
		"Accept-Profile: " + DB_SCHEMA
	]
	http.request(SUPABASE_URL + "/rest/v1/profiles?id=eq." + user_id, headers, HTTPClient.METHOD_GET)

func _on_profile_response(result, response_code, headers, body, http_node: HTTPRequest) -> void:
	http_node.queue_free()
	var json = JSON.parse_string(body.get_string_from_utf8())
	if response_code == 200 and json is Array and json.size() > 0:
		emit_signal("profile_loaded", json[0])
	elif response_code == 200 and json is Array:
		# Noch kein Profil (neuer Spieler): wird hier angelegt, in Homearchive gibt es dafuer keinen Trigger
		_create_profile()
	else:
		# sonst bliebe der Login-Schirm ewig bei "Anmeldung laeuft"
		emit_signal("auth_error", "Dein Spielerprofil konnte nicht geladen werden (%s). Versuche es noch einmal." % str(response_code))

func _create_profile() -> void:
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_profile_created.bind(http))
	var headers = [
		"apikey: " + SUPABASE_ANON_KEY,
		"Authorization: Bearer " + access_token,
		"Content-Type: application/json",
		"Content-Profile: " + DB_SCHEMA,
		"Prefer: return=representation"
	]
	var daten = {"id": user_id, "username": user_email}
	if _pending_city != "":
		daten["city_name"] = _pending_city
	var body = JSON.stringify(daten)
	http.request(SUPABASE_URL + "/rest/v1/profiles", headers, HTTPClient.METHOD_POST, body)

func _on_profile_created(result, response_code, headers, body, http_node: HTTPRequest) -> void:
	http_node.queue_free()
	var json = JSON.parse_string(body.get_string_from_utf8())
	if (response_code == 200 or response_code == 201) and json is Array and json.size() > 0:
		emit_signal("profile_loaded", json[0])
	else:
		emit_signal("auth_error", "Spielerprofil konnte nicht angelegt werden.")

func update_city_name(city_name: String) -> void:
	_pending_city = city_name   # wird beim Anlegen des Profils (neuer Spieler) mitgegeben
	var http := HTTPRequest.new()
	add_child(http)
	var headers = [
		"apikey: " + SUPABASE_ANON_KEY,
		"Authorization: Bearer " + access_token,
		"Content-Type: application/json",
		"Content-Profile: " + DB_SCHEMA
	]
	var body = JSON.stringify({"city_name": city_name})
	http.request(SUPABASE_URL + "/rest/v1/profiles?id=eq." + user_id, headers, HTTPClient.METHOD_PATCH, body)
