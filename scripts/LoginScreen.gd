extends Control

@onready var email_input = $LoginPanel/VBoxContainer/email_input
@onready var password_input = $LoginPanel/VBoxContainer/password_input
@onready var city_input = $LoginPanel/VBoxContainer/city_input
@onready var status_label = $LoginPanel/VBoxContainer/status_label

var _pending_city_name: String = ""

func _ready() -> void:
	$LoginPanel/VBoxContainer/HBoxContainer/login_button.pressed.connect(_on_login_pressed)
	$LoginPanel/VBoxContainer/HBoxContainer/signup_button.pressed.connect(_on_signup_pressed)
	NetworkManager.auth_success.connect(_on_auth_success)
	NetworkManager.auth_error.connect(_on_auth_error)
	NetworkManager.profile_loaded.connect(_on_profile_loaded)
	# Entwickler-Abkuerzung: nur im Godot-Editor, nie in einem exportierten Spiel
	if OS.has_feature("editor"):
		var skip := Button.new()
		skip.text = "Test-Modus: ohne Anmeldung starten"
		skip.pressed.connect(_start_without_login)
		$LoginPanel/VBoxContainer.add_child(skip)
		# Automatisch ueberspringen; Umschalt-Taste (Shift) gedrueckt halten zeigt den Login
		if not Input.is_key_pressed(KEY_SHIFT):
			call_deferred("_start_without_login")

func _start_without_login() -> void:
	_on_profile_loaded({"city_name": "Smogville", "test_modus": true})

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
	if not profile.get("test_modus", false):
		status_label.text = "Spielstand wird geladen..."
		await CloudSpeicher.herunterladen()   # neuerer Stand aus der Cloud, falls vorhanden
	var game_state := get_node_or_null("/root/GameState")
	if game_state and game_state.has_method("set_player_profile"):
		game_state.set_player_profile(profile)
	# MainMap.tscn existiert evtl. noch nicht (kommt in Phase 5) —
	# falls Datei fehlt, bitte NICHT die Szene wechseln, sondern nur Log-Ausgabe:
	if ResourceLoader.exists("res://scenes/MainMap.tscn"):
		# Beim ersten Mal zuerst die Einfuehrung zeigen, danach direkt die Karte
		var next_scene := "res://scenes/MainMap.tscn"
		if ResourceLoader.exists("res://scenes/Intro.tscn") and not _intro_seen():
			next_scene = "res://scenes/Intro.tscn"
		get_tree().change_scene_to_file(next_scene)
	else:
		print("Login erfolgreich. Profil geladen: ", profile)

func _intro_seen() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load("user://einstellungen.cfg") != OK:
		return false
	return bool(cfg.get_value("spiel", "intro_gesehen", false))
