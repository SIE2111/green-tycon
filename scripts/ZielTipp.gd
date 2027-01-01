extends RefCounted
# "Tipp" bei jedem Jahrzehnt-Ziel (Wunsch des Nutzers 1.1.2027): sagt mit echten Zahlen, was Max genau tun soll,
# und fuehrt mit einem Knopf dorthin.

const MAX_ZEILEN := 6

var map   # BuildingMap
var _fenster: PanelContainer = null

func _init(karte = null) -> void:
	map = karte

func zu() -> void:
	if _fenster != null and is_instance_valid(_fenster):
		_fenster.queue_free()
	_fenster = null

# ---- Was tun? Zurueck kommt [Erklaerung, [[Text, Knopf, Aktion], ...], Schluss] ----

func schritte(z: Array) -> Array:
	var k: String = z[0]
	var ziel: float = float(z[1])
	var ist: float = map.ziel.stand(k)
	match k:
		"co2":
			return _co2(ist, ziel)
		"staub":
			return _werte(k, (ist - ziel) / map.klima.STAUB_JE_PUNKT)
		"muell":
			return _werte(k, (ist - ziel) / map.klima.MUELL_JE_PUNKT)
		"wasser", "strom":
			return _werte(k, ziel - ist)
		"einwohner":
			return _einwohner(ziel)
		"zufrieden":
			return _zufrieden()
		"bauwerke":
			return _bauwerke(int(ceil(ziel - ist)))
		"ideen":
			return _ideen(int(ceil(ziel - ist)))
	return ["", [], ""]

func _geld(betrag: float) -> String:
	return map.projekte.punkte(betrag)

func _zeig(id: String) -> Callable:
	return func():
		_alles_zu()
		map._ansehen(id)

func _bau_zeile(t: String, zusatz: String) -> Array:
	var nm: String = String(map.NEW_BUILDINGS[t][0])
	var fehlt: String = "" if map._bau_sperre(t) == "" else " (erst Material oder Erfindung besorgen)"
	return ["🏗️ %s · %s € · %s%s" % [nm, _geld(map._bau_preis(t)), zusatz, fehlt], "Dorthin", func():
		_alles_zu()
		map._katalog_auf("bauen", nm)]

# Bauwerke, die Max jetzt noch (einmal) bauen kann
func _baubar() -> Array:
	return map.NEW_BUILDINGS.keys().filter(func(t):
		return map._build_ok(t) and not t in map.treff.HAEUSER and (map._bau_objekt(t).is_empty() or map._mehrmals(t)))

# Die guenstigsten zuerst (Preis je Punkt), ohne Sperre vor gesperrten; so viele, bis es reicht
func _auswahl(punkte: Callable, bedarf: float) -> Array:
	var l: Array = _baubar().filter(func(t): return float(punkte.call(t)) > 0.0)
	l.sort_custom(func(a, b):
		var sa: bool = map._bau_sperre(a) != ""
		var sb: bool = map._bau_sperre(b) != ""
		if sa != sb:
			return sb
		return map._bau_preis(a) / float(punkte.call(a)) < map._bau_preis(b) / float(punkte.call(b)))
	var aus: Array = []
	var summe := 0.0
	for t in l:
		aus.append(t)
		summe += float(punkte.call(t))
		if summe >= bedarf or aus.size() >= MAX_ZEILEN:
			break
	return aus

# CO2: Die Werke setzen eine Untergrenze. Liegt sie ueber dem Ziel, hilft nur Umbauen.
func _co2(ist: float, ziel: float) -> Array:
	var boden: float = map._co2_boden()
	if boden <= ziel:
		var l: Array = _auswahl(func(t): return float(map.NEW_BUILDINGS[t][2]), ist - ziel)
		return ["Dir fehlen noch %d t." % int(ceil(ist - ziel)),
			l.map(func(t): return _bau_zeile(t, "CO2 -%d t" % int(map.NEW_BUILDINGS[t][2]))),
			"Auch jedes Modernisieren spart CO2."]
	var je_t: float = (1.0 - map.UMBAU_REST) * map.CO2_BODEN_ANTEIL   # so viel sinkt die Untergrenze je Tonne eines Werks
	var fehlt: float = boden - ziel
	var werke: Array = []
	var laeuft := 0
	for o in map.objs:
		if float(o["emission"]) <= 0.0:
			continue
		if map._im_umbau(o) and String(o.get("modern", "")) == "umbau":
			fehlt -= float(o["emission"]) * je_t
			laeuft += 1
		elif not map._unverkaeuflich(o):
			var preis: float = map._altpreis(o) * 0.5
			if String(o["owner"]) != "player":
				preis += float(o.get("price", 0.0))
			werke.append([o, preis])
	var erklaerung := "Neue Bauwerke helfen beim CO2 gerade nicht: Die alten Werke halten die Stadt bei %d t fest. Unter %d t kommst du nur durch Umbauen." % [int(ceil(boden)), int(ceil(boden))]
	if fehlt <= 0.0:
		return [erklaerung, [], "Die Umbauten, die schon laufen, reichen. Warte, bis sie fertig sind."]
	werke.sort_custom(func(a, b): return a[1] / float(a[0]["emission"]) < b[1] / float(b[0]["emission"]))
	var wahl: Array = []
	var drin := 0.0
	for w in werke:
		if drin >= fehlt:
			break
		wahl.append(w)
		drin += float(w[0]["emission"]) * je_t
	var teuer: Array = wahl.duplicate()   # was nicht noetig ist, wieder weg, das Teuerste zuerst
	teuer.sort_custom(func(a, b): return a[1] > b[1])
	for w in teuer:
		var wert: float = float(w[0]["emission"]) * je_t
		if drin - wert >= fehlt:
			wahl.erase(w)
			drin -= wert
	var summe := 0.0
	var zeilen: Array = []
	for w in wahl:
		var o: Dictionary = w[0]
		summe += w[1]
		var was: String = "umbauen" if String(o["owner"]) == "player" else "kaufen und umbauen"
		zeilen.append(["🏭 %s %s · zusammen %s € · CO2 -%d t" % [o["name"], was, _geld(w[1]), int(round(float(o["emission"]) * je_t))], "Zeigen", _zeig(String(o["id"]))])
	var schluss: String = "Zusammen %s €. " % _geld(summe)
	var hat: float = float(map.dash.player_capital)
	schluss += "Das Geld hast du." if hat >= summe else "Dir fehlen noch %s €." % _geld(summe - hat)
	if laeuft > 0:
		schluss += " Laufende Umbauten sind schon mitgerechnet."
	if drin < fehlt:
		schluss += " Das reicht noch nicht ganz: Mehr Werke gibt es erst später."
	return [erklaerung, zeilen, schluss]

func _werte(k: String, bedarf: float) -> Array:
	var roh: String = map.klima.ROH.get(k, k)
	var punkte := func(t): return float(map.klima.BAUWERK[roh].get(t, 0))
	var zeilen: Array = _auswahl(punkte, bedarf).map(func(t): return _bau_zeile(t, "bringt %d Punkte" % int(punkte.call(t))))
	var erf: Array = map.ziel.erfindungen(k).filter(func(p): return map.klima.ERFINDUNG[roh].has(p) and not p in map.researched and not p in map._pending)
	for p in erf.slice(0, 2):
		zeilen.append(["💡 %s erfinden · bringt %d Punkte" % [map.PRODUCTS[p][0], int(map.klima.ERFINDUNG[roh][p])], "Dorthin", _zu_erfinden()])
	return ["Dir fehlen noch etwa %d Punkte." % int(ceil(bedarf)), zeilen, "Auch Modernisieren bringt ein Viertel mehr."]

func _einwohner(ziel: float) -> Array:
	var zeilen: Array = []
	var platz: float = map._wohnraum()
	var stellen: float = float(map._arbeit_summe()) / map.ERWERB_ANTEIL
	if platz < ziel + 50.0:
		for t in _auswahl(func(t): return float(map.WOHNPLAETZE.get(t, 0)), ziel + 50.0 - platz).slice(0, 3):
			zeilen.append(_bau_zeile(t, "Platz für %d Menschen" % int(map.WOHNPLAETZE[t])))
	if stellen < ziel:
		for t in _auswahl(func(t): return float(map._arbeitsplaetze({"type": t, "owner": "player", "id": "", "level": 1, "groesse": 3})), (ziel - stellen) * map.ERWERB_ANTEIL).slice(0, 3):
			zeilen.append(_bau_zeile(t, "neue Arbeitsplätze"))
	var schluss := ""
	if map._luft_not() > 0.05:
		schluss = "Feinstaub über 60 µg bremst den Zuzug."
	if zeilen.is_empty():
		return ["Wohnungen und Arbeit reichen. Die Leute ziehen jeden Monat zu, du musst nur etwas warten.", zeilen, schluss]
	return ["Neue Leute brauchen eine Wohnung und Arbeit.", zeilen, schluss]

func _zufrieden() -> Array:
	var freude := func(t): return float(map.BauKatalogScript.FREUDE.get(t, 0))
	var zeilen: Array = _auswahl(freude, 20.0).slice(0, 4).map(func(t): return _bau_zeile(t, "macht die Leute froh"))
	var werte: Array = ["luft", "wasser", "recycling", "strom"]
	werte.sort_custom(func(a, b): return map.klima.wert(a) < map.klima.wert(b))
	var schluss := "Am schwächsten ist gerade: %s." % map.klima.WERTE[werte[0]]["name"]
	if float(map._leute()["ohne"]) > 0.0:
		schluss = "Manche haben keine Arbeit: Bau eine Firma."
	return ["Freizeit-Angebote und eine saubere Stadt machen zufrieden.", zeilen, schluss]

func _bauwerke(fehlt: int) -> Array:
	var l: Array = _baubar().filter(func(t): return map._bau_objekt(t).is_empty())
	l.sort_custom(func(a, b):
		var sa: bool = map._bau_sperre(a) != ""
		var sb: bool = map._bau_sperre(b) != ""
		if sa != sb:
			return sb
		return map._bau_preis(a) < map._bau_preis(b))
	return ["Dir fehlen noch %d verschiedene Bauwerke. Die günstigsten, die du noch nicht hast:" % fehlt,
		l.slice(0, mini(MAX_ZEILEN, maxi(fehlt, 3))).map(func(t): return _bau_zeile(t, "neu")), ""]

func _zu_erfinden() -> Callable:
	return func():
		_alles_zu()
		map._ziel_hilfe("ideen")

func _ideen(fehlt: int) -> Array:
	var offen: Array = map._erf_offen().filter(func(p): return not p in map.researched and not p in map._pending)
	var geht: Array = offen.filter(func(p): return map._missing(p).is_empty())
	var zeilen: Array = geht.slice(0, MAX_ZEILEN).map(func(p): return ["💡 %s erfinden · etwa %d Tage" % [map.PRODUCTS[p][0], map._inv_tage(p)], "Dorthin", _zu_erfinden()])
	for p in offen.filter(func(p): return not p in geht).slice(0, MAX_ZEILEN - zeilen.size()):
		zeilen.append(["🔒 %s · erst: %s" % [map.PRODUCTS[p][0], ", ".join(map._missing(p))], "Dorthin", _zu_erfinden()])
	var schluss := ""
	if map._erf_plaetze() == 1 and not map._halle().is_empty():
		schluss = "Mit zwei Mitarbeitern erfindet ein Team gleichzeitig eine zweite Sache."
	return ["Dir fehlen noch %d Erfindungen." % fehlt, zeilen, schluss]

# ---- Fenster ----

func _alles_zu() -> void:
	zu()
	map.projekte.zu()

func oeffne(z: Array) -> void:
	zu()
	var was: Array = schritte(z)
	var pc := PanelContainer.new()
	_fenster = pc
	pc.z_index = 75   # ueber der Uebersicht (z 70)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.13, 0.18, 0.15)
	sb.set_border_width_all(3)
	sb.border_color = Color(0.95, 0.78, 0.25)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(14)
	pc.add_theme_stylebox_override("panel", sb)
	var breit: float = minf(760.0, map.get_viewport().get_visible_rect().size.x - map.fenster_links() - 20.0)
	pc.custom_minimum_size = Vector2(breit, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	pc.add_child(v)
	var kopf := HBoxContainer.new()
	v.add_child(kopf)
	var titel: Label = map.projekte._text("💡 Tipp: %s: %s" % [map.ziel.name_von(z[0]), map.ziel.stand_text(z)], 18, map.projekte.GELB)
	titel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(titel)
	var x := Button.new()
	x.text = "✖"
	x.focus_mode = Control.FOCUS_NONE
	x.custom_minimum_size = Vector2(52, 44)
	x.pressed.connect(zu)
	kopf.add_child(x)
	v.add_child(_zeile(String(was[0]), breit - 40.0))
	for s in was[1]:
		var reihe := HBoxContainer.new()
		reihe.add_theme_constant_override("separation", 10)
		v.add_child(reihe)
		var l: Label = _zeile(String(s[0]), breit - 180.0)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		reihe.add_child(l)
		var b := Button.new()
		b.text = String(s[1])
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(120, 44)
		b.pressed.connect(s[2])
		reihe.add_child(b)
	if String(was[2]) != "":
		v.add_child(_zeile(String(was[2]), breit - 40.0, Color(0.78, 0.86, 0.76)))
	map._area.add_child(pc)
	pc.move_to_front()
	map.fenster_mitte(pc)
	map.fenster_rollbar(pc)

func _zeile(text: String, breit: float, farbe := Color(1, 1, 1)) -> Label:
	var l: Label = map.projekte._text(text, 15, farbe)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(breit, 0)
	return l
