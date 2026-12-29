extends CanvasLayer
# Nachricht an den Support (Wunsch des Nutzers 29.12.2026, wie in Mein Kochbuch): Formular im Spiel statt E-Mail-Programm,
# Geraet und Fassung gehen mit (Edge Function support-mail). Bei Fehlern fragt eine kleine Leiste, ob der Spieler sie melden will;
# von selbst wird nie etwas geschickt. Fehler im Programm meldet Godot nur im Testspiel, in der fertigen App merkt
# das Spiel Abstuerze (naechster Start) und wichtige Fehler ueber Support.melde(...).

const MAIL := "support@homearchive.at"
const LAEUFT := "user://laeuft.txt"   # liegt nur da, solange das Spiel vorne laeuft; beim Start noch da = abgestuerzt
const BRAUN := Color(0.15, 0.11, 0.07, 0.98)
const GOLD := Color(0.72, 0.53, 0.25)
const HOECHSTENS := 12                # so viele verschiedene Fehler merken

class Horcher extends Logger:
	var ziel: Node
	var anzahl := 0
	func _log_error(funktion: String, datei: String, zeile: int, code: String, grund: String, _e: bool, art: int, _b: Array[ScriptBacktrace]) -> void:
		if art == ERROR_TYPE_WARNING or anzahl > 200:
			return
		anzahl += 1
		ziel.call_deferred("_gemerkt", "%s (%s:%d, %s)" % [grund if grund != "" else code, datei.get_file(), zeile, funktion], art == ERROR_TYPE_SCRIPT)

var fehler: Array = []
var _gefragt := false      # hoechstens einmal je Spielstart von selbst fragen
var _leiste: PanelContainer
var _fenster: Control
var _horcher: Horcher

func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() == "headless":
		return
	_horcher = Horcher.new()
	_horcher.ziel = self
	OS.add_logger(_horcher)
	if _absturz_pruefen():
		var alt := FileAccess.get_file_as_string(LAEUFT)
		if alt != "":
			fehler.append(alt.left(1500))
		melde.call_deferred("Das Spiel ist beim letzten Mal abgestürzt")
	_vorne(true)

func _absturz_pruefen() -> bool:
	return _merkt_absturz() and FileAccess.file_exists(LAEUFT)

func _merkt_absturz() -> bool:   # im Browser und im Testspiel endet das Spiel oft ohne Abschied
	return not OS.has_feature("web") and not OS.is_debug_build()

func _vorne(ja: bool) -> void:
	if not _merkt_absturz():
		return
	if ja:
		var f := FileAccess.open(LAEUFT, FileAccess.WRITE)
		if f != null:
			f.store_string("\n".join(fehler).left(1500))
	elif FileAccess.file_exists(LAEUFT):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LAEUFT))

func _notification(was: int) -> void:
	if was in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_EXIT_TREE]:
		_vorne(false)
	elif was in [NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN] and is_inside_tree():
		_vorne(true)

func _gemerkt(text: String, zeigen: bool) -> void:
	if text in fehler or fehler.size() >= HOECHSTENS:
		return
	fehler.append(text)
	_vorne(true)
	if zeigen:
		melde("Im Spiel ist ein Fehler passiert")

# Etwas ging schief: kleine Leiste mit der Frage, ob der Spieler es melden will
func melde(was: String, genau: String = "") -> void:
	if genau != "" and not genau in fehler and fehler.size() < HOECHSTENS:
		fehler.append(genau)
	if _gefragt or is_instance_valid(_fenster) or load("res://scripts/TileWorld.gd").SIM:
		return
	_gefragt = true
	_leiste = PanelContainer.new()
	_leiste.add_theme_stylebox_override("panel", _kasten(BRAUN, GOLD, 14, 12))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_leiste.add_child(v)
	v.add_child(_text("⚠️ %s." % tr(was), 17))
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 8)
	v.add_child(r)
	r.add_child(_knopf("📤️ An den Support melden", func():
		_leiste.queue_free()
		oeffne(was), true))
	r.add_child(_knopf("Nein danke", _leiste.queue_free))
	add_child(_leiste)
	_leiste.reset_size()

func _process(_d: float) -> void:
	var s := get_viewport().get_visible_rect().size
	if is_instance_valid(_leiste):
		_leiste.position = Vector2((s.x - _leiste.size.x) / 2.0, s.y - _leiste.size.y - 110.0)

# Das Formular; betreff ist bei einem Fehler schon ausgefuellt
func oeffne(betreff: String = "") -> void:
	if is_instance_valid(_fenster):
		return
	_fenster = Control.new()
	_fenster.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fenster)
	var dunkel := ColorRect.new()
	dunkel.color = Color(0, 0, 0, 0.6)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fenster.add_child(dunkel)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _kasten(BRAUN, GOLD, 18, 18))
	pc.set_anchors_preset(Control.PRESET_CENTER_TOP)   # oben, damit die Handy-Tastatur nichts verdeckt
	pc.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pc.offset_top = 12
	_fenster.add_child(pc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(620, 0)
	v.add_theme_constant_override("separation", 9)
	pc.add_child(v)
	v.add_child(_text("📤️ Nachricht an den Support", 23, Color(1, 0.86, 0.5)))
	var hinweis := _text("Was klappt nicht, oder was wünschst du dir? Gerät und Fassung des Spiels schicken wir mit.", 16)
	v.add_child(hinweis)
	var b := LineEdit.new()
	b.placeholder_text = "Worum geht es?"
	b.text = tr(betreff)
	b.max_length = 120
	b.custom_minimum_size = Vector2(0, 44)
	v.add_child(b)
	var t := TextEdit.new()
	t.placeholder_text = "Was hast du gemacht, und was ist dann passiert?" if betreff != "" else "Deine Nachricht"
	t.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	t.custom_minimum_size = Vector2(0, 150)
	v.add_child(t)
	var stand := _text("", 16, Color(1, 0.62, 0.45))
	stand.visible = false
	v.add_child(stand)
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 10)
	v.add_child(r)
	var weg := _knopf("Schließen", _fenster.queue_free)
	var senden := _knopf("📤️ Absenden", Callable(), true)
	senden.pressed.connect(func():
		var nachricht: String = t.text.strip_edges()
		if nachricht == "" and betreff != "":
			nachricht = tr(betreff)   # ein Fehlerbericht geht auch ohne eigene Worte
		if nachricht == "":
			stand.text = "Schreib bitte noch etwas in das große Feld."
			stand.visible = true
			return
		senden.disabled = true
		senden.text = "Wird gesendet ..."
		var a: Dictionary = await _schicke(b.text, nachricht)
		if not is_instance_valid(t):
			return
		stand.visible = true
		if a.get("ok", false):
			stand.add_theme_color_override("font_color", Color(0.6, 0.95, 0.5))
			stand.text = "Danke, deine Nachricht ist unterwegs! Die Antwort kommt an deine E-Mail-Adresse."
			fehler.clear()
			for x in [hinweis, b, t, senden]:
				x.visible = false
			return
		senden.disabled = false
		senden.text = "📤️ Noch einmal versuchen"
		var f := String(a.get("fehler", ""))
		stand.text = {"netz": "Keine Verbindung zum Internet. Deine Nachricht bleibt hier stehen.", "zu_viele": "Heute sind schon 10 Nachrichten verschickt. Morgen geht es wieder."}.get(f, "Das Senden hat nicht geklappt. Du kannst die Nachricht auch mit deinem E-Mail-Programm schicken.")
		if f != "netz" and f != "zu_viele" and r.get_child_count() == 2:
			var m := _knopf("E-Mail-Programm öffnen", func(): OS.shell_open("mailto:%s?subject=%s&body=%s" % [MAIL, ("[Green Tycoon] " + b.text).uri_encode(), (t.text + "\n\n" + angaben().left(1200)).uri_encode()]))
			r.add_child(m)
			r.move_child(m, 1))
	r.add_child(senden)
	r.add_child(weg)

func _schicke(betreff: String, nachricht: String) -> Dictionary:
	if NetworkManager.access_token == "":
		return {"ok": false, "fehler": "sitzung"}
	return await NetworkManager.server_funktion("support-mail", {"sitzung": NetworkManager.access_token, "betreff": betreff, "nachricht": nachricht,
		"angaben": angaben(), "sprache": "en" if Sprache.an else "de"})

# Was der Support sonst nachfragen muesste; keine Namen, keine Schluessel
func angaben() -> String:
	var s := DisplayServer.window_get_size()
	var z: Array = ["Fassung: %s" % ProjectSettings.get_setting("application/config/version", "?"),
		"Gerät: %s %s, %s" % [OS.get_name(), OS.get_version(), OS.get_model_name()], "Bildschirm: %d x %d" % [s.x, s.y],
		"Sprache: %s" % ("en" if Sprache.an else "de"), "Datum im Spiel: %d" % int(TimelineManager.current_year)]
	if CloudSpeicher.letzter_fehler != "":
		z.append("Cloud: " + CloudSpeicher.letzter_fehler)
	if not fehler.is_empty():
		z.append("Fehler:\n- " + "\n- ".join(fehler))
	return "\n".join(z).left(5500)

func _text(t: String, groesse: int, farbe := Color(0.95, 0.91, 0.82)) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(420, 0)
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	return l

func _knopf(t: String, tat: Callable, gruen := false) -> Button:
	var k := Button.new()
	k.text = t
	k.focus_mode = Control.FOCUS_NONE
	k.custom_minimum_size = Vector2(0, 48)
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for z in [["normal", 0.0], ["hover", 0.06], ["pressed", -0.05], ["disabled", -0.08]]:
		k.add_theme_stylebox_override(z[0], _kasten((Color(0.18, 0.45, 0.22) if gruen else Color(0.28, 0.21, 0.14)).lightened(maxf(z[1], 0.0)).darkened(maxf(-z[1], 0.0)), GOLD, 12, 8))
	if tat.is_valid():
		k.pressed.connect(tat)
	return k

func _kasten(farbe: Color, rand: Color, rund: int, innen: int) -> StyleBoxFlat:
	var k := StyleBoxFlat.new()
	k.bg_color = farbe
	k.border_color = rand
	k.set_border_width_all(2)
	k.set_corner_radius_all(rund)
	k.set_content_margin_all(innen)
	return k
