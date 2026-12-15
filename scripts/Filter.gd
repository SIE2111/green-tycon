extends RefCounted
# Max' Filter: erfinden, bauen (selbst in der Lagerhalle oder fremd in der Gewerbehalle) und an die Fabriken verkaufen.
# Brachvogel will keine Filter. Er und sein Freund, Buergermeister Lindner, machen Max das Leben schwer.

# Filter -> kommt in welches Werk, Baukosten in der Halle, Bauzeit in Tagen.
# plaetze: so viele passen hinein (sonst 1), spart: t CO2 je Stueck (sonst die Haelfte vom Werk)
const FILTER := {
	"russfilter": {"werk": "giesserei", "material": 900.0, "tage": 30.0, "wofuer": "den Gießofen"},
	"staubfang": {"werk": "zementwerk", "material": 1200.0, "tage": 45.0, "wofuer": "den Drehofen"},
	"ofenfilter": {"werk": "glashuette", "material": 600.0, "tage": 20.0, "wofuer": "den Glasofen"},
	"kraftfilter": {"werk": "kraftwerk", "material": 2500.0, "tage": 40.0, "wofuer": "den nächsten Kessel", "plaetze": 4, "spart": 15.0},
}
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
var eingebaut: Dictionary = {}   # Filter -> Anzahl (alte Spielstaende: true)
var aerger: int = 0              # wie sauer Brachvogel und Lindner sind
var _angebot_jahr: int = 0       # Brachvogel zaehlt nur einmal im Jahr neu mit

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"eingebaut": eingebaut, "aerger": aerger, "angebot_jahr": _angebot_jahr}

func laden(d: Dictionary) -> void:
	eingebaut = d.get("eingebaut", {})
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

func plaetze(id: String) -> int:
	return int(FILTER[id].get("plaetze", 1))

func anzahl(id: String) -> int:
	return int(eingebaut.get(id, 0))

func voll(id: String) -> bool:
	return anzahl(id) >= plaetze(id)

func stand(id: String) -> String:
	return "Eingebaut: %d von %d." % [anzahl(id), plaetze(id)] if plaetze(id) > 1 else "In der Fabrik eingebaut."

# So viele werden noch gebraucht (eingebaute, fertige und laufende sind abgezogen)
func offen(id: String) -> int:
	return plaetze(id) - anzahl(id) - int(map.prod.lager.get(id, 0)) - map.prod.auftraege.filter(func(a): return a["pid"] == id).size()

func _genug(id: String) -> String:
	if voll(id):
		return "✔ %s: %s" % [_name(id), stand(id)]
	if int(map.prod.lager.get(id, 0)) > 0:
		return "✔ %s ist fertig. Biete ihn hier an: %s" % [_name(id), map._find(FILTER[id]["werk"])["name"]]
	return "⏳ %s: ist schon in Arbeit" % _name(id)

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
	for id in FILTER.keys():
		if FILTER[id]["werk"] != werk:
			continue
		var preis: int = int(map.PRODUCTS[id][1])
		if anzahl(id) > 0:
			l.append(["info", "✔ %s: %s" % [_name(id), stand(id)], false])
		if voll(id):
			continue
		if not (id in map.researched):
			l.append(["info", "🔒 Wir bräuchten einen %s. Erfinde ihn (Reiter „Erfinden“)." % _name(id), false])
		elif int(map.prod.lager.get(id, 0)) <= 0:
			l.append(["info", "🔒 %s: erst bauen (eigene Lagerhalle oder Gewerbehalle)" % _name(id), false])
		else:
			l.append([id, "🧯 %s verkaufen und einbauen · %d EUR" % [_name(id), preis], true])
	return l

func verkaufen(id: String) -> String:
	if not FILTER.has(id) or voll(id) or int(map.prod.lager.get(id, 0)) <= 0:
		return "Gerade nicht, Max."
	map.prod.lager[id] = int(map.prod.lager[id]) - 1
	if int(map.prod.lager[id]) <= 0:
		map.prod.lager.erase(id)
	eingebaut[id] = anzahl(id) + 1
	var werk: Dictionary = map._find(FILTER[id]["werk"])
	var weniger: float = minf(float(werk["emission"]), float(FILTER[id].get("spart", roundf(float(werk["emission"]) * 0.5))))
	werk["emission"] = float(werk["emission"]) - weniger
	map._cut_co2(weniger)
	if map.dash != null:
		map.dash.player_capital += float(map.PRODUCTS[id][1])
		map.dash.update_dashboard_ui()
	if anzahl(id) == 1:   # beim zweiten Filter im selben Werk hat sich Brachvogel schon daran gewoehnt
		_aergern()
	map._rebuild_hand(true)
	return "Abgemacht! Der %s kommt an %s. Das spart %d Tonnen CO2, und du bekommst %d Euro.%s" % [_name(id), FILTER[id]["wofuer"], int(weniger), int(map.PRODUCTS[id][1]), " Noch ohne Filter: %d Kessel." % (plaetze(id) - anzahl(id)) if not voll(id) else ""]

# ---- Brachvogel ----
func anbieten_brachvogel() -> String:
	if _angebot_jahr != map._year():
		_angebot_jahr = map._year()
		_aergern()
	return SCHIMPFEN[randi() % SCHIMPFEN.size()]
