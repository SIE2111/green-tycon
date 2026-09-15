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
	var game_state := get_node_or_null("/root/GameState")
	if game_state and game_state.has_method("set_player_profile"):
		game_state.set_player_profile(profile)
	# MainMap.tscn existiert evtl. noch nicht (kommt in Phase 5) —
	# falls Datei fehlt, bitte NICHT die Szene wechseln, sondern nur Log-Ausgabe:
	if ResourceLoader.exists("res://scenes/MainMap.tscn"):
		get_tree().change_scene_to_file("res://scenes/MainMap.tscn")
	else:
		print("Login erfolgreich. Profil geladen: ", profile)
