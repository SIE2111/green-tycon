extends RefCounted
# Max' Filter: erfinden, bauen (selbst in der Lagerhalle oder fremd in der Gewerbehalle) und an die Fabriken verkaufen.
# Brachvogel will keine Filter. Er und sein Freund, Buergermeister Lindner, machen Max das Leben schwer.

# Jede Bauart passt in jedes Werk (so ist es auch in echt: oft arbeiten mehrere hintereinander).
# Die Kuerzel stammen aus alten Spielstaenden. wirkung: so viel Schmutz haelt er auf seinem Platz zurueck.
# Diese Filter halten Staub, Russ und giftige Gase zurueck, aber KEIN CO2. Das kann nur der CO2-Waescher (co2: Anteil
# vom Ausstoss). Er bekommt einen eigenen Platz und braucht vorher gereinigten Rauch.
const FILTER := {
	"russfilter": {"wirkung": 0.3, "material": 600.0, "tage": 20.0},    # Zyklonfilter
	"staubfang": {"wirkung": 0.5, "material": 900.0, "tage": 30.0},     # Gewebefilter
	"ofenfilter": {"wirkung": 0.65, "material": 1600.0, "tage": 40.0},   # Elektrofilter
	"kraftfilter": {"wirkung": 0.8, "material": 2500.0, "tage": 45.0},  # Nasswaescher
	"denox": {"wirkung": 1.0, "material": 4000.0, "tage": 50.0},        # Stickoxid-Katalysator
	"co2waesche": {"wirkung": 0.0, "co2": 0.5, "nur": ["kraftwerk", "zementwerk"], "material": 40000.0, "tage": 180.0},
}
# plaetze: so viele Filter passen hinein
const WERKE := {
	"giesserei": {"plaetze": 2},
	"zementwerk": {"plaetze": 2},
	"glashuette": {"plaetze": 2},
	"kraftwerk": {"plaetze": 4},
	"grosskraftwerk": {"plaetze": 4},
	"chemiewerk": {"plaetze": 2},
	# Holzstaub beim Saegen: nur Zyklon- oder Gewebefilter (Wunsch des Nutzers 26.12.2026)
	"saegewerk": {"plaetze": 1, "nur": ["russfilter", "staubfang"]},
}
const ALT_WERK := {"russfilter": "giesserei", "staubfang": "zementwerk", "ofenfilter": "glashuette", "kraftfilter": "kraftwerk"}
const REST := 0.95    # ganz ohne Schmutz geht es nie: 5 % kommen immer durch
const VERKAUF_FAKTOR := 2.0   # ein verkaufter Filter bringt das Doppelte (Wunsch des Nutzers, 20.12.2026)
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
# Der Einbau ist eine Baustelle (Wunsch des Nutzers 27.12.2026): bezahlt wird sofort, die Luft wird erst am Ende sauberer
const EINBAU_TAGE := 5.0      # Wunsch des Nutzers 29.12.2026 (vorher 1 Tag); Max arbeitet jeden Tag selbst 8 Stunden daran
const EINBAU_STUNDEN := 8.0
var einbau: Array = []           # {werk, id, alt, rest}
var aerger: int = 0              # wie sauer Brachvogel und Lindner sind
var _angebot_jahr: int = 0       # Brachvogel zaehlt nur einmal im Jahr neu mit

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"eingebaut": eingebaut, "einbau": einbau, "aerger": aerger, "angebot_jahr": _angebot_jahr}

func laden(d: Dictionary) -> void:
	eingebaut = {}
	einbau = (d.get("einbau", []) as Array).duplicate(true)
	for e in einbau:   # alte Staende: da dauerte der Einbau noch 14 Tage
		e["rest"] = minf(float(e["rest"]), EINBAU_TAGE)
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

# Das Saegewerk hat im Spiel eine andere Kennung als seinen Namen hier
func werk_obj(w: String) -> Dictionary:
	return map.auftraege._saege() if w == "saegewerk" else map._find(w)

# Staubt es dort noch? Das Saegewerk hat kein CO2, aber Holzstaub
func staubt(w: String) -> bool:
	var o: Dictionary = werk_obj(w)
	return not o.is_empty() and (w == "saegewerk" or float(o["emission"]) > 0.0)

func drin(werk: String) -> Array:
	return eingebaut.get(werk, [])

# Max baut selbst ein und hat nur zwei Haende: immer nur ein Filter zur Zeit, ueber alle Werke (Wunsch des Nutzers 28.12.2026)
func warte_satz() -> String:
	if einbau.is_empty():
		if map._free_hours() < EINBAU_STUNDEN:
			return "Zum Einbauen brauchst du 8 freie Stunden am Tag, frei sind nur %d. Warte, bis ein Kurs oder eine Arbeit fertig ist." % int(map._free_hours())
		return ""
	var e: Dictionary = einbau[0]
	return "Du baust gerade einen Filter ein: %s, noch %s. Danach geht der nächste." % [werk_obj(e["werk"]).get("name", ""), map._tage_text(float(e["rest"]))]

# Stunden, die der Einbau Max am Tag kostet
func stunden() -> float:
	return 0.0 if einbau.is_empty() else EINBAU_STUNDEN

# So sieht es aus, wenn alle laufenden Einbauten fertig sind: danach richten sich die freien Plaetze
func geplant(werk: String) -> Array:
	var l: Array = drin(werk).duplicate()
	for e in einbau:
		if e["werk"] == werk:
			l.erase(e["alt"])
			l.append(e["id"])
	return l

# Wird in diesem Gebaeude gerade ein Filter eingebaut?
func baut(o: Dictionary) -> bool:
	return einbau.any(func(e): return werk_obj(e["werk"]).get("id", "") == o["id"])

# [Text, Rest-Tage, Tage insgesamt, Eintrag]
func arbeiten() -> Array:
	return einbau.map(func(e): return ["👷 %s: %s" % [_name(e["id"]), werk_obj(e["werk"]).get("name", "")], float(e["rest"]), EINBAU_TAGE, e])

func vor(tage: float) -> void:
	for e in einbau.duplicate():
		e["rest"] = float(e["rest"]) - tage
		if float(e["rest"]) <= 0.0:
			einbau.erase(e)
			_eingebaut(e)

func _eingebaut(e: Dictionary) -> void:
	var werk: String = e["werk"]
	var nutzen: String = _nutzen(werk, e["id"], e["alt"])
	var weniger: float = _weniger_co2(werk, e["id"])
	var l: Array = drin(werk)
	l.erase(e["alt"])
	l.append(e["id"])
	eingebaut[werk] = l
	var w: Dictionary = werk_obj(werk)
	map._cut_co2(weniger)
	if not w.is_empty():
		w["emission"] = float(w["emission"]) - weniger
		map._place_bau_img(w)   # der Rauch wird gleich schwaecher
		map._zeige_fertig(String(w["id"]))
	map._restzeiten()
	map._show_toast("🧯 %s ist eingebaut: %s. Das bringt: %s." % [_name(e["id"]), w.get("name", ""), nutzen])
	map._rebuild_hand(true)
	map._save_game.call_deferred()

func _wirkung(id: String) -> float:
	return float(FILTER[id]["wirkung"])

func _ist_co2(id: String) -> bool:
	return FILTER[id].has("co2")

func _rauchfilter(werk: String) -> Array:
	return geplant(werk).filter(func(f): return not _ist_co2(f))

func _frei(werk: String) -> int:
	return int(WERKE[werk]["plaetze"]) - _rauchfilter(werk).size()

# Anteil des Schmutzes, der in den Filtern haengen bleibt (0..0.95)
func reinigung(werk: String) -> float:
	if not WERKE.has(werk):
		return 0.0
	var s := 0.0
	for f in drin(werk):
		s += _wirkung(f)
	return REST * s / float(WERKE[werk]["plaetze"])

func _drin_rauch(werk: String) -> Array:   # eingebaut, ohne CO2-Waescher
	return drin(werk).filter(func(f): return not _ist_co2(f))

# So viel weniger Rauch sieht man (0..0.95): jeder eingebaute Filter zaehlt sichtbar (Wunsch des Nutzers 29.12.2026)
func rauch_weniger(werk: String) -> float:
	if not WERKE.has(werk):
		return 0.0
	return maxf(reinigung(werk), 0.9 * _drin_rauch(werk).size() / float(WERKE[werk]["plaetze"]))

# So viel Prozent sauberer wird die Luft in der Stadt
func _luft_plus(werk: String, id: String, alt: String) -> float:
	var mehr: float = _wirkung(id) - (_wirkung(alt) if alt != "" else 0.0)
	return mehr * REST / float(WERKE[werk]["plaetze"]) * map.klima.staub_wert(werk)

# So viel Prozent sauberer ist die Luft durch alle eingebauten Filter dieser Art
func luft_von(id: String) -> float:
	var s := 0.0
	if not FILTER.has(id):
		return s
	for w in eingebaut:
		if staubt(w):
			s += eingebaut[w].count(id) * _luft_plus(w, id, "")
	return s

# So viele Filter dieser Art kann das Werk brauchen: freie Plaetze und solche mit einem schwaecheren Filter
func platz(werk: String, id: String) -> int:
	if not staubt(werk) or (WERKE[werk].has("nur") and not id in WERKE[werk]["nur"]):
		return 0
	if _ist_co2(id):
		return 1 if werk in FILTER[id]["nur"] and not (id in geplant(werk)) and not _rauchfilter(werk).is_empty() else 0
	return _frei(werk) + _rauchfilter(werk).filter(func(f): return _wirkung(f) < _wirkung(id)).size()

func anzahl(id: String) -> int:
	var n := 0
	for w in eingebaut:
		n += eingebaut[w].count(id)
	return n

# In diesen Werken steckt der Filter
func orte(id: String) -> String:
	return ", ".join(eingebaut.keys().filter(func(w): return id in eingebaut[w]).map(func(w): return String(werk_obj(w)["name"])))

func stand(id: String) -> String:
	return "%d-mal eingebaut: %s." % [anzahl(id), orte(id)]

# Wo man ihn noch einbauen kann (freier Platz oder ein schwaecherer Filter)
func noch_platz(id: String) -> String:
	var l: Array = []
	for w in WERKE:
		var n: int = platz(w, id)
		if n > 0:
			l.append(String(werk_obj(w)["name"]) + (" (%d×)" % n if n > 1 else ""))
	return "Noch Platz in: %s." % ", ".join(l) if not l.is_empty() else "Gerade hat kein Werk Platz dafür."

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

# Steht kein Filter zum Bauen da, sagt die Halle warum und was als Naechstes geht (Wunsch des Nutzers 26.12.2026)
func _warum_nicht() -> Array:
	var l: Array = []
	var erfunden: Array = FILTER.keys().filter(func(id): return id in map.researched)
	for id in erfunden:   # zu jedem: warum gerade nicht (was schon in Arbeit ist, steht darunter)
		if not map.prod.auftraege.any(func(a): return a["pid"] == id):
			l.append(["info", _genug(id), false])
	if erfunden.is_empty():
		l.append(["info", "Noch kein Filter erfunden.", false])
	elif l.is_empty():
		l.append(["info", "✔ Mehr Filter brauchen die Werke gerade nicht.", false])
	for id in FILTER.keys():   # der naechste neue Filter, den ein Werk brauchen kann
		if not (id in map.researched) and map._prod_visible(id) and WERKE.keys().any(func(w): return platz(w, id) > 0):
			l.append(["erfinden|" + id, "💡 Neuen Filter erfinden: %s" % _name(id), true])
			break
	return l

# ---- In der Halle bauen ----
# Eigene Hallen, in denen Max Filter baut: prod.filter_hallen(). Filter brauchen keinen Lagerplatz.
func bauen_liste(werk: String) -> Array:
	# Zuerst, was man bauen kann; die Erklaerungen stehen darunter
	var unten: Array = map.prod.in_arbeit(werk)
	for z in unten:
		if z[0] != "halle|erweitern":
			z[0] = "info"
	if map.prod.voll(werk):
		return [["info", "⛔ Ausgebucht: " + map.prod.voll_satz(werk).replace("Wir sind ausgebucht! ", ""), false]] + unten
	var l: Array = []
	for id in FILTER.keys():
		if not (id in map.researched):
			continue   # nur zeigen, was gebaut werden kann (Wunsch des Nutzers 22.12.2026)
		if offen(id) <= 0:
			continue
		var m: float = FILTER[id]["material"]
		var vorrat: int = int(map.prod.lager.get(id, 0))
		l.append([id, "🔧 %s bauen · Material %d EUR (im Lager: %d)" % [_name(id), int(m), vorrat], map._money_ok(m)])
	if l.is_empty():
		l = _warum_nicht()
	return l + unten

func bauen(id: String, werk: String) -> String:
	if id == "halle|erweitern":
		return map.halle_erweitern(werk)
	if id.begins_with("erfinden|"):
		map.zum_erfinden(id.get_slice("|", 1))
		return ""
	if not FILTER.has(id) or offen(id) <= 0 or map.prod.voll(werk):
		return "Eins nach dem anderen, Chef."
	if not map._pay(float(FILTER[id]["material"])):
		return "Dafür reicht das Geld nicht."
	map.projekte.hergestellt(id, float(FILTER[id]["material"]))
	var tage_hier: float = dauer(id, werk)
	map.prod.auftraege.append({"werk": werk, "pid": id, "n": 1, "art": "vorrat", "rest": tage_hier})
	map._rebuild_hand(true)
	return "Wir schrauben los. Der %s ist in %d Tagen fertig." % [_name(id), int(tage_hier)]

# ---- Fremdfertigung: Meister Hans baut in der Gewerbehalle, ohne eigene Montagehalle ----
const FREMD_KOSTEN := 2.0   # mal Material
# So viele Tage dauert ein Filter in diesem Werk: eine Stelle fuer Auftrag, Text und Balken
func dauer(id: String, werk: String) -> float:
	return float(FILTER[id]["tage"]) * (FREMD_ZEIT if werk == "gewerbe" else 1.0) / map.prod.TEMPO

const FREMD_ZEIT := 1.5     # alles Handarbeit, dauert laenger

func fremd_preis(id: String) -> float:
	return roundf(float(FILTER[id]["material"]) * FREMD_KOSTEN)

func fremd_liste() -> Array:
	var l: Array = map.prod.in_arbeit("gewerbe")
	if map.prod.voll("gewerbe"):
		l[0][0] = "info"
		return [["info", "⛔ Ausgebucht: " + map.prod.voll_satz("gewerbe").replace("Wir sind ausgebucht! ", ""), false]] + l
	for id in FILTER.keys():
		if not (id in map.researched) or offen(id) <= 0:
			continue   # nur zeigen, was gebaut werden kann
		else:
			l.append([id, "🔧 %s bauen lassen · %d EUR, %d Tage" % [_name(id), int(fremd_preis(id)), int(FILTER[id]["tage"] * FREMD_ZEIT / map.prod.TEMPO)], map._money_ok(fremd_preis(id))])
	if l.all(func(z): return String(z[0]).begins_with("info") or String(z[0]).begins_with("weg|") or z[0] == "halle|erweitern"):
		l = _warum_nicht() + l
	return l

func fremd_bauen(id: String) -> String:
	if id.begins_with("erfinden|"):
		map.zum_erfinden(id.get_slice("|", 1))
		return ""
	if not FILTER.has(id) or offen(id) <= 0 or map.prod.voll("gewerbe"):
		return "Eins nach dem anderen, Max. Mehr Hände habe ich nicht."
	if not map._pay(fremd_preis(id)):
		return "Dafür reicht das Geld nicht."
	var tage: float = dauer(id, "gewerbe")
	map.projekte.hergestellt(id, fremd_preis(id))
	map.prod.auftraege.append({"werk": "gewerbe", "pid": id, "n": 1, "art": "vorrat", "rest": tage})
	map._rebuild_hand(true)
	return "Abgemacht. Der %s ist in %d Tagen fertig. In einer eigenen Montagehalle zahlst du nur die Hälfte." % [_name(id), int(tage)]

# ---- In der Fabrik verkaufen ----
func verkauf_liste(werk: String) -> Array:
	var l: Array = []
	var namen: String = ", ".join(drin(werk).map(_name))
	for e in einbau:
		if e["werk"] == werk:
			l.append(["info", "👷 %s wird eingebaut, noch %s." % [_name(e["id"]), map._tage_text(float(e["rest"]))], false])
	var arbeiten_n: int = l.size()
	var warten: String = warte_satz()
	l.append(["info", "Filter eingebaut: %d von %d%s" % [drin(werk).filter(func(f): return not _ist_co2(f)).size(), int(WERKE[werk]["plaetze"]), " (%s)" % namen if namen != "" else ""], false])
	if not staubt(werk):
		l.append(["info", "✔ Hier kommt kein Dreck mehr heraus", false])
		return l
	if warten != "":   # einen zweiten gibt es erst, wenn der erste fertig ist
		if FILTER.keys().any(func(id): return platz(werk, id) > 0 and int(map.prod.lager.get(id, 0)) > 0):
			l.append(["info", "⛔ " + warten, false])
		return l
	for id in FILTER.keys():
		if platz(werk, id) <= 0:
			continue
		if not (id in map.researched) or int(map.prod.lager.get(id, 0)) <= 0:
			continue   # nur zeigen, was eingebaut werden kann
		else:
			var alt: String = _ersetzt(werk, id)
			l.append([id, "🧯 %s einbauen%s · %s · du bekommst %d EUR" % [_name(id), " statt %s" % _name(alt) if alt != "" else "", _nutzen(werk, id, alt), int(_preis(id, alt))], true])
	if l.size() == 1 and arbeiten_n == 0:
		# Sagen, welcher Filter noch hineinpasst und was dafuer fehlt; "Noch kein Filter im Lager" verwirrte, wenn einer gerade erst eingebaut war (Nutzer, 29.12.2026)
		var gut: Array = FILTER.keys().filter(func(id): return id in map.researched and platz(werk, id) > 0)
		gut.sort_custom(func(a, b): return _wirkung(a) > _wirkung(b))
		if gut.is_empty():
			l.append(["info", "Hier passt nur noch ein besserer Filter: erst erfinden, dann bauen lassen.", false])
		else:
			var id: String = gut[0]
			if map.prod.auftraege.any(func(a): return a["pid"] == id):
				l.append(["info", "%s: wird gerade gebaut, passt hier noch %d-mal." % [_name(id), platz(werk, id)], false])
			else:
				l.append(["info", "%s passt hier noch %d-mal, im Lager liegt aber keiner: erst bauen lassen." % [_name(id), platz(werk, id)], false])
	return l

func _nutzen(werk: String, id: String, alt: String) -> String:
	if _ist_co2(id):
		return "CO2 -%d t" % int(_weniger_co2(werk, id))
	if map.klima.staub_wert(werk) <= 0.0:
		return "keine Demonstranten mehr"
	return "Feinstaub -%s µg" % String.num(_luft_plus(werk, id, alt) * map.klima.STAUB_JE_PUNKT, 1).replace(".", ",")

# Sind alle Plaetze voll, wird der schwaechste Filter getauscht
func _ersetzt(werk: String, id: String) -> String:
	return _schwaechster(werk) if _frei(werk) <= 0 and not _ist_co2(id) else ""

func _schwaechster(werk: String) -> String:
	var l: Array = _rauchfilter(werk)
	l.sort_custom(func(a, b): return _wirkung(a) < _wirkung(b))
	return l[0]

func _preis(id: String, alt: String) -> float:
	return roundf(float(map.PRODUCTS[id][1]) * VERKAUF_FAKTOR * (TAUSCH if alt != "" else 1.0) * map.gewinn_faktor())

# Wo baut Max diesen Filter zuerst? Erst bauen, dann verkaufen (fuer K.I., Wunsch des Nutzers 22.12.2026)
# Das Werk, das am meisten fuer ihn zahlt
func bestes_werk(id: String) -> Dictionary:
	var best := ""
	for w in WERKE:
		if platz(w, id) > 0 and (best == "" or _preis(id, _ersetzt(w, id)) > _preis(id, _ersetzt(best, id))):
			best = w
	return werk_obj(best) if best != "" else {}

func wo_bauen(id: String) -> String:
	var mat_: int = int(FILTER[id]["material"])
	for w in map.prod.filter_hallen():
		return "Zuerst bauen: Geh in deine %s und wähle „🏗️ Erfindungen bauen“. Du zahlst nur das Material (%d €), nach %d Tagen liegt er im Lager." % ["Lagerhalle" if w == "lagerhalle" else "Montagehalle", mat_, int(FILTER[id]["tage"] / map.prod.TEMPO)]
	return "Zuerst bauen: Geh in die Gewerbehalle zu Meister Hans und wähle „🏗️ Erfindungen bauen“. Das kostet %d € und dauert %d Tage. Mit einer eigenen Montagehalle (Bauen) zahlst du nur das Material, %d €." % [int(fremd_preis(id)), int(FILTER[id]["tage"] * FREMD_ZEIT / map.prod.TEMPO), mat_]

# Wo verkauft Max diesen Filter jetzt? Werke mit freiem Platz und was sie zahlen (fuer K.I., Wunsch des Nutzers)
func wo_verkaufen(id: String) -> String:
	var orte_: Array = []
	for w in WERKE:
		if platz(w, id) > 0:
			orte_.append("%s (%d €)" % [String(werk_obj(w)["name"]), int(_preis(id, _ersetzt(w, id)))])
	if orte_.is_empty():
		return "Gerade hat kein Werk Platz für %s. Brauchen die Werke später mehr, sage ich es dir. Bis dahin kann Marco ihn ins Ausland verkaufen (Import-Export-Firma)." % _name(id)
	var t: String = "Verkaufen kannst du %s hier: %s. Geh in das Werk und wähle „Filter anbieten“." % [_name(id), ", ".join(orte_)]
	t += " Unter „Erfinden“ siehst du auch, wer noch einen Filter braucht."
	return t if einbau.is_empty() else t + " " + warte_satz()

func _weniger_co2(werk: String, id: String) -> float:
	return roundf(float(werk_obj(werk)["emission"]) * float(FILTER[id].get("co2", 0.0)))

func verkaufen(werk: String, id: String) -> String:
	if not FILTER.has(id) or platz(werk, id) <= 0 or int(map.prod.lager.get(id, 0)) <= 0:
		return "Gerade nicht, Max."
	if warte_satz() != "":
		return warte_satz()
	var gekostet: float = map.projekte.entnommen(id, 1)
	map.prod.lager[id] = int(map.prod.lager[id]) - 1
	if int(map.prod.lager[id]) <= 0:
		map.prod.lager.erase(id)
		if map._ki != null:   # der Filter ist weg, also stimmt "ist fertig, verkauf ihn" nicht mehr
			map._ki.vergiss("× %s ist fertig!" % _name(id))
	var alt: String = _ersetzt(werk, id)
	var nutzen: String = _nutzen(werk, id, alt)
	var weniger: float = _weniger_co2(werk, id)
	var geld: float = _preis(id, alt)
	map.projekte.buche(id, 1, geld, geld - gekostet, weniger)
	var erster: bool = geplant(werk).is_empty()
	einbau.append({"werk": werk, "id": id, "alt": alt, "rest": EINBAU_TAGE})
	map._restzeiten()
	if map.dash != null:
		map.dash.player_capital += geld
		map.dash.update_dashboard_ui()
	if erster and werk != "saegewerk":   # Sepp gehoert nicht zu Brachvogel; beim zweiten Filter im selben Werk hat sich Brachvogel schon daran gewoehnt
		_aergern()
	map._rebuild_hand(true)
	return "Abgemacht! Der %s wird eingebaut%s. Das dauert 5 Tage, jeden Tag arbeitest du 8 Stunden selbst daran. Dann bringt er: %s. Du bekommst %d Euro.%s" % [_name(id), " und ersetzt den alten %s" % _name(alt) if alt != "" else "", nutzen, int(geld), " Platz für weitere Filter: %d." % _frei(werk) if _frei(werk) > 0 else ""]

# ---- Brachvogel ----
func anbieten_brachvogel() -> String:
	if _angebot_jahr != map._year():
		_angebot_jahr = map._year()
		_aergern()
	return SCHIMPFEN[randi() % SCHIMPFEN.size()]
