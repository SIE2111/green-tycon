extends Control

const Stadt = preload("res://scripts/Stadt.gd")
@onready var email_input = $Mitte/LoginPanel/Rand/VBoxContainer/email_input
@onready var password_input = $Mitte/LoginPanel/Rand/VBoxContainer/password_input
@onready var city_input = $Mitte/LoginPanel/Rand/VBoxContainer/city_input
@onready var status_label = $Mitte/LoginPanel/Rand/VBoxContainer/status_label

var _pending_city_name: String = ""

const GRUEN := Color(0.1, 0.4, 0.2)
const DUNKEL := Color(0.15, 0.2, 0.1)
const CREME := Color(0.98, 0.96, 0.86)
const FEHLER := Color(0.7, 0.15, 0.1)

# Wie das Spiel: cremefarbene Karte mit gruenem Rand, gruene Knoepfe, K.I. als Gesicht
func _box(bg: Color, rand: Color = Color(0, 0, 0, 0), rand_breite: int = 0, radius: int = 10, rand_innen: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = rand
	s.set_border_width_all(rand_breite)
	s.set_corner_radius_all(radius)
	s.content_margin_left = rand_innen
	s.content_margin_right = rand_innen
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func _stil() -> void:
	city_input.text = Stadt.name_der_stadt()   # vorausgefuellt, zum Ueberschreiben
	city_input.focus_entered.connect(city_input.select_all, CONNECT_DEFERRED)
	var karte: PanelContainer = $Mitte/LoginPanel
	var k := _box(CREME, Color(0.18, 0.5, 0.28), 4, 20, 0)
	k.shadow_color = Color(0, 0, 0, 0.45)
	k.shadow_size = 18
	karte.add_theme_stylebox_override("panel", k)
	var kopf := $Mitte/LoginPanel/Rand/VBoxContainer/Kopf
	kopf.get_node("Roboter").texture = load("res://assets/ki_roboter.png")
	var titel: Label = kopf.get_node("Titel/Label")
	titel.add_theme_font_size_override("font_size", 36)
	titel.add_theme_color_override("font_color", GRUEN)
	var unter: Label = kopf.get_node("Titel/Untertitel")
	unter.add_theme_font_size_override("font_size", 18)
	unter.add_theme_color_override("font_color", DUNKEL)
	for le in [email_input, password_input, city_input]:
		var e: LineEdit = le
		e.custom_minimum_size = Vector2(0, 48)
		e.add_theme_font_size_override("font_size", 20)
		e.add_theme_color_override("font_color", DUNKEL)
		e.add_theme_color_override("font_placeholder_color", Color(0.5, 0.5, 0.42))
		e.add_theme_color_override("caret_color", GRUEN)
		e.add_theme_stylebox_override("normal", _box(Color(1, 1, 0.97), Color(0.72, 0.7, 0.52), 2, 10))
		e.add_theme_stylebox_override("focus", _box(Color(1, 1, 0.97), Color(0.18, 0.5, 0.28), 3, 10))
	var z: CheckBox = $Mitte/LoginPanel/Rand/VBoxContainer/zeigen
	z.add_theme_font_size_override("font_size", 17)
	z.add_theme_color_override("font_color", DUNKEL)
	z.add_theme_color_override("font_hover_color", GRUEN)
	z.add_theme_color_override("font_pressed_color", DUNKEL)
	z.toggled.connect(func(an: bool): password_input.secret = not an)
	var login: Button = $Mitte/LoginPanel/Rand/VBoxContainer/HBoxContainer/login_button
	login.add_theme_font_size_override("font_size", 22)
	login.add_theme_color_override("font_color", Color.WHITE)
	login.add_theme_color_override("font_hover_color", Color.WHITE)
	login.add_theme_color_override("font_pressed_color", Color.WHITE)
	login.add_theme_stylebox_override("normal", _box(Color(0.18, 0.55, 0.3), Color(0.1, 0.4, 0.2), 2, 12))
	login.add_theme_stylebox_override("hover", _box(Color(0.24, 0.62, 0.36), Color(0.1, 0.4, 0.2), 2, 12))
	login.add_theme_stylebox_override("pressed", _box(Color(0.12, 0.45, 0.24), Color(0.1, 0.4, 0.2), 2, 12))
	var neu: Button = $Mitte/LoginPanel/Rand/VBoxContainer/HBoxContainer/signup_button
	neu.add_theme_font_size_override("font_size", 20)
	neu.add_theme_color_override("font_color", GRUEN)
	neu.add_theme_color_override("font_hover_color", GRUEN)
	neu.add_theme_color_override("font_pressed_color", GRUEN)
	neu.add_theme_stylebox_override("normal", _box(Color(0.93, 0.9, 0.74), Color(0.18, 0.5, 0.28), 2, 12))
	neu.add_theme_stylebox_override("hover", _box(Color(0.97, 0.94, 0.8), Color(0.18, 0.5, 0.28), 2, 12))
	neu.add_theme_stylebox_override("pressed", _box(Color(0.88, 0.85, 0.68), Color(0.18, 0.5, 0.28), 2, 12))
	status_label.add_theme_font_size_override("font_size", 17)
	status_label.add_theme_color_override("font_color", DUNKEL)

func _meldung(text: String, fehler: bool = false) -> void:
	status_label.text = text
	status_label.add_theme_color_override("font_color", FEHLER if fehler else DUNKEL)

# Tippfehler abfangen: Leerzeichen weg, bei "name@mail,com" wird das Komma zum Punkt
func _email_sauber() -> String:
	var e: String = email_input.text.strip_edges().replace(" ", "")
	var at := e.find("@")
	if at >= 0 and not e.substr(at).contains(".") and e.substr(at).contains(","):
		e = e.substr(0, at) + e.substr(at).replace(",", ".")
	if e != email_input.text:
		email_input.text = e
	return e

var _bleiben: CheckBox

func _ready() -> void:
	_stil()
	$Mitte.sort_children.connect(_karte_einpassen)   # am Handy ist wenig Hoehe: Karte verkleinern statt abschneiden
	_bleiben = $Mitte/LoginPanel/Rand/VBoxContainer/zeigen.duplicate(0)
	_bleiben.text = "Angemeldet bleiben"
	_bleiben.button_pressed = true
	$Mitte/LoginPanel/Rand/VBoxContainer/zeigen.add_sibling(_bleiben)
	password_input.text_submitted.connect(func(_t): _on_login_pressed())
	email_input.text_submitted.connect(func(_t): password_input.grab_focus())
	$Mitte/LoginPanel/Rand/VBoxContainer/HBoxContainer/login_button.pressed.connect(_on_login_pressed)
	$Mitte/LoginPanel/Rand/VBoxContainer/HBoxContainer/signup_button.pressed.connect(_on_signup_pressed)
	NetworkManager.auth_success.connect(_on_auth_success)
	NetworkManager.auth_error.connect(_on_auth_error)
	NetworkManager.profile_loaded.connect(_on_profile_loaded)
	var g: Dictionary = NetworkManager.gemerkt()
	email_input.text = g["email"]
	if g["token"] != "":
		_meldung("Anmeldung läuft ...")
		NetworkManager.merken = true
		NetworkManager.anmeldung_fortsetzen()
	# Entwickler-Abkuerzung: nur im Godot-Editor, nie in einem exportierten Spiel
	if OS.has_feature("editor"):
		var skip := Button.new()
		skip.text = "Test-Modus: ohne Anmeldung starten"
		skip.pressed.connect(_start_without_login)
		$Mitte/LoginPanel/Rand/VBoxContainer.add_child(skip)
		# Automatisch ueberspringen; Umschalt-Taste (Shift) gedrueckt halten zeigt den Login
		if not Input.is_key_pressed(KEY_SHIFT) and g["token"] == "":
			call_deferred("_start_without_login")

func _start_without_login() -> void:
	_on_profile_loaded({"city_name": "Smogville", "test_modus": true})

func _on_login_pressed() -> void:
	var e := _email_sauber()
	if e == "" or password_input.text == "":
		_meldung("Bitte E-Mail und Passwort eingeben.", true)
		return
	_merken_wie_gewaehlt()
	_pending_city_name = ""   # beim Login nie den Stadtnamen eines bestehenden Kontos ueberschreiben
	_meldung("Anmeldung läuft ...")
	NetworkManager.sign_in(e, password_input.text)

func _on_signup_pressed() -> void:
	var e := _email_sauber()
	if e == "" or password_input.text == "":
		_meldung("Bitte E-Mail und Passwort eingeben.", true)
		return
	_merken_wie_gewaehlt()
	_meldung("Registrierung läuft ...")
	_pending_city_name = city_input.text.strip_edges()
	NetworkManager.sign_up(e, password_input.text)

func _karte_einpassen() -> void:
	var karte: Control = $Mitte/LoginPanel
	var f: float = minf(1.0, (get_viewport_rect().size.y - 12.0) / maxf(1.0, karte.size.y))
	karte.pivot_offset = karte.size / 2.0
	karte.scale = Vector2(f, f)

func _merken_wie_gewaehlt() -> void:
	NetworkManager.merken = _bleiben.button_pressed
	if not _bleiben.button_pressed:
		NetworkManager.anmeldung_vergessen()

func _on_auth_success(user_id: String) -> void:
	if _pending_city_name != "":
		NetworkManager.update_city_name(_pending_city_name)

func _on_auth_error(message: String) -> void:
	_meldung(message, true)

func _on_profile_loaded(profile: Dictionary) -> void:
	if not profile.get("test_modus", false):
		_meldung("Spielstand wird geladen ...")
		await CloudSpeicher.herunterladen()   # neuerer Stand aus der Cloud, falls vorhanden
	var getippt: String = city_input.text.strip_edges()
	if getippt != "" and getippt != Stadt.STANDARD:
		Stadt.setze(getippt)
		if not profile.get("test_modus", false):
			NetworkManager.update_city_name(getippt)
	elif String(profile.get("city_name", "")) not in ["", Stadt.STANDARD]:
		Stadt.setze(String(profile["city_name"]))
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
