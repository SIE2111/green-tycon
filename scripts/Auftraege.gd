extends RefCounted
# Das Auftragsbrett (Wunsch des Nutzers 23.12.2026): Max hilft den Leuten der Stadt und macht dabei selbst etwas
# auf der Karte. Kleine Auftraege kosten 1 bis 3 Stunden von seinem Tag, jede Woche haengen zwei neue am Brett.
# Dazu das grosse Stadtprojekt ab 1985 "Der Fluss lebt wieder": vier Schritte, Max zahlt mit.
# Lohn, Kosten und Punkte sind Spielwerte; die Fakten stehen mit Quelle in docs/klimawissen.md.

const WOCHE := 7.0
const JE_WOCHE := 2
const BAEUME_MAX := 40       # so viele Baeume passen ueber Auftraege an die Strassen
const WALD_MAX := 40         # und so viele in Sepps Wald
# Holz von Sepp (Wunsch des Nutzers 23.12.2026: Saegewerk am Anfang einbinden): Wer im Wald oder im Saegewerk hilft,
# bekommt Holz. Jede Ladung macht das naechste Holz-Gebaeude billiger. Gehoert Max das Saegewerk, gilt es immer.
const HOLZ_RABATT := 0.2
const HOLZ_MAX := 5
const HOLZBAU := ["wuerstelbude", "radwerkstatt", "schrebergarten", "baeckerei", "milchhof", "flohmarkt", "busbahnhof", "gasthaus", "spielplatz", "einfamilienhaus"]
# id: [Name, Zeichen, Stunden, Lohn 1980, Bitte, Umwelt-Satz am Ende]
const KLEIN := {
	"wasser": ["Wasser prüfen", "🧪", 1, 50.0, "Irgendwo läuft Dreck in den Fluss. Nimm drei Proben und finde die Stelle.", "So suchen auch echte Umweltämter: Probe für Probe flussaufwärts, bis das Wasser wieder sauber ist."],
	"trennen": ["Müll trennen", "♻️", 1, 50.0, "Am Wertstoffhof ist alles durcheinander. Wirf zehn Dinge in die richtige Tonne.", "Nur was richtig getrennt ist, kann wieder zu neuem Glas, Papier oder Metall werden."],
	"baeume": ["Bäume pflanzen", "🌳", 2, 100.0, "Die Straße ist kahl und im Sommer heiß. Pflanz fünf Bäume.", "Bäume spenden Schatten, kühlen die Straße und holen CO2 aus der Luft."],
	"wald": ["Sepps Wald aufforsten", "🌲", 2, 100.0, "Sepp vom Sägewerk hat Bäume gefällt. Pflanz fünf neue. Er schenkt dir dafür Holz.", "Für jeden gefällten Baum wächst ein neuer nach, und im Holz bleibt das CO2 gespeichert."],
	"muell": ["Müll am Fluss sammeln", "🗑️", 3, 150.0, "Nach dem Hochwasser liegt überall Müll. Sammle acht Säcke ein.", "Was am Ufer liegen bleibt, spült der Fluss am Ende ins Meer."],
}

const FLUSS_AB := 1985
# [Name, Kosten, Tage, Stunden am Tag, Was passiert, Meldung am Ende, Wasser %]
const FLUSS := [
	["Müll aus dem Fluss holen", 10000.0, 60.0, 2.0, "Taucher und Bagger holen Reifen, Fässer und Schrott heraus.", "Der Schrott ist aus dem Fluss!", 1.0],
	["Ufer bepflanzen", 25000.0, 120.0, 2.0, "Die Betonkante kommt weg, dafür wachsen Schilf, Blumen und Weiden.", "Am Ufer wächst es wieder! Die Wurzeln halten die Erde fest, und Tiere finden Verstecke.", 2.0],
	["Kiesbänke und Fischtreppe", 20000.0, 90.0, 1.0, "Im Kies legen Fische ihre Eier ab. Über die Treppe kommen sie am Wehr vorbei.", "Kiesbänke und Fischtreppe sind fertig! Jetzt können Fische wandern.", 2.0],
	["Fische zurückbringen", 5000.0, 30.0, 1.0, "Junge Bachforellen ziehen ein. Sie brauchen sauberes, kühles Wasser.", "Die Fische sind zurück! Schau auf den Fluss, dort springen sie.", 1.0],
]
const FLUSS_FREUDE := 1.0    # Zufriedenheit je Schritt

# Muell trennen: [Zeichen, Name, Tonne 1980, Tonne ab dem Gelben Sack (1991)]
const TONNEN := {"papier": ["📰", "Altpapier"], "glas": ["🫙", "Altglas"], "kompost": ["🍂", "Kompost"], "metall": ["🔩", "Altmetall"], "gelb": ["🟡", "Gelber Sack"], "rest": ["🗑️", "Restmüll"]}
const DINGE := [
	["📰", "Alte Zeitung", "papier", "papier"], ["📒", "Volles Schulheft", "papier", "papier"], ["📦", "Pappkarton", "papier", "papier"], ["✉️", "Briefumschlag", "papier", "papier"],
	["🫙", "Leeres Marmeladenglas", "glas", "glas"], ["🍾", "Glasflasche ohne Pfand", "glas", "glas"], ["🥒", "Leeres Gurkenglas", "glas", "glas"],
	["🍎", "Apfelrest", "kompost", "kompost"], ["🥔", "Kartoffelschalen", "kompost", "kompost"], ["💐", "Verwelkte Blumen", "kompost", "kompost"], ["☕", "Kaffeesatz", "kompost", "kompost"],
	["🥫", "Leere Konservendose", "metall", "gelb"], ["🐟", "Leere Fischdose", "metall", "gelb"],
	["🥛", "Trinkglas mit Sprung", "rest", "rest"], ["🍽️", "Zerbrochener Teller", "rest", "rest"], ["🧹", "Staub vom Fegen", "rest", "rest"], ["🥤", "Joghurtbecher aus Plastik", "rest", "gelb"],
]
const WARUM := {
	"Trinkglas mit Sprung": "Trinkglas schmilzt anders als Flaschenglas.",
	"Zerbrochener Teller": "Porzellan stört beim Schmelzen von Altglas.",
	"Joghurtbecher aus Plastik": "Den Gelben Sack gibt es erst in den 1990ern.",
}

var map                      # BuildingMap
var angebot: Array = []      # diese Woche am Brett
var woche: float = 0.0       # Tage bis zu neuen Auftraegen
var heute: float = 0.0       # Stunden, die Max heute schon geholfen hat
var tag: float = 0.0         # Rest des Tages, dann sind die Stunden wieder frei
var geschafft: int = 0
var baeume: int = 0          # gepflanzte Baeume an Strassen
var wald: int = 0            # gepflanzte Baeume in Sepps Wald
var holz: int = 0            # Ladungen Holz von Sepp
var schritt: int = 0         # fertige Schritte am Fluss
var rest: float = 0.0        # laufender Schritt: Tage bis zum Ende

var knopf: Button = null
var _fenster: Control = null
var _marken: Array = []      # [Knopf, Kachel-Ort]
var _leiste: PanelContainer = null
var _leiste_text: Label = null
var _spiel: String = ""      # Auftrag, der gerade auf der Karte laeuft
var _leben: Array = []       # Schilf und Fische auf der Karte
var _leben_stufe: int = -1

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"angebot": angebot, "woche": woche, "heute": heute, "tag": tag, "geschafft": geschafft, "baeume": baeume, "wald": wald, "holz": holz, "schritt": schritt, "rest": rest}

func laden(d: Dictionary) -> void:
	angebot = (d.get("angebot", []) as Array).filter(func(i): return KLEIN.has(i))
	woche = float(d.get("woche", 0.0))
	heute = float(d.get("heute", 0.0))
	tag = float(d.get("tag", 0.0))
	geschafft = int(d.get("geschafft", 0))
	baeume = int(d.get("baeume", 0))
	wald = int(d.get("wald", 0))
	holz = int(d.get("holz", 0))
	schritt = clampi(int(d.get("schritt", 0)), 0, FLUSS.size())
	rest = float(d.get("rest", 0.0))

# ---- Zeit und Werte ----
func stunden() -> float:
	return heute + (float(FLUSS[schritt][3]) if rest > 0.0 else 0.0)

func vor(tage: float) -> void:
	if tag > 0.0:
		tag -= tage
		if tag <= 0.0:
			heute = 0.0
	woche -= tage
	if woche <= 0.0:
		woche = WOCHE
		_neues_angebot()
	if rest > 0.0:
		rest -= tage
		if rest <= 0.0:
			_schritt_fertig()

func _neues_angebot() -> void:
	var ids: Array = KLEIN.keys().filter(func(i): return (i != "baeume" or baeume < BAEUME_MAX) and (i != "wald" or wald < WALD_MAX and not _saege().is_empty()))
	var neu: Array = ids.filter(func(i): return not (i in angebot))   # lieber etwas anderes als letzte Woche
	neu.shuffle()
	ids.shuffle()
	for i in ids:
		if not (i in neu):
			neu.append(i)
	if geschafft == 0 and "wald" in ids:   # der erste Auftrag fuehrt zu Sepp ins Saegewerk
		neu.erase("wald")
		neu.push_front("wald")
	angebot = neu.slice(0, JE_WOCHE)
	auffrischen()

func lohn(id: String) -> float:
	return float(KLEIN[id][3]) * minf(4.0, float(map.DEKADE_PREIS[clampi(map._year() / 10 * 10, 1980, 2030)]))

func wasser() -> float:
	var s := 0.0
	for i in schritt:
		s += float(FLUSS[i][6])
	return s

func freude() -> float:
	return FLUSS_FREUDE * schritt

func fluss_offen() -> bool:
	return map._year() >= FLUSS_AB and schritt < FLUSS.size() and rest <= 0.0

func arbeiten() -> Array:   # wie BuildingMap._laufende_arbeiten
	return [["🏞️ Fluss: " + String(FLUSS[schritt][0]), rest, float(FLUSS[schritt][2])]] if rest > 0.0 else []

func _schritt_fertig() -> void:
	rest = 0.0
	var s: Array = FLUSS[schritt]
	schritt += 1
	var weiter: String = " Nächster Schritt am Auftragsbrett 📋: %s." % FLUSS[schritt][0] if schritt < FLUSS.size() else " Das ganze Projekt ist geschafft!"
	map._show_toast("🏞️ %s Wasser +%d %%, Zufriedenheit +%d.%s" % [s[5], int(s[6]), int(FLUSS_FREUDE), weiter])
	auffrischen()

func schritt_start() -> bool:
	if not fluss_offen():
		return false
	var s: Array = FLUSS[schritt]
	if map._free_hours() < float(s[3]) or not map._pay(float(s[1])):
		return false
	rest = float(s[2])
	map._rebuild_hand(true)
	auffrischen()
	return true

# Kleiner Auftrag erledigt: Stunden vom Tag, Lohn, Umwelt-Satz. anteil = wie gut es geklappt hat
func _erledigt(id: String, anteil: float = 1.0, vorweg: String = "") -> void:
	var geld: float = roundf(lohn(id) * anteil)
	angebot.erase(id)
	geschafft += 1
	heute += float(KLEIN[id][2])
	tag = 1.0
	map.dash.player_capital += geld
	map.dash.update_dashboard_ui()
	var dazu := ""
	if id == "wald":
		holz_dazu(1)
		dazu = " Dazu eine Ladung Holz von Sepp: Das nächste Gebäude aus Holz wird %d %% billiger." % int(HOLZ_RABATT * 100.0)
	map._show_toast("%s %sGeschafft! Einmalig +%s €.%s %s" % [KLEIN[id][1], vorweg, map.projekte.punkte(geld), dazu, KLEIN[id][5]])
	auffrischen()

# Was K.I. dazu sagt; "" = nichts
func ki_tipp() -> String:
	if not map._ki_gesagt.has("brett") and (map._year() >= 1981 or map.researched.size() > 1) and map._fuehrung_text() == "":
		map._ki_gesagt["brett"] = true
		return "📋 Max, die Leute in Smogville brauchen Hilfe! Tipp oben rechts auf das Auftragsbrett 📋. Dort hängen jede Woche zwei kleine Aufträge: Sie dauern 1 bis 3 Stunden und bringen gleich Geld."
	if fluss_offen() and schritt == 0 and not map._ki_gesagt.has("fluss"):
		map._ki_gesagt["fluss"] = true
		return "🏞️ Max, unser Fluss ist fast tot. Wollen wir ihn retten? Das große Projekt „Der Fluss lebt wieder“ startest du am Auftragsbrett 📋 oben rechts. Der erste Schritt kostet einmalig %s €." % map.projekte.punkte(FLUSS[0][1])
	return ""

# Kurzer Satz fuer Fragen an K.I.
func antwort() -> String:
	var t := "Aufträge startest du am Auftragsbrett 📋 oben rechts neben dem Jahr-Knopf. "
	if not angebot.is_empty():
		t += "Gerade offen: %s. " % ", ".join(angebot.map(func(i): return "%s (%d h, %s €)" % [KLEIN[i][0], KLEIN[i][2], map.projekte.punkte(lohn(i))]))
	else:
		t += "Neue kleine Aufträge gibt es %s. " % _wann()
	if rest > 0.0:
		t += "Am Fluss läuft: %s, noch %s." % [FLUSS[schritt][0], map._tage_text(rest)]
	elif fluss_offen():
		t += "Das große Projekt „Der Fluss lebt wieder“ wartet auch: %s, einmalig %s €." % [FLUSS[schritt][0], map.projekte.punkte(FLUSS[schritt][1])]
	elif schritt < FLUSS.size():
		t += "Das erste große Projekt kommt %d: „Der Fluss lebt wieder“." % FLUSS_AB
	return t

# ---- Sepps Saegewerk ----
func _saege() -> Dictionary:
	for o in map.objs:
		if o["type"] == "saegewerk":
			return o
	return {}

func holz_da(t: String) -> bool:
	return t in HOLZBAU and (holz > 0 or _saege().get("owner", "") == "player")

func holz_faktor(t: String) -> float:
	return 1.0 - HOLZ_RABATT if holz_da(t) else 1.0

func holz_dazu(n: int) -> void:
	holz = mini(HOLZ_MAX, holz + n)

# beim Bauen: eine Ladung ist verbaut
func holz_weg(t: String) -> void:
	if t in HOLZBAU and holz > 0 and _saege().get("owner", "") != "player":
		holz -= 1

# Zeile auf der Baukarte
func holz_zeile(t: String) -> String:
	if not (t in HOLZBAU):
		return ""
	return " (🪵 mit Sepps Holz %d %% billiger)" % int(HOLZ_RABATT * 100.0) if holz_da(t) else "\n🪵 Hilf Sepp im Sägewerk, dann wird es %d %% billiger." % int(HOLZ_RABATT * 100.0)

# Freie Wiese am Rand von Sepps Wald
func wald_orte(n: int) -> Array:
	var o: Dictionary = _saege()
	if o.is_empty():
		return []
	var mitte: Vector2 = Vector2(o["kachel"]) + Vector2.ONE * float(o["groesse"]) / 2.0
	var zu: Dictionary = map._belegte_kacheln()
	var l: Array = []
	for x in range(int(mitte.x) - 11, int(mitte.x) + 12):
		for y in range(int(mitte.y) - 11, int(mitte.y) + 12):
			var k := Vector2i(x, y)
			if not zu.has(k) and not map._welt.radwege.has(k) and map._welt.flaeche_frei(k, 1):
				l.append(Vector2(k) + Vector2(0.5, 0.5))
	l.sort_custom(func(a, b): return a.distance_to(mitte) < b.distance_to(mitte))
	return _verteilt(l, n)

# Die ersten n Orte, die nicht aufeinander liegen, alle in der Naehe des ersten
func _verteilt(l: Array, n: int) -> Array:
	for start in l:
		var res: Array = []
		for p in l:
			if res.size() < n and p.distance_to(start) < 7.0 and res.all(func(q): return q.distance_to(p) >= 1.4):
				res.append(p)
		if res.size() == n:
			return res
	return []

# ---- Knopf und Fenster ----
func baue_knopf(eltern: Control, groesse: Vector2) -> void:
	knopf = Button.new()
	knopf.tooltip_text = "Auftragsbrett: den Leuten helfen und große Projekte"
	knopf.focus_mode = Control.FOCUS_NONE
	knopf.custom_minimum_size = groesse
	knopf.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	knopf.add_theme_font_size_override("font_size", 11)
	knopf.add_theme_constant_override("line_spacing", -4)
	var rand_f := Color(0.93, 0.87, 0.70)
	knopf.add_theme_stylebox_override("normal", map._rund_kasten(Color(0.16, 0.36, 0.55), rand_f))
	knopf.add_theme_stylebox_override("hover", map._rund_kasten(Color(0.22, 0.46, 0.68), rand_f))
	knopf.add_theme_stylebox_override("pressed", map._rund_kasten(Color(0.1, 0.27, 0.42), rand_f))
	knopf.pressed.connect(oeffne)
	eltern.add_child(knopf)
	eltern.move_child(knopf, 0)
	auffrischen()

func auffrischen() -> void:
	if knopf != null and is_instance_valid(knopf):
		knopf.text = "📋\n%d" % (angebot.size() + (1 if fluss_offen() else 0))

func schliesse() -> void:
	if _fenster != null and is_instance_valid(_fenster):
		_fenster.queue_free()
	_fenster = null

# Leeres Fenster in der Mitte, rollt am Handy; gibt die Spalte fuer den Inhalt zurueck
func _neues_fenster(titel: String, breite: float) -> VBoxContainer:
	schliesse()
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	_fenster = Control.new()
	_fenster.size = vp
	_fenster.z_index = 100
	_fenster.mouse_filter = Control.MOUSE_FILTER_STOP
	var dunkel := ColorRect.new()
	dunkel.color = Color(0, 0, 0, 0.55)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	dunkel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fenster.add_child(dunkel)
	var feld := PanelContainer.new()
	feld.modulate.a = 0.0   # erst zeigen, wenn es in der Mitte liegt
	var st: StyleBoxFlat = map._leisten_kasten(Color(0.13, 0.17, 0.15), Color(0.55, 0.78, 0.45), 3)
	st.set_content_margin_all(12)
	feld.add_theme_stylebox_override("panel", st)
	_fenster.add_child(feld)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(minf(breite, vp.x - 60.0), 0)
	v.add_theme_constant_override("separation", 8)
	feld.add_child(v)
	var kopf := HBoxContainer.new()
	v.add_child(kopf)
	var l := _text(kopf, titel, 22, Color(1.0, 0.86, 0.45))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var x := _knopf(kopf, "✖", schliesse)
	x.custom_minimum_size = Vector2(44, 44)
	map._area.add_child(_fenster)
	_mittig.call_deferred(feld)
	return v

func _mittig(feld) -> void:   # ohne Typ: das Fenster kann schon wieder zu sein
	if not is_instance_valid(feld):
		return
	await map.fenster_rollbar(feld)
	if not is_instance_valid(feld):
		return
	feld.reset_size()
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	feld.position = ((vp - feld.size) / 2.0).max(Vector2(8, 8))
	feld.modulate.a = 1.0

func _text(eltern: Control, t: String, gr: int, farbe: Color = Color(0.95, 0.95, 0.9)) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_font_size_override("font_size", gr)
	l.add_theme_color_override("font_color", farbe)
	eltern.add_child(l)
	return l

func _knopf(eltern: Control, t: String, tu: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 46)
	if tu.is_valid():
		b.pressed.connect(tu)
	eltern.add_child(b)
	return b

func oeffne() -> void:
	if map._plan_mode or map._walking:
		return
	abbrechen()
	map._katalog_zu()
	map._close()
	var v := _neues_fenster("📋 Auftragsbrett", 620.0)
	var frei: int = int(map._free_hours())
	_text(v, "Max hat heute noch %d Stunden Zeit." % frei, 14)
	if holz > 0:
		_text(v, "🪵 Holz von Sepp: %d %s. Damit bauen: %s." % [holz, "Ladung" if holz == 1 else "Ladungen", ", ".join(HOLZBAU.filter(func(t): return map._build_ok(t) and map._owned_of_type(t).is_empty()).slice(0, 4).map(func(t): return map.NEW_BUILDINGS[t][0]))], 14, Color(1.0, 0.86, 0.6))
	_text(v, "🟢 Hilfe für die Leute", 18, Color(0.7, 1.0, 0.7))
	if angebot.is_empty():
		_text(v, "Alles erledigt! Neue Aufträge gibt es %s." % _wann(), 15)
	for id in angebot:
		var d: Array = KLEIN[id]
		var wer: String = id
		_text(v, "%s %s · %d h · einmalig +%s €" % [d[1], d[0], d[2], map.projekte.punkte(lohn(id))], 16)
		_text(v, d[4], 14, Color(0.8, 0.85, 0.8))
		if frei >= int(d[2]):
			_gruen(_knopf(v, "Los geht's", func(): start(wer)))
		else:
			_knopf(v, "⏳ Heute zu wenig Zeit: %d h nötig, %d h frei" % [d[2], frei], func(): map._show_toast(_keine_zeit()))
	_text(v, "🔴 Großes Projekt: Der Fluss lebt wieder", 18, Color(1.0, 0.75, 0.6))
	for i in FLUSS.size():
		var s: Array = FLUSS[i]
		if i < schritt:
			_text(v, "✔ %s" % s[0], 14, Color(0.7, 1.0, 0.7))
		elif i > schritt:
			_text(v, "%d. %s" % [i + 1, s[0]], 14, Color(0.7, 0.72, 0.7))
		else:
			_text(v, "%d. %s: %s" % [i + 1, s[0], s[4]], 15)
			if rest > 0.0:
				_text(v, "⏳ Läuft, noch %s." % map._tage_lang(rest), 14)
			elif map._year() < FLUSS_AB:
				_text(v, "🔒 Ab %d. Der erste Schritt kostet einmalig %s €." % [FLUSS_AB, map.projekte.punkte(s[1])], 14)
			elif map._free_hours() < float(s[3]):
				_knopf(v, "⏳ Zu wenig Zeit: %d h am Tag nötig" % int(s[3]), func(): map._show_toast(_keine_zeit()))
			else:
				var text: String = "Starten · einmalig %s € · %d Tage, %d h am Tag" % [map.projekte.punkte(s[1]), int(s[2]), int(s[3])]
				var los := func():
					if schritt_start():
						oeffne()
				var b := _knopf(v, text, Callable())
				if map._money_ok(float(s[1])):
					_gruen(b).pressed.connect(los)
				else:
					map._zu_teuer(b, float(s[1]), los)

func _wann() -> String:
	var n: int = maxi(1, ceili(woche))
	return "morgen" if n == 1 else "in %d Tagen" % n

func _gruen(b: Button) -> Button:
	for z in [["normal", Color(0.22, 0.47, 0.28)], ["hover", Color(0.28, 0.58, 0.35)], ["pressed", Color(0.16, 0.36, 0.21)]]:
		b.add_theme_stylebox_override(z[0], map._leisten_kasten(z[1], Color(0.55, 0.78, 0.45), 2))
	return b

func _keine_zeit() -> String:
	if heute > 0.0:
		return "Max hat heute schon geholfen. Morgen hat er wieder Zeit."
	return "Max ist mit Kursen oder Arbeit beschäftigt (Tagesplan rechts). Danach hat er wieder Zeit."

# ---- Kleine Auftraege ----
func start(id: String) -> void:
	schliesse()
	if not (id in angebot) or map._free_hours() < float(KLEIN[id][2]):
		return
	match id:
		"trennen":
			_trennen_start()
		"wasser":
			_wasser_start()
		"baeume":
			var orte: Array = baum_orte(5)
			if orte.size() < 5:
				angebot.erase(id)
				map._show_toast("An den Straßen ist gerade kein Platz für neue Bäume.")
				auffrischen()
				return
			_auf_karte(id, orte, "🌱", "Tippe auf die Stellen und pflanz die Bäume")
		"wald":
			var wo: Array = wald_orte(5)
			if wo.size() < 5:
				angebot.erase(id)
				map._show_toast("Sepps Wald ist schon dicht. Hier passt kein Baum mehr hinein.")
				auffrischen()
				return
			_auf_karte(id, wo, "🌲", "Pflanz Bäume in Sepps Wald")
		"muell":
			_auf_karte(id, ufer_orte(8), "🗑️", "Tippe auf die Müllsäcke am Ufer")

func abbrechen() -> void:
	for m in _marken:
		if is_instance_valid(m[0]):
			m[0].queue_free()
	_marken = []
	_spiel = ""
	if _leiste != null and is_instance_valid(_leiste):
		_leiste.queue_free()
	_leiste = null

# Knoepfe auf der Karte, die Max antippt; die Karte schwenkt so, dass alle zu sehen sind
func _auf_karte(id: String, orte: Array, zeichen: String, text: String) -> void:
	abbrechen()
	map._katalog_zu()
	map._close()
	_spiel = id
	var ganz: int = orte.size()
	for i in ganz:
		var b := Button.new()
		b.text = zeichen if id != "wasser" else str(i + 1)
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(52, 52)
		b.size = Vector2(52, 52)
		b.add_theme_font_size_override("font_size", 24)
		for z in ["normal", "hover", "pressed"]:
			var k: StyleBoxFlat = map._rund_kasten(Color(1.0, 0.95, 0.75, 0.95) if z == "normal" else Color(1, 1, 1), Color(0.95, 0.72, 0.1))
			k.set_corner_radius_all(26)
			k.set_border_width_all(4)
			b.add_theme_stylebox_override(z, k)
		for f in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(f, Color(0.15, 0.1, 0.05))
		b.set_meta("nr", i)
		b.pressed.connect(func(): _getippt(b, ganz, text))
		map._karten_ebene.add_child(b)
		_marken.append([b, orte[i]])
	_leiste = PanelContainer.new()
	_leiste.z_index = 60
	_leiste.add_theme_stylebox_override("panel", map._leisten_kasten(Color(0.13, 0.17, 0.15, 0.95), Color(0.95, 0.72, 0.1), 3))
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 12)
	_leiste.add_child(r)
	_leiste_text = Label.new()
	_leiste_text.add_theme_font_size_override("font_size", 17)
	r.add_child(_leiste_text)
	_knopf(r, "Abbrechen", abbrechen)
	map._area.add_child(_leiste)
	if map._toast != null:
		map._toast.visible = false   # eine alte Meldung wuerde Stellen verdecken
	_zaehlen(ganz, text)
	_hinschwenken()

func _zaehlen(ganz: int, text: String) -> void:
	if _leiste == null:
		return
	_leiste_text.text = "%s: %d von %d" % [text, ganz - _marken.size(), ganz]
	_leiste.reset_size()

# Freier Teil der Karte: links neben Uhr und Tagesplan, unter den Knoepfen, ueber der Leiste
func _frei() -> Rect2:
	var vp: Vector2 = map.get_viewport().get_visible_rect().size
	return Rect2(20.0, 80.0, vp.x - 330.0, vp.y - map._hand_height() - 160.0)

func _hinschwenken() -> void:
	var r := Rect2(map._welt.iso(_marken[0][1]), Vector2.ZERO)
	for m in _marken:
		r = r.expand(map._welt.iso(m[1]))
	var frei: Rect2 = _frei().grow(-26.0)
	var je: float = map._scale / map._zoom
	var z := 6.0
	while z > 1.5 and (r.size.x * je * z > frei.size.x or r.size.y * je * z > frei.size.y):
		z -= 0.25
	map._set_zoom(z)
	map._center_on(r.get_center())
	map._pan += frei.get_center() - map.get_viewport().get_visible_rect().size / 2.0
	map._layout()
	marken_lage()

# jedes Bild: Knoepfe bleiben an ihrer Stelle auf der Karte
func marken_lage() -> void:
	_leben_auffrischen()
	if _marken.is_empty() and _leiste == null:
		return
	if map._plan_mode:
		abbrechen()
		return
	for m in _marken:
		if is_instance_valid(m[0]):
			m[0].position = map._offset + map._welt.iso(m[1]) * map._scale - m[0].size / 2.0
	if _leiste != null and is_instance_valid(_leiste):
		var f: Rect2 = _frei()
		_leiste.position = Vector2(maxf(8.0, f.get_center().x - _leiste.size.x / 2.0), f.end.y + 14.0)

func _getippt(b: Button, ganz: int, text: String) -> void:
	var id: String = _spiel
	if id == "wasser":
		_probe(b, ganz, text)
		return
	for m in _marken.duplicate():
		if m[0] == b:
			_marken.erase(m)
			if id in ["baeume", "wald"]:
				_baum_setzen(m[1], id)
	b.queue_free()
	_zaehlen(ganz, text)
	if _marken.is_empty():
		abbrechen()
		_erledigt(id)

func _baum_setzen(ort: Vector2, id: String) -> void:
	if id == "wald":
		wald += 1
	else:
		baeume += 1
	map._welt.land_neu("baum_nadel" if id == "wald" else "baum_laub", Vector2i(ort.floor()), 1)

# --- Orte auf der Karte ---
# Der grosse Fluss (nicht Teiche): Reihe -> Kacheln. Das Wasser fliesst in Richtung groesser werdender Reihe.
func _fluss_reihen() -> Dictionary:
	var w = map._welt
	var offen: Dictionary = {}
	for k in w.boden:
		if w.boden[k] == "wasser":
			offen[k] = true
	var bestes: Array = []
	while not offen.is_empty():
		var stapel: Array = [offen.keys()[0]]
		offen.erase(stapel[0])
		var teil: Array = []
		while not stapel.is_empty():
			var k: Vector2i = stapel.pop_back()
			teil.append(k)
			for x in [-1, 0, 1]:
				for y in [-1, 0, 1]:
					var n := k + Vector2i(x, y)
					if offen.has(n):
						offen.erase(n)
						stapel.append(n)
		if teil.size() > bestes.size():
			bestes = teil
	var reihen: Dictionary = {}
	for k in bestes:
		if not reihen.has(k.y):
			reihen[k.y] = []
		reihen[k.y].append(k)
	return reihen

func _fluss_start(laenge: int) -> int:   # Reihe, ab der das Stueck Fluss beginnt, moeglichst nah an der Stadt
	var ys: Array = _fluss_reihen().keys()
	ys.sort()
	if ys.is_empty():
		return 0
	var von: int = maxi(int(ys[0]) + 1, -2)
	var bis: int = maxi(von, mini(int(ys.back()) - laenge - 1, map._welt.N - laenge + 2))
	return randi_range(von, bis)

# Stellen am Ufer, dicht beieinander
func ufer_orte(n: int) -> Array:
	var reihen: Dictionary = _fluss_reihen()
	var y0: int = _fluss_start(12)
	var l: Array = []
	for y in range(y0, y0 + 12):
		for k in reihen.get(y, []):
			for d in [Vector2i(1, 0), Vector2i(-1, 0)]:
				var u: Vector2i = k + d
				if map._welt.boden.get(u, "gras") != "wasser" and not map._welt.strassen.has(u):
					l.append(Vector2(k) + Vector2(0.5, 0.5) + Vector2(d) * 0.6)
	l.shuffle()
	var res: Array = []
	for ab in [1.6, 0.9, 0.0]:   # erst mit Abstand, zur Not enger
		for p in l:
			if res.size() < n and not (p in res) and res.all(func(q): return q.distance_to(p) >= ab):
				res.append(p)
	return res

# Freie Wiesenkacheln an einer Strasse, ganz in der Naehe voneinander
func baum_orte(n: int) -> Array:
	var zu: Dictionary = map._belegte_kacheln()
	var w = map._welt
	var l: Array = []
	for s in w.strassen:
		if maxi(absi(int(s.x) - w.N / 2), absi(int(s.y) - w.N / 2)) > w.N / 2 + 6:
			continue
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var k: Vector2i = Vector2i(s) + d
			if not zu.has(k) and not (k in l) and not w.radwege.has(k) and w.flaeche_frei(k, 1):
				l.append(k)
	for versuch in 12:
		if l.is_empty():
			break
		var mitte: Vector2 = Vector2(l[randi() % l.size()])
		var nah: Array = l.filter(func(k): return Vector2(k).distance_to(mitte) < 8.0)
		nah.sort_custom(func(a, b): return Vector2(a).distance_to(mitte) < Vector2(b).distance_to(mitte))
		var res: Array = []
		for k in nah:
			var p: Vector2 = Vector2(k) + Vector2(0.5, 0.5)
			if res.size() < n and res.all(func(q): return q.distance_to(p) >= 1.9):
				res.append(p)
		if res.size() == n:
			return res
	return []

# --- Wasser pruefen: drei Proben, der Dreck kommt zwischen der letzten sauberen und der ersten trueben hinein ---
var _dreck_ab: int = 0       # ab dieser Probe (0..2) ist das Wasser trueb
var _proben: Dictionary = {}

func _wasser_start() -> void:
	var reihen: Dictionary = _fluss_reihen()
	var y0: int = _fluss_start(13)
	var orte: Array = []
	for i in 3:
		var r: Array = reihen.get(y0 + i * 6, [])
		if r.is_empty():
			map._show_toast("Hier ist gerade kein Fluss zum Prüfen.")
			return
		r.sort_custom(func(a, b): return a.x < b.x)
		orte.append(Vector2(r[r.size() / 2]) + Vector2(0.5, 0.5))
	_dreck_ab = randi() % 3
	_proben = {}
	_auf_karte("wasser", orte, "", "Nimm Proben, der Fluss fließt von 1 nach 3")

func _probe(b: Button, ganz: int, text: String) -> void:
	var nr: int = int(b.get_meta("nr"))
	if _proben.has(nr):
		return
	_proben[nr] = true
	b.text = "🟤" if nr >= _dreck_ab else "💧"
	_leiste_text.text = "%s: %d von %d" % [text, _proben.size(), ganz]
	if _proben.size() == ganz:
		await map.get_tree().create_timer(0.8).timeout
		if _spiel == "wasser":
			_wasser_frage()

func _wasser_frage() -> void:
	var v := _neues_fenster("🧪 Wo läuft der Dreck in den Fluss?", 520.0)
	var x: Button = v.get_child(0).get_child(1)
	x.pressed.connect(abbrechen)
	var proben: Array = range(3).map(func(i): return "%d %s" % [i + 1, "🟤 trüb" if i >= _dreck_ab else "💧 klar"])
	_text(v, "Deine Proben: " + "   →   ".join(proben), 16)
	var wahl: Array = ["Oberhalb von Probe 1", "Zwischen Probe 1 und 2", "Zwischen Probe 2 und 3"]
	for i in 3:
		var nr: int = i
		_knopf(v, wahl[i], func():
			schliesse()
			abbrechen()
			if nr == _dreck_ab:
				_erledigt("wasser", 1.0, "Richtig, dort kommt der Dreck her! ")
			else:
				_erledigt("wasser", 0.5, "Nicht ganz, es war: %s. Dafür gibt es die Hälfte. " % String(wahl[_dreck_ab]).to_lower()))

# --- Muell trennen: zehn Dinge, fuenf Tonnen ---
var _dinge: Array = []
var _richtig: int = 0

func _trennen_start() -> void:
	var gelb: bool = map._year() >= 1992   # den Gelben Sack gab es ab 1991 nach und nach
	_dinge = DINGE.duplicate()
	_dinge.shuffle()
	_dinge = _dinge.slice(0, 10).map(func(d): return [d[0], d[1], d[3] if gelb else d[2]])
	_richtig = 0
	_trennen_zeigen("")

func _trennen_zeigen(rueck: String) -> void:
	var nr: int = 11 - _dinge.size()
	var v := _neues_fenster("♻️ Müll trennen: %d von 10" % nr, 620.0)
	var ding: Array = _dinge[0]
	var bild := _text(v, ding[0], 56)
	bild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text(v, ding[1], 22).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 6)
	v.add_child(reihe)
	var gelb: bool = map._year() >= 1992
	for t in ["papier", "glas", "kompost", "gelb" if gelb else "metall", "rest"]:
		var tonne: String = t
		var b := _knopf(reihe, "%s\n%s" % TONNEN[t], func(): _trennen_wahl(tonne))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 76)
	_text(v, rueck if rueck != "" else "In welche Tonne gehört das?", 15, Color(0.85, 0.95, 0.8))

func _trennen_wahl(tonne: String) -> void:
	var d: Array = _dinge.pop_front()
	var gut: bool = tonne == d[2]
	if gut:
		_richtig += 1
	var rueck: String = "✔ Richtig!" if gut else "✖ %s gehört zu: %s." % [d[1], TONNEN[d[2]][1]]
	if WARUM.has(d[1]) and d[2] == "rest":
		rueck += " " + String(WARUM[d[1]])
	if not _dinge.is_empty():
		_trennen_zeigen(rueck)
		return
	schliesse()
	_erledigt("trennen", _richtig / 10.0, "%s %d von 10 richtig. " % [rueck, _richtig])

# ---- Der Fluss lebt: Schilf und Blumen ab Schritt 2, Kies ab 3, springende Fische ab 4 ----
func _leben_auffrischen() -> void:
	if _leben_stufe == schritt or map._welt == null or map._welt._ebene == null or map._welt.boden.is_empty():
		return
	_leben_stufe = schritt
	for n in _leben:
		if is_instance_valid(n):
			n.queue_free()
	_leben = []
	if schritt < 2:
		return
	var w = map._welt
	var rng := RandomNumberGenerator.new()
	rng.seed = 1985
	var reihen: Dictionary = _fluss_reihen()
	var mitte: Array = []
	for y in reihen:
		var r: Array = reihen[y]
		for k in r:
			if w.strassen.has(k):
				continue
			var rand := false
			for d in [Vector2i(1, 0), Vector2i(-1, 0)]:
				var u: Vector2i = k + d
				if w.boden.get(u, "gras") == "wasser" or w.strassen.has(u):
					continue
				rand = true
				var wurf: float = rng.randf()
				if wurf < 0.45:
					_pflanze("schilf" if wurf < 0.28 or schritt < 3 else "kies", Vector2(k) + Vector2(0.5, rng.randf_range(0.2, 0.8)) + Vector2(d) * 0.3, rng.randi())
			if not rand:
				mitte.append(k)
	if schritt >= 4 and not mitte.is_empty():
		for i in 4:
			var f := _pflanze("fisch", Vector2(mitte[rng.randi() % mitte.size()]) + Vector2(0.5, 0.5), i)
			f.orte = mitte

func _pflanze(art: String, ort: Vector2, z: int) -> Node2D:
	var n: Node2D = load("res://scripts/FlussLeben.gd").new()
	n.art = art
	n.zufall = z
	n.welt = map._welt
	n.position = map._welt.iso(ort)
	map._welt._ebene.add_child(n)
	_leben.append(n)
	return n

# ---- Admin-Simulation: erledigt Auftraege ohne Tippen ----
func roboter(wie_viele: int) -> int:
	var n := 0
	while n < wie_viele:
		if angebot.is_empty():
			_neues_angebot()
		var id: String = angebot[0]
		if id in ["baeume", "wald"]:
			var orte: Array = baum_orte(5) if id == "baeume" else wald_orte(5)
			if orte.is_empty():
				angebot.erase(id)
				n += 1
				continue
			for o in orte:
				if id == "wald":
					wald += 1
				else:
					baeume += 1
				map._welt.land.append(["baum_nadel" if id == "wald" else "baum_laub", Vector2i((o as Vector2).floor()), 1])
		_erledigt(id)
		heute = 0.0   # verteilt sich auf den Monat
		n += 1
	return n
