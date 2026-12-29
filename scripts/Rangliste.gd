extends RefCounted
# Rangliste (Wunsch des Nutzers 29.12.2026): Wer schafft seine Ziele wie viele Tage vor den geplanten zehn Jahren?
# Je Jahrzehnt und gesamt. Die Punkte stehen in Dekadenziel.punkte, gerechnet wird auf dem Server (spiel_rangliste,
# supabase/anmeldung.sql): dort zaehlt je Jahrzehnt das beste Ergebnis, E-Mail-Adressen zeigt er nie an.

# Zwei Spalten nebeneinander: dieses Jahrzehnt und gesamt. Fuellt sich, sobald der Server antwortet.
static func spalten(map, dek: int, zeilen: int, farbe: Color, eigene: Color, nur_gesamt: bool = false) -> Control:
	var reihe := HBoxContainer.new()
	reihe.alignment = BoxContainer.ALIGNMENT_CENTER
	reihe.add_theme_constant_override("separation", 36)
	var listen: Array = []
	for titel in ["🏆 Rangliste %der" % dek, "🏆 Gesamt"]:
		var v := VBoxContainer.new()
		v.custom_minimum_size = Vector2(420 if nur_gesamt else 240, 0)
		v.visible = titel == "🏆 Gesamt" or not nur_gesamt
		reihe.add_child(v)
		_zeile(v, titel, "", 17, farbe)
		var l := VBoxContainer.new()
		v.add_child(l)
		_zeile(l, "…", "", 15, farbe)
		listen.append(l)
	_lade(map, dek, zeilen, farbe, eigene, listen)
	return reihe

static func _lade(map, dek: int, zeilen: int, farbe: Color, eigene: Color, listen: Array) -> void:
	var a := {"ok": false, "fehler": "sitzung"}
	if NetworkManager.access_token != "":
		var senden: Dictionary = {} if map._ist_admin() else map.ziel.punkte   # Admin und Simulation zaehlen nicht mit
		a = await NetworkManager.rufe("spiel_rangliste", {"p_sitzung": NetworkManager.access_token, "p_punkte": senden, "p_dek": dek})
	if not is_instance_valid(listen[0]) or not is_instance_valid(listen[1]):
		return
	for i in 2:
		fuelle(listen[i], a, ["dek", "gesamt"][i], zeilen, farbe, eigene)

static func fuelle(l: VBoxContainer, a: Dictionary, was: String, zeilen: int, farbe: Color, eigene: Color) -> void:
	for k in l.get_children():
		k.queue_free()
	if not a.get("ok", false):
		_zeile(l, "Nur angemeldet zu sehen." if a.get("fehler", "") == "sitzung" else "Gerade kein Internet.", "", 14, farbe)
		return
	var liste: Array = a.get(was, [])
	if liste.is_empty():
		_zeile(l, "Noch niemand dabei.", "", 14, farbe)
	var n := 0
	for e in liste:
		n += 1
		if n > zeilen and not bool(e["ich"]):   # der eigene Platz steht immer da
			continue
		_zeile(l, "%d.  %s" % [int(e["platz"]), String(e["name"])], zahl(int(e["punkte"])), 15, eigene if bool(e["ich"]) else farbe)

static func zahl(n: int) -> String:
	return "+%d" % n if n > 0 else str(n)

static func _zeile(v: Control, links: String, rechts: String, groesse: int, farbe: Color) -> void:
	var h := HBoxContainer.new()
	v.add_child(h)
	for t in [links, rechts]:
		if t == "":
			continue
		var l := Label.new()
		l.text = t
		l.add_theme_font_size_override("font_size", groesse)
		l.add_theme_color_override("font_color", farbe)
		if t == links:
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			l.clip_text = true
			l.custom_minimum_size = Vector2(170, 0)
		h.add_child(l)

# Eigenes Fenster (Karte im Reiter "Preise"): Jahrzehnt waehlen, eigene Punkte und Rangliste
# finale = nach dem Siegerbild 2040: nur die Rangliste ueber alle Jahrzehnte
static func oeffne(map, dek: int, finale: bool = false) -> void:
	var alt = map.get_node_or_null("RanglisteFenster")
	if alt != null:
		alt.name = "weg"
		alt.queue_free()
	var f := Control.new()
	f.name = "RanglisteFenster"
	f.size = map.get_viewport().get_visible_rect().size
	f.z_index = 100
	f.mouse_filter = Control.MOUSE_FILTER_STOP
	var dunkel := ColorRect.new()
	dunkel.color = Color(0, 0, 0, 0.55)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.add_child(dunkel)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.add_child(mitte)
	var feld := PanelContainer.new()
	feld.add_theme_stylebox_override("panel", map._leisten_kasten(Color(0.11, 0.2, 0.17), Color(1.0, 0.79, 0.23), 3))
	mitte.add_child(feld)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(620, 0)
	v.add_theme_constant_override("separation", 10)
	feld.add_child(v)
	var hell := Color(1.0, 0.97, 0.86)
	var kopf := HBoxContainer.new()
	v.add_child(kopf)
	_zeile(kopf, "🏆 Das Gesamtranking" if finale else "🏆 Wer ist schneller als der Plan?", "", 22, hell)
	kopf.get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var zu := Button.new()
	zu.text = "✖"
	zu.focus_mode = Control.FOCUS_NONE
	zu.custom_minimum_size = Vector2(44, 44)
	zu.pressed.connect(f.queue_free)
	kopf.add_child(zu)
	var wahl := HBoxContainer.new()
	v.add_child(wahl)
	for d in range(1980, map.ziel.dek() + 1, 10):   # je Jahrzehnt ein Knopf mit den eigenen Punkten
		var b := Button.new()
		var p = map.ziel.punkte.get(str(d))
		b.text = "%der\n%s" % [d, zahl(int(p)) if p != null else ("läuft" if d == map.ziel.dek() and not map._ended else "–")]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 52)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		b.set_pressed_no_signal(d == dek and not finale)
		b.pressed.connect(func(): oeffne(map, d))
		wahl.add_child(b)
	if finale:
		_zeile(v, "Deine Punkte zusammen: %s" % zahl(map.ziel.gesamt()), "", 20, Color(1.0, 0.79, 0.23))
	v.add_child(spalten(map, dek, 8, hell, Color(1.0, 0.79, 0.23), finale))
	map.add_child(f)
