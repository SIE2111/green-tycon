extends Control

const Stadt = preload("res://scripts/Stadt.gd")
@onready var name_input = $Mitte/LoginPanel/Rand/VBoxContainer/email_input
@onready var password_input = $Mitte/LoginPanel/Rand/VBoxContainer/password_input
@onready var city_input = $Mitte/LoginPanel/Rand/VBoxContainer/city_input
@onready var status_label = $Mitte/LoginPanel/Rand/VBoxContainer/status_label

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
	for le in [name_input, password_input, city_input]:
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

var _bleiben: CheckBox
var _regeln: CheckBox = null   # Zustimmung zu den Regeln, nur beim Registrieren noetig
const Recht = preload("res://scripts/RechtFenster.gd")
var _offline: Button = null
var _mail: LineEdit   # E-Mail: nur beim Registrieren, jede Adresse nur einmal

func _ready() -> void:
	_stil()
	name_input.placeholder_text = "Spielername oder E-Mail"
	name_input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_DEFAULT
	name_input.max_length = 60
	$Mitte.sort_children.connect(_karte_einpassen)   # am Handy ist wenig Hoehe: Karte verkleinern statt abschneiden
	_mail = city_input.duplicate(0)
	_mail.text = ""
	_mail.placeholder_text = "E-Mail (nur beim Registrieren)"
	_mail.max_length = 120
	_mail.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	password_input.add_sibling(_mail)
	_bleiben = $Mitte/LoginPanel/Rand/VBoxContainer/zeigen.duplicate(0)
	_bleiben.text = "Angemeldet bleiben"
	_bleiben.button_pressed = true
	$Mitte/LoginPanel/Rand/VBoxContainer/zeigen.add_sibling(_bleiben)
	password_input.text_submitted.connect(func(_t): _on_login_pressed())
	name_input.text_submitted.connect(func(_t): password_input.grab_focus())
	$Mitte/LoginPanel/Rand/VBoxContainer/HBoxContainer/login_button.pressed.connect(_on_login_pressed)
	$Mitte/LoginPanel/Rand/VBoxContainer/HBoxContainer/signup_button.pressed.connect(_on_signup_pressed)
	var vergessen := LinkButton.new()
	vergessen.text = "Passwort vergessen?"
	vergessen.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vergessen.add_theme_font_size_override("font_size", 18)
	for f in ["font_color", "font_hover_color", "font_pressed_color"]:
		vergessen.add_theme_color_override(f, GRUEN)
	vergessen.pressed.connect(func():
		var p = load("res://scripts/PasswortNeu.gd").new()
		p.schirm = self
		p.wer = name_input.text.strip_edges()
		NetworkManager.merken = _bleiben.button_pressed
		add_child(p))
	$Mitte/LoginPanel/Rand/VBoxContainer/HBoxContainer.add_sibling(vergessen)
	if Recht.Texte.FERTIG:
		_regeln = _bleiben.duplicate(0)
		_regeln.text = "Neu hier: Ich habe die Regeln gelesen. Unter 14 sind meine Eltern einverstanden."
		_regeln.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_regeln.button_pressed = false
		_bleiben.add_sibling(_regeln)
		var reihe := HBoxContainer.new()
		reihe.alignment = BoxContainer.ALIGNMENT_CENTER
		reihe.add_theme_constant_override("separation", 24)
		for r in [["Regeln (AGB)", "agb"], ["Datenschutz", "datenschutz"]]:
			var b: LinkButton = vergessen.duplicate(0)
			b.text = r[0]
			b.pressed.connect(func(): Recht.zeige(self, r[1]))
			reihe.add_child(b)
		vergessen.add_sibling(reihe)
	NetworkManager.auth_error.connect(_on_auth_error)
	NetworkManager.profile_loaded.connect(_on_profile_loaded)
	var g: Dictionary = NetworkManager.gemerkt()
	name_input.text = g["name"]
	var von_dort: Dictionary = Anbieter.zurueck()   # Web: die Seite kommt gerade von Apple oder Google
	if not von_dort.is_empty():
		if await _anbieter_weiter(von_dort):
			return
	elif Anbieter.meldung != "":
		_meldung(Anbieter.nimm_meldung())
	_anbieter_knoepfe()
	if g["sitzung"] != "":
		_meldung("Anmeldung läuft ...")
		NetworkManager.merken = true
		load("res://scripts/Ladeschirm.gd").zeige(self, "Anmeldung läuft ...")
		NetworkManager.anmeldung_fortsetzen()
	# Entwickler-Abkuerzung: nur im Godot-Editor, nie in einem exportierten Spiel
	if OS.has_feature("editor"):
		var skip := Button.new()
		skip.text = "Test-Modus: ohne Anmeldung starten"
		skip.pressed.connect(_start_without_login)
		$Mitte/LoginPanel/Rand/VBoxContainer.add_child(skip)
		# Automatisch ueberspringen; Umschalt-Taste (Shift) gedrueckt halten zeigt den Login
		if not Input.is_key_pressed(KEY_SHIFT) and g["sitzung"] == "":
			call_deferred("_start_without_login")

# Knoepfe fuer Apple und Google: nur, was auf dem Server eingerichtet ist (Anbieter.gd)
var _anbieter_da := false
func _anbieter_knoepfe() -> void:
	if _anbieter_da:
		return
	_anbieter_da = true
	await Anbieter.lade()
	if not is_inside_tree() or Anbieter.liste.is_empty():
		return
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 10)
	for a in Anbieter.liste:
		var b: Button = Anbieter.knopf(a, "Mit Apple anmelden" if a == "apple" else "Über Google anmelden")
		b.pressed.connect(func():
			_merken_wie_gewaehlt()
			_meldung("Anmeldung läuft ...")
			_anbieter_weiter(await Anbieter.starte(a)))
		reihe.add_child(b)
	$Mitte/LoginPanel/Rand/VBoxContainer/HBoxContainer.add_sibling(reihe)

# Zurueck von Apple oder Google. true: hier geht es weiter, die gemerkte Anmeldung wird nicht gebraucht
func _anbieter_weiter(a: Dictionary) -> bool:
	var e: Dictionary = await Anbieter.hole(a) if a.get("ok", false) else a
	if not is_inside_tree():
		return true
	if e.has("sitzung"):
		NetworkManager._angemeldet(e)
		return true
	if String(e.get("fehler", "")) == "neu":
		_meldung("")
		var p = load("res://scripts/AnbieterName.gd").new()
		p.schirm = self
		p.gutschein = a
		add_child(p)
		_anbieter_knoepfe()
		return true
	if e.get("ok", false):   # verknuepft: danach normal weiter, die Karte sagt es
		Anbieter.meldung = Anbieter.ergebnis(e)
		_meldung(Anbieter.meldung)
		return false
	_meldung(Anbieter.ergebnis(e), true)
	return false

func _start_without_login() -> void:
	_on_profile_loaded({"city_name": "Smogville", "test_modus": true})

func _on_login_pressed() -> void:
	var wer: String = name_input.text.strip_edges()
	if wer == "" or password_input.text == "":
		_meldung("Bitte Spielername (oder E-Mail) und Passwort eingeben.", true)
		return
	_merken_wie_gewaehlt()
	_meldung("Anmeldung läuft ...")
	load("res://scripts/Ladeschirm.gd").zeige(self, "Anmeldung läuft ...")
	NetworkManager.sign_in(wer, password_input.text)

func _on_signup_pressed() -> void:
	var wer: String = name_input.text.strip_edges()
	if wer == "" or password_input.text == "":
		_meldung("Gib einen Spielernamen oder deine E-Mail und ein Passwort ein.", true)
		return
	var mail: String = _mail.text.strip_edges()
	if wer.contains("@"):   # E-Mail als Spielername: nicht zweimal tippen
		mail = wer
	if mail == "" or not mail.contains("@") or not mail.get_slice("@", 1).contains("."):
		_meldung("Bitte gib eine E-Mail-Adresse ein. Sie gehört nur dir und gilt für ein Konto.", true)
		return
	if _regeln != null and not _regeln.button_pressed:
		_meldung("Lies bitte die Regeln und den Datenschutz und hake das Kästchen an.", true)
		return
	_merken_wie_gewaehlt()
	_meldung("Registrierung läuft ...")
	load("res://scripts/Ladeschirm.gd").zeige(self, "Registrierung läuft ...")
	NetworkManager.sign_up(wer, password_input.text, city_input.text.strip_edges(), mail)

func _karte_einpassen() -> void:
	var karte: Control = $Mitte/LoginPanel
	var f: float = minf(1.0, (get_viewport_rect().size.y - 12.0) / maxf(1.0, karte.size.y))
	karte.pivot_offset = karte.size / 2.0
	karte.scale = Vector2(f, f)

func _merken_wie_gewaehlt() -> void:
	NetworkManager.merken = _bleiben.button_pressed
	if not _bleiben.button_pressed:
		NetworkManager.anmeldung_vergessen()

func _on_auth_error(message: String) -> void:
	load("res://scripts/Ladeschirm.gd").schliesse(self)
	_meldung(message, true)
	if NetworkManager.offline_moeglich() and _offline == null:
		_offline = Button.new()
		_offline.text = "📱 Ohne Internet weiterspielen"
		_offline.add_theme_font_size_override("font_size", 20)
		for f in ["font_color", "font_hover_color", "font_pressed_color"]:
			_offline.add_theme_color_override(f, GRUEN)
		for z in ["normal", "hover", "pressed"]:
			_offline.add_theme_stylebox_override(z, _box(Color(0.93, 0.9, 0.74), Color(0.18, 0.5, 0.28), 2, 12))
		_offline.pressed.connect(func():
			_offline.disabled = true
			NetworkManager.offline_weiter())
		status_label.add_sibling(_offline)
	elif _offline != null and not NetworkManager.offline_moeglich():   # doch wieder Netz, aber neu anmelden
		_offline.queue_free()
		_offline = null

func _on_profile_loaded(profile: Dictionary) -> void:
	# War vorher jemand anderer angemeldet, stehen Jahr, Lager und Besitz noch im Speicher: Das neue Konto uebernahm sie (29.12.2026)
	ResetManager.reset_alles()
	var sanduhr = load("res://scripts/Ladeschirm.gd").zeige(self)
	if not profile.get("test_modus", false):
		_meldung("Spielstand wird geladen ...")
		if not await CloudSpeicher.herunterladen():   # neuerer Stand aus der Cloud, falls vorhanden
			sanduhr.weg()
			_meldung("Dein Spielstand lässt sich gerade nicht laden. Prüfe dein Internet und versuche es noch einmal.", true)
			return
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
		sanduhr.wechsle(next_scene)
	else:
		sanduhr.weg()
		print("Login erfolgreich. Profil geladen: ", profile)

func _intro_seen() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load("user://einstellungen.cfg") != OK:
		return false
	return bool(cfg.get_value("spiel", "intro_gesehen_" + NetworkManager.user_id, false))   # je Konto, nur beim ersten Anmelden
