extends RefCounted
# Max' Filter: erfinden, bauen (selbst in der Lagerhalle oder fremd in der Gewerbehalle) und an die Fabriken verkaufen.
# Brachvogel will keine Filter. Er und sein Freund, Buergermeister Lindner, machen Max das Leben schwer.

# Vier Bauarten, jede passt in jedes Werk (so ist es auch in echt: oft arbeiten mehrere hintereinander).
# Die Kuerzel stammen aus alten Spielstaenden. wirkung: Anteil von "tonnen" des Werks, material: Baukosten in der Halle
const FILTER := {
	"russfilter": {"wirkung": 0.4, "material": 600.0, "tage": 20.0},    # Zyklonfilter
	"staubfang": {"wirkung": 0.6, "material": 900.0, "tage": 30.0},     # Gewebefilter
	"ofenfilter": {"wirkung": 0.8, "material": 1600.0, "tage": 40.0},   # Elektrofilter
	"kraftfilter": {"wirkung": 1.0, "material": 2500.0, "tage": 45.0},  # Nasswaescher
}
# plaetze: so viele Filter passen hinein, tonnen: so viel CO2 spart der beste Filter auf einem Platz
const WERKE := {
	"giesserei": {"plaetze": 2, "tonnen": 15.0},
	"zementwerk": {"plaetze": 2, "tonnen": 12.0},
	"glashuette": {"plaetze": 2, "tonnen": 4.0},
	"kraftwerk": {"plaetze": 4, "tonnen": 25.0},
}
const ALT_WERK := {"russfilter": "giesserei", "staubfang": "zementwerk", "ofenfilter": "glashuette", "kraftfilter": "kraftwerk"}
const TAUSCH := 0.5   # wird ein schwaecherer Filter ersetzt, zahlt das Werk nur die Haelfte
const SCHIMPFEN := [
	"Filter?! Du Grünschnabel! Mein Rauch ist der Geruch von Geld. Raus aus meinem Büro!",
	"Schon wieder du? Spinner mit Schraubenschlüssel! Ich kaufe keinen Lumpen für meinen Schornstein!",
	"Weltverbesserer! Geh Bäume umarmen. Ich rede mit Lindner, dann vergeht dir das Basteln.",
	"Du Nervensäge! In meiner Fabrik raucht es, so lange ich will. Und ich will lange!",
]
const LINDNER := [
	"Bürgermeister Lindner: „Mein Freund Brachvogel beschwert sich. Ab jetzt kostet Bauen bei dir etwas mehr.“",
	"Bürgermeister Lindner: „Deine Anträge? Die liegen ganz unten im Stapel. Das dauert jetzt länger.“",
	"Bürgermeister Lindner: „Für Unruhestifter gibt es eine Sondergebühr. Jeden Monat!“",
]

var map                          # BuildingMap
var eingebaut: Dictionary = {}   # Werk -> Liste der eingebauten Filter
var aerger: int = 0              # wie sauer Brachvogel und Lindner sind
var _angebot_jahr: int = 0       # Brachvogel zaehlt nur einmal im Jahr neu mit

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"eingebaut": eingebaut, "aerger": aerger, "angebot_jahr": _angebot_jahr}

func laden(d: Dictionary) -> void:
	eingebaut = {}
	var alt: Dictionary = d.get("eingebaut", {})
	for k in alt:
		if alt[k] is Array:
			eingebaut[k] = alt[k].duplicate()
		elif ALT_WERK.has(k):   # alter Stand: Filter -> Anzahl, jeder gehoerte zu genau einem Werk
			var l: Array = []
			for i in mini(int(alt[k]), int(WERKE[ALT_WERK[k]]["plaetze"])):
				l.append(k)
			eingebaut[ALT_WERK[k]] = l
	aerger = int(d.get("aerger", 0))
	_angebot_jahr = int(d.get("angebot_jahr", 0))

# 0..3; ab 2020 ist Max selbst Buergermeister, dann ist Schluss damit
func stufe() -> int:
	return 0 if map._year() >= 2020 else mini(aerger, 3)

func preisfaktor() -> float:
	return 1.0 + 0.1 * stufe()

func zeitfaktor() -> float:
	return 1.0 + 0.25 * stufe()

func gebuehr_monat() -> float:
	return 20.0 * stufe()

func _aergern() -> void:
	aerger += 1
	if aerger <= LINDNER.size() and map._year() < 2020:
		map._show_toast(LINDNER[aerger - 1])

func drin(werk: String) -> Array:
	return eingebaut.get(werk, [])

func _wirkung(id: String) -> float:
	return float(FILTER[id]["wirkung"])

func _spart(werk: String, id: String) -> float:
	return roundf(float(WERKE[werk]["tonnen"]) * _wirkung(id))

func _frei(werk: String) -> int:
	return int(WERKE[werk]["plaetze"]) - drin(werk).size()

# So viele Filter dieser Art kann das Werk brauchen: freie Plaetze und solche mit einem schwaecheren Filter
func platz(werk: String, id: String) -> int:
	if float(map._find(werk)["emission"]) <= 0.0:
		return 0
	return _frei(werk) + drin(werk).filter(func(f): return _wirkung(f) < _wirkung(id)).size()

func anzahl(id: String) -> int:
	var n := 0
	for w in eingebaut:
		n += eingebaut[w].count(id)
	return n

# In diesen Werken steckt der Filter
func orte(id: String) -> String:
	return ", ".join(eingebaut.keys().filter(func(w): return id in eingebaut[w]).map(func(w): return String(map._find(w)["name"])))

func stand(id: String) -> String:
	return "%d-mal eingebaut: %s." % [anzahl(id), orte(id)]

# So viele werden noch gebraucht (fertige und laufende sind abgezogen)
func offen(id: String) -> int:
	var n := 0
	for w in WERKE:
		n += platz(w, id)
	return n - int(map.prod.lager.get(id, 0)) - map.prod.auftraege.filter(func(a): return a["pid"] == id).size()

func _genug(id: String) -> String:
	if int(map.prod.lager.get(id, 0)) > 0:
		return "✔ %s: genug im Lager. Biete sie den Fabriken an" % _name(id)
	return "✔ %s: mehr brauchen die Fabriken nicht" % _name(id)

func _name(id: String) -> String:
	return String(map.PRODUCTS[id][0])

# ---- In der Halle bauen ----
func bauen_liste() -> Array:
	var l: Array = []
	var a: Dictionary = map.prod.laufend("lagerhalle")
	if not a.is_empty():
		l.append(["info", "⏳ In Arbeit: %s, noch %s" % [_name(a["pid"]), map._tage_text(float(a["rest"]))], false])
		return l
	for id in FILTER.keys():
		if not (id in map.researched):
			l.append(["info", "🔒 %s: erst erfinden" % _name(id), false])
			continue
		if offen(id) <= 0:
			l.append(["info", _genug(id), false])
			continue
		var m: float = FILTER[id]["material"]
		var vorrat: int = int(map.prod.lager.get(id, 0))
		l.append([id, "🔧 %s bauen · Material %d EUR (im Lager: %d)" % [_name(id), int(m), vorrat], map._money_ok(m)])
	return l

func bauen(id: String) -> String:
	if not FILTER.has(id) or offen(id) <= 0 or not map.prod.laufend("lagerhalle").is_empty():
		return "Eins nach dem anderen, Chef."
	if not map._pay(float(FILTER[id]["material"])):
		return "Dafür reicht das Geld nicht."
	map.prod.auftraege.append({"werk": "lagerhalle", "pid": id, "n": 1, "art": "vorrat", "rest": float(FILTER[id]["tage"])})
	map._rebuild_hand(true)
	return "Wir schrauben los. Der %s ist in %d Tagen fertig." % [_name(id), int(FILTER[id]["tage"])]

# ---- Fremdfertigung: Meister Hans baut in der Gewerbehalle, ohne eigene Lagerhalle ----
const FREMD_KOSTEN := 2.0   # mal Material
const FREMD_ZEIT := 1.5     # alles Handarbeit, dauert laenger

func fremd_preis(id: String) -> float:
	return roundf(float(FILTER[id]["material"]) * FREMD_KOSTEN)

func fremd_liste() -> Array:
	var l: Array = []
	var a: Dictionary = map.prod.laufend("gewerbe")
	if not a.is_empty():
		l.append(["info", "⏳ In Arbeit: %s, noch %s" % [_name(a["pid"]), map._tage_text(float(a["rest"]))], false])
		return l
	for id in FILTER.keys():
		if not (id in map.researched):
			l.append(["info", "🔒 %s: erst erfinden" % _name(id), false])
		elif offen(id) <= 0:
			l.append(["info", _genug(id), false])
		else:
			l.append([id, "🔧 %s bauen lassen · %d EUR, %d Tage" % [_name(id), int(fremd_preis(id)), int(FILTER[id]["tage"] * FREMD_ZEIT)], map._money_ok(fremd_preis(id))])
	return l

func fremd_bauen(id: String) -> String:
	if not FILTER.has(id) or offen(id) <= 0 or not map.prod.laufend("gewerbe").is_empty():
		return "Eins nach dem anderen, Max. Mehr Hände habe ich nicht."
	if not map._pay(fremd_preis(id)):
		return "Dafür reicht das Geld nicht."
	var tage: float = float(FILTER[id]["tage"]) * FREMD_ZEIT
	map.prod.auftraege.append({"werk": "gewerbe", "pid": id, "n": 1, "art": "vorrat", "rest": tage})
	map._rebuild_hand(true)
	return "Abgemacht. Der %s ist in %d Tagen fertig. In einer eigenen Lagerhalle zahlst du nur die Hälfte." % [_name(id), int(tage)]

# ---- In der Fabrik verkaufen ----
func verkauf_liste(werk: String) -> Array:
	var l: Array = []
	var namen: String = ", ".join(drin(werk).map(_name))
	l.append(["info", "Filter eingebaut: %d von %d%s" % [drin(werk).size(), int(WERKE[werk]["plaetze"]), " (%s)" % namen if namen != "" else ""], false])
	if float(map._find(werk)["emission"]) <= 0.0:
		l.append(["info", "✔ Hier kommt kein Dreck mehr heraus", false])
		return l
	for id in FILTER.keys():
		if platz(werk, id) <= 0:
			continue
		if not (id in map.researched):
			l.append(["info", "🔒 %s: erst erfinden (Reiter „Erfinden“)" % _name(id), false])
		elif int(map.prod.lager.get(id, 0)) <= 0:
			l.append(["info", "🔒 %s: erst bauen (eigene Lagerhalle oder Gewerbehalle)" % _name(id), false])
		else:
			var alt: String = _schwaechster(werk) if _frei(werk) <= 0 else ""
			l.append([id, "🧯 %s einbauen%s · CO2 -%d t · du bekommst %d EUR" % [_name(id), " statt %s" % _name(alt) if alt != "" else "", int(_gewinn_co2(werk, id, alt)), int(_preis(id, alt))], true])
	return l

func _schwaechster(werk: String) -> String:
	var l: Array = drin(werk).duplicate()
	l.sort_custom(func(a, b): return _wirkung(a) < _wirkung(b))
	return l[0]

func _preis(id: String, alt: String) -> float:
	return roundf(float(map.PRODUCTS[id][1]) * (TAUSCH if alt != "" else 1.0))

func _gewinn_co2(werk: String, id: String, alt: String) -> float:
	return minf(float(map._find(werk)["emission"]), _spart(werk, id) - (_spart(werk, alt) if alt != "" else 0.0))

func verkaufen(werk: String, id: String) -> String:
	if not FILTER.has(id) or platz(werk, id) <= 0 or int(map.prod.lager.get(id, 0)) <= 0:
		return "Gerade nicht, Max."
	map.prod.lager[id] = int(map.prod.lager[id]) - 1
	if int(map.prod.lager[id]) <= 0:
		map.prod.lager.erase(id)
	var alt: String = _schwaechster(werk) if _frei(werk) <= 0 else ""
	var weniger: float = _gewinn_co2(werk, id, alt)
	var geld: float = _preis(id, alt)
	var erster: bool = drin(werk).is_empty()
	var l: Array = drin(werk)
	l.erase(alt)
	l.append(id)
	eingebaut[werk] = l
	var w: Dictionary = map._find(werk)
	w["emission"] = float(w["emission"]) - weniger
	map._cut_co2(weniger)
	if map.dash != null:
		map.dash.player_capital += geld
		map.dash.update_dashboard_ui()
	if erster:   # beim zweiten Filter im selben Werk hat sich Brachvogel schon daran gewoehnt
		_aergern()
	map._rebuild_hand(true)
	return "Abgemacht! Der %s wird eingebaut%s. Das spart %d Tonnen CO2, und du bekommst %d Euro.%s" % [_name(id), " und ersetzt den alten %s" % _name(alt) if alt != "" else "", int(weniger), int(geld), " Platz für weitere Filter: %d." % _frei(werk) if _frei(werk) > 0 else ""]

# ---- Brachvogel ----
func anbieten_brachvogel() -> String:
	if _angebot_jahr != map._year():
		_angebot_jahr = map._year()
		_aergern()
	return SCHIMPFEN[randi() % SCHIMPFEN.size()]
