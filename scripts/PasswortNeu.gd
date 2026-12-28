extends CanvasLayer
# "Passwort vergessen?" (Wunsch des Nutzers 28.12.2026): Code an die E-Mail des Kontos schicken (Edge Function passwort-mail),
# danach mit Code und neuem Passwort gleich angemeldet (spiel_passwort_neu). Wird vom LoginScreen geoeffnet.

const GRUEN := Color(0.1, 0.4, 0.2)
const DUNKEL := Color(0.15, 0.2, 0.1)

var schirm        # LoginScreen, fuer Farben und Meldung
var wer := ""
var _v: VBoxContainer
var _pc: PanelContainer
var _satz: Label

func _ready() -> void:
	layer = 50
	var dunkel := ColorRect.new()
	dunkel.color = Color(0, 0, 0, 0.55)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dunkel)
	_pc = PanelContainer.new()
	_pc.add_theme_stylebox_override("panel", schirm._box(schirm.CREME, Color(0.18, 0.5, 0.28), 4, 18, 20))
	add_child(_pc)
	_v = VBoxContainer.new()
	_v.custom_minimum_size = Vector2(480, 0)
	_v.add_theme_constant_override("separation", 10)
	_pc.add_child(_v)
	_schritt_name()

func _process(_d: float) -> void:   # oben, damit die Handy-Tastatur nichts verdeckt
	_pc.reset_size()
	_pc.position = Vector2((_pc.get_viewport_rect().size.x - _pc.size.x) / 2.0, 16.0)

func _leeren(titel: String, satz: String) -> void:
	for c in _v.get_children():
		_v.remove_child(c)
		c.queue_free()
	var t := Label.new()
	t.text = titel
	t.add_theme_font_size_override("font_size", 24)
	t.add_theme_color_override("font_color", GRUEN)
	_v.add_child(t)
	_satz = Label.new()
	_satz.text = satz
	_satz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_satz.custom_minimum_size = Vector2(480, 0)
	_satz.add_theme_font_size_override("font_size", 17)
	_satz.add_theme_color_override("font_color", DUNKEL)
	_v.add_child(_satz)

func _feld(tipp: String, text: String = "") -> LineEdit:
	var e: LineEdit = schirm.name_input.duplicate(0)
	e.placeholder_text = tipp
	e.text = text
	_v.add_child(e)
	return e

func _knoepfe(ja_text: String, ja: Callable) -> void:
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 10)
	_v.add_child(reihe)
	var h: Node = schirm.get_node("Mitte/LoginPanel/Rand/VBoxContainer/HBoxContainer")
	for k in [[h.get_node("login_button"), ja_text, ja], [h.get_node("signup_button"), "Zurück", queue_free]]:
		var b: Button = k[0].duplicate(0)
		b.text = k[1]
		b.custom_minimum_size = Vector2(0, 48)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(k[2])
		reihe.add_child(b)

func _fehler(text: String) -> void:
	_satz.text = text
	_satz.add_theme_color_override("font_color", schirm.FEHLER)

func _schritt_name() -> void:
	_leeren("🔑 Passwort vergessen?", "Wir schicken dir einen Code an die E-Mail-Adresse von deinem Konto.")
	var feld := _feld("Spielername oder E-Mail", wer)
	var los := func(_x = null):
		wer = feld.text.strip_edges()
		if wer == "":
			_fehler("Bitte gib deinen Spielernamen oder deine E-Mail ein.")
			return
		_satz.text = "Einen Moment ..."
		var a: Dictionary = await NetworkManager.passwort_code(wer)
		if not is_inside_tree():
			return
		if a.get("ok", false):
			_schritt_code()
		else:
			_fehler(NetworkManager._deutsch(String(a.get("fehler", ""))))
	feld.text_submitted.connect(los)
	_knoepfe("📤️ Code schicken", los)

func _schritt_code() -> void:
	_leeren("🔑 Neues Passwort", "Gibt es das Konto, dann kommt gleich eine E-Mail mit einem Code. Schau auch im Spam-Ordner nach.")
	var code := _feld("Code aus der E-Mail")
	code.max_length = 12
	code.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	var neu := _feld("Neues Passwort (mindestens 6 Zeichen)")
	neu.secret = true
	neu.max_length = 60
	_knoepfe("✔ Passwort ändern", func():
		_satz.text = "Einen Moment ..."
		var a: Dictionary = await NetworkManager.passwort_neu(wer, code.text.replace(" ", ""), neu.text)
		if not is_inside_tree():
			return
		if a.get("ok", false):
			queue_free()
		else:
			_fehler(NetworkManager._deutsch(String(a.get("fehler", "")))))
