# Phase 2 — Login-Screen & Supabase-Auth (Green Tycoon)

Diese Datei enthält alle Dateien für den Login-Screen. Gib sie Claude Code
im Projektordner und lass sie exakt gemäß Anleitung anlegen.

Reihenfolge: zuerst NetworkManager.gd (Autoload), dann die Szene
MainScreen.tscn mit LoginScreen.gd, dann MainScreen.tscn als Hauptszene
registrieren.

---

## 1. NetworkManager.gd

Datei anlegen unter: `scripts/managers/NetworkManager.gd`
Als Autoload registrieren unter dem Namen `NetworkManager`
(Projekt → Projekteinstellungen → Autoload → Pfad auswählen → Knotenname `NetworkManager` → Hinzufügen)

```gdscript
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
	if response_code == 200 and json.has("access_token"):
		access_token = json["access_token"]
		user_id = json["user"]["id"]
		emit_signal("auth_success", user_id)
		fetch_profile()
	else:
		var msg = json.get("msg", json.get("error_description", "Unbekannter Fehler"))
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
	if response_code == 200 and json.size() > 0:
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
```

---

## 2. MainScreen.tscn — Szenenaufbau

Neue Szene anlegen unter `scenes/MainScreen.tscn` mit folgender Node-Struktur:

```
Control (full rect, Name: MainScreen)
└─ Panel (Name: LoginPanel)
   └─ VBoxContainer
      ├─ Label ("Green Tycoon")
      ├─ LineEdit  (Name: email_input,    Placeholder: "E-Mail")
      ├─ LineEdit  (Name: password_input, Placeholder: "Passwort", Secret = true)
      ├─ LineEdit  (Name: city_input,     Placeholder: "Stadtname (nur bei Registrierung)")
      ├─ HBoxContainer
      │  ├─ Button (Name: login_button,  Text: "Login")
      │  └─ Button (Name: signup_button, Text: "Registrieren")
      └─ Label (Name: status_label, Text: "")
```

Script `LoginScreen.gd` an die Wurzel-Node (`MainScreen`) hängen.

---

## 3. LoginScreen.gd

Datei anlegen unter: `scripts/LoginScreen.gd` (an MainScreen.tscn als Script anhängen)

```gdscript
extends Control

@onready var email_input = $Panel/VBoxContainer/email_input
@onready var password_input = $Panel/VBoxContainer/password_input
@onready var city_input = $Panel/VBoxContainer/city_input
@onready var status_label = $Panel/VBoxContainer/status_label

var _pending_city_name: String = ""

func _ready() -> void:
	$Panel/VBoxContainer/HBoxContainer/login_button.pressed.connect(_on_login_pressed)
	$Panel/VBoxContainer/HBoxContainer/signup_button.pressed.connect(_on_signup_pressed)
	NetworkManager.auth_success.connect(_on_auth_success)
	NetworkManager.auth_error.connect(_on_auth_error)
	NetworkManager.profile_loaded.connect(_on_profile_loaded)

func _on_login_pressed() -> void:
	status_label.text = "Anmeldung läuft..."
	NetworkManager.sign_in(email_input.text, password_input.text)

func _on_signup_pressed() -> void:
	status_label.text = "Registrierung läuft..."
	_pending_city_name = city_input.text
	NetworkManager.sign_up(email_input.text, password_input.text)

func _on_auth_success(user_id: String) -> void:
	if _pending_city_name != "":
		NetworkManager.update_city_name(_pending_city_name)

func _on_auth_error(message: String) -> void:
	status_label.text = "Fehler: " + message

func _on_profile_loaded(profile: Dictionary) -> void:
	if GameState and GameState.has_method("set_player_profile"):
		GameState.set_player_profile(profile)
	# MainMap.tscn existiert evtl. noch nicht (kommt in Phase 5) —
	# falls Datei fehlt, bitte NICHT die Szene wechseln, sondern nur Log-Ausgabe:
	if ResourceLoader.exists("res://scenes/MainMap.tscn"):
		get_tree().change_scene_to_file("res://scenes/MainMap.tscn")
	else:
		print("Login erfolgreich. Profil geladen: ", profile)
```

---

## 4. Hauptszene registrieren

`scenes/MainScreen.tscn` als Hauptszene setzen:
Projekt → Projekteinstellungen → Anwendung → Ausführen → Hauptszene → `scenes/MainScreen.tscn` auswählen.

(Das behebt auch den "Bitte bestätigen..."-Dialog beim Starten des Projekts.)
