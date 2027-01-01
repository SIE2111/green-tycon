extends RefCounted
# Umweltziele je Jahrzehnt: Erst wenn alle geschafft sind, beginnt das naechste Jahrzehnt.
# Sonst gibt es eine Verlaengerung: Der Kalender bleibt im letzten Jahr stehen, das Spiel laeuft weiter.
# Konzept und Zahlen: docs/dekadenziele.md. Werte kommen aus Klima.gd, map = BuildingMap.

# Feinstaub, Restmuell und CO2 zaehlen in jedem Jahrzehnt, dazu Wasser oder Strom (Wunsch des Nutzers).
# Jahrzehnt -> [Thema, [[Wert, Ziel], ...], Tipp]. Bei co2 (t), staub (µg) und muell (kg) ist das Ziel die Hoechstmenge.
const ZIELE := {
	1980: ["Saubere Luft, sauberes Wasser, weniger CO2", [["staub", 35.0], ["muell", 115.0], ["co2", 450.0], ["wasser", 67.0]], "Filter machen die Luft sauber und bringen Geld. Für weniger CO2: Spar auf die Gewerbehalle und bau sie sauber um. Das hat bis 1989 Zeit, das Geld vom Stadt-Projekt hilft dabei."],
	1990: ["Müll trennen, erster Windstrom, weniger CO2", [["staub", 12.0], ["muell", 68.0], ["co2", 345.0], ["strom", 40.0]], "Mehr Autos bringen mehr Feinstaub: Fernwärme, Park-and-ride und Moderner Bahnhof helfen. Recyclinghof und große Recyclinganlage helfen beim Müll, Windrad und Windpark beim Strom. Alte Werke umbauen spart viel CO2."],
	2000: ["Energie aus Sonne und Wind, weniger CO2", [["staub", 12.0], ["muell", 50.0], ["co2", 490.0], ["strom", 70.0]], "Offshore-Windpark und Solarpark bringen viel sauberen Strom. Kauf noch ein altes Werk und bau es um."],
	2010: ["Strom speichern, CO2 einfangen", [["staub", 12.0], ["muell", 42.0], ["co2", 275.0], ["strom", 90.0]], "Speicher und Solardächer helfen beim Strom. Ab 2014 fängt der CO2-Wäscher im Kraftwerk die Hälfte vom CO2."],
	2020: ["Natur und Kreislauf, weniger CO2", [["staub", 12.0], ["muell", 42.0], ["co2", 110.0], ["wasser", 90.0]], "Moor und Auwald reinigen das Wasser, die Kreislauf-Fabrik macht aus Altem Neues. Das Kohlekraftwerk muss weg."],
	2030: ["Klimaneutrale Stadt ohne CO2", [["staub", 12.0], ["muell", 42.0], ["co2", 0.0], ["strom", 95.0]], "Bau die letzten alten Werke um. Geothermie und große Windräder liefern den Rest vom Strom, CO2-Filter und CO2-Speicher gleichen den Rest aus."],
}
# Die Stadt muss wachsen und gebaut werden. Ziel am Ende des Jahrzehnts, immer mindestens.
# "bauwerke" = verschiedene neue Bauwerke, die stehen; "ideen" = Erfindungen (beides zusammen seit 1980)
# Erfindungen-Ziel knapp unter allem, was es im Jahrzehnt gibt: erst gegen Ende geschafft (Wunsch des Nutzers 22.12.2026)
# Bauwerke: hoechstens drei Baustellen gleichzeitig (BAU_GLEICHZEITIG), das sind etwa 17 bis 22 neue Arten je Jahrzehnt
const STADT_ZIELE := {
	1980: {"einwohner": 6000, "zufrieden": 84, "bauwerke": 38, "ideen": 24},
	1990: {"einwohner": 8200, "zufrieden": 95, "bauwerke": 78, "ideen": 46},
	2000: {"einwohner": 10800, "zufrieden": 95, "bauwerke": 105, "ideen": 66},
	2010: {"einwohner": 13000, "zufrieden": 95, "bauwerke": 130, "ideen": 87},
	2020: {"einwohner": 16000, "zufrieden": 95, "bauwerke": 145, "ideen": 110},
	2030: {"einwohner": 19000, "zufrieden": 95, "bauwerke": 162, "ideen": 131},
}
const STADT := {"einwohner": ["👥", "Einwohner"], "zufrieden": ["😊", "Zufriedenheit"], "bauwerke": ["🏗️", "Verschiedene Bauwerke"], "ideen": ["💡", "Erfindungen"]}
const STADT_TIPP := "Damit die Stadt wächst, braucht es Wohnungen, Arbeit, Freizeit und saubere Luft."
const START_CO2 := 565.0
const GEPLANT := 3650.0    # Tage: zehn Jahre. Jeder Tag frueher ist ein Pluspunkt, jeder spaeter ein Minuspunkt (Wunsch des Nutzers 29.12.2026)
const PRAEMIE := 10000.0   # Foerdergeld fuer jedes geschaffte Jahrzehnt

const RanglisteScript := preload("res://scripts/Rangliste.gd")

var map
var aktiv := false             # laeuft gerade eine Verlaengerung?
var jahre := 0                 # so viele Jahre Verlaengerung in diesem Jahrzehnt
var sterne: Dictionary = {}    # "1980" -> 1 bis 3
var punkte: Dictionary = {}    # "1980" -> so viele Tage frueher (+) oder spaeter (-) als geplant
var fertig_am := -1.0          # gebrauchte Tage, als das letzte Ziel geschafft war; -1 = noch offen
var zeugnis: Control = null    # offenes Zeugnis: solange steht die Zeit
var gehalten: Dictionary = {}  # Umweltziele, die in diesem Jahrzehnt schon einmal geschafft waren
var anfang: Dictionary = {}    # Werte zu Beginn des Jahrzehnts, fuer das Zeugnis
var verlauf: Dictionary = {}   # "1990" -> alle Werte zu Beginn, fuer die Uebersicht
var gebaut: Dictionary = {}    # "id|typ" -> Jahrzehnt, in dem es dazukam (nur abgeschlossene)
var gebaut_da := false
var offen: Dictionary = {}     # welche Gruppen in der Uebersicht aufgeklappt sind

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"aktiv": aktiv, "jahre": jahre, "sterne": sterne, "punkte": punkte, "fertig_am": fertig_am, "gehalten": gehalten, "anfang": anfang, "verlauf": verlauf, "gebaut": gebaut, "gebaut_da": gebaut_da, "zskala": 2}

func laden(d: Dictionary) -> void:
	aktiv = bool(d.get("aktiv", false))
	jahre = int(d.get("jahre", 0))
	sterne = d.get("sterne", {})
	punkte = d.get("punkte", {})
	fertig_am = float(d.get("fertig_am", -1.0))
	gehalten = d.get("gehalten", {})
	anfang = d.get("anfang", {})
	_co2_problem()
	verlauf = d.get("verlauf", {})
	gebaut = d.get("gebaut", {})
	gebaut_da = bool(d.get("gebaut_da", false))
	if int(d.get("zskala", 1)) < 2:   # Zufriedenheit wird seit 17.12.2026 strenger gerechnet
		anfang.erase("zufrieden")

func dek() -> int:
	return clampi(int(map._year()) / 10 * 10, 1980, 2030)

# Ab den 1990ern zaehlt der Stand zu Beginn des Jahrzehnts: Nichts ist von Anfang an geschafft.
# Wer schon weiter ist als das feste Ziel, muss noch ein Stueck besser werden (SCHRITT), bis zur Grenze.
const SCHRITT := {"staub": 10.0, "muell": 10.0, "wasser": 10.0, "strom": 10.0}   # CO2: 15 % weniger
const GRENZE := {"co2": 0.0, "staub": 10.0, "muell": 40.0, "wasser": 70.0, "strom": 90.0}   # mehr wird nie verlangt

# Jedes neue Jahrzehnt bringt neue Probleme (Wunsch des Nutzers: am Anfang ist kein Ziel schon erfuellt):
# mehr Verkehr, Verpackungen und Stromverbrauch, neue Schadstoffe im Wasser, hoehere Erwartungen.
# Jedes neue Bauwerk und jede neue Erfindung baut einen Teil ab, nach PROBLEM_WEG Stueck ist alles geloest.
const PROBLEME := {"staub": 12.0, "muell": 30.0, "wasser": 10.0, "strom": 10.0, "zufrieden": 10.0}
const PROBLEM_WEG := 10.0

const PROBLEM_CO2 := 60.0

# War die Stadt zu Beginn schon bei null, kommt auch beim CO2 ein neues Problem dazu
func _co2_problem() -> void:
	if anfang.has("probleme") and not anfang.has("co2_neu") and float(anfang.get("co2", 999.0)) <= 5.0:
		anfang["co2_neu"] = PROBLEM_CO2
		anfang["co2"] = float(anfang["co2"]) + PROBLEM_CO2

func problem(k: String) -> float:
	if map._ended:   # 2040 ist Schluss: keine neuen Probleme mehr
		return 0.0
	if k == "co2":
		return float(anfang.get("co2_neu", 0.0)) * problem_rest() if anfang.has("co2_neu") else 0.0
	if not PROBLEME.has(k) or not anfang.has("probleme"):
		return 0.0
	return float(PROBLEME[k]) * problem_rest()

func problem_rest() -> float:
	var neu: float = stand("bauwerke") - float(anfang.get("bauwerke", 0.0)) + stand("ideen") - float(anfang.get("ideen", 0.0))
	return clampf(1.0 - neu / PROBLEM_WEG, 0.0, 1.0)

# Ein Jahrzehnt, das ohne die neuen Probleme begonnen hat, behaelt seine alten Untergrenzen: Ziele nie mitten drin verschaerfen
const GRENZE_ALT := {"staub": 35.0, "muell": 80.0}

func _grenze(k: String) -> float:
	if not anfang.has("probleme") and GRENZE_ALT.has(k):
		return float(GRENZE_ALT[k])
	return float(GRENZE[k])

func ziele() -> Array:
	return umweltziele() + stadtziele()

func umweltziele() -> Array:
	return ZIELE[dek()][1].map(func(z): return [z[0], _ziel_wert(z[0], float(z[1]))])

# Wie bei den Umweltzielen: Ab den 1990ern zaehlt, was seit Beginn des Jahrzehnts dazukommt.
# Wer schon weiter ist als das feste Ziel, muss noch ein Stueck zulegen (STADT_SCHRITT).
const STADT_SCHRITT := {"einwohner": 600.0, "zufrieden": 8.0, "bauwerke": 10.0, "ideen": 10.0}

func stadtziele() -> Array:
	_merke_stadt()
	return STADT.keys().map(func(k):
		var ziel: float = float(STADT_ZIELE[dek()][k])
		if dek() > 1980 and not map._ended:
			var hoechstens: float = 95.0 if k == "zufrieden" else float(STADT_ZIELE[2030][k])
			if k == "einwohner":
				hoechstens = INF   # immer mehr als zu Beginn
			ziel = maxf(ziel, minf(hoechstens, ceilf(_start(k) + float(STADT_SCHRITT[k]))))
		return [k, ziel])

# Aeltere Spielstaende kennen den Stand zu Beginn noch nicht: dann gilt der jetzige
func _merke_stadt() -> void:
	if dek() == 1980:
		return
	for k in STADT:
		if not anfang.has(k):
			anfang[k] = stand(k)

func _start(k: String) -> float:
	return float(anfang.get(k, -1.0))

# So viel CO2 darf vom Stand zu Beginn des Jahrzehnts hoechstens bleiben. In den 2000ern bauen Brachvogels neue Werke
# viel CO2 dazu und kosten viel Geld, danach geht es schneller (mit der Simulation abgestimmt, 26.12.2026)
const CO2_REST := {1980: 1.0, 1990: 0.9, 2000: 1.0, 2010: 0.86, 2020: 0.7, 2030: 0.6}

func _ziel_wert(k: String, fest: float) -> float:
	var s: float = _start(k)
	if dek() == 1980 or s < 0.0 or map._ended:
		return fest
	var p: float = float(PROBLEME.get(k, 0.0)) if anfang.has("probleme") else 0.0
	if map.klima.HAUPT.has(k):
		var weniger: float = s * float(CO2_REST[dek()]) if k == "co2" else s - p - float(SCHRITT[k])
		return minf(fest, floorf(maxf(_grenze(k), weniger)))
	# immer ueber dem Stand zu Beginn, aber nicht mehr als ohne die neuen Probleme moeglich ist
	var mehr: float = maxf(fest, ceilf(minf(float(GRENZE[k]), s + p + float(SCHRITT[k]))))
	if p > 0.0 and k == "wasser":
		mehr = maxf(minf(mehr, floorf(s + p)), floorf(s) + 1.0)
	return mehr

func stand(k: String) -> float:
	match k:
		"einwohner":
			return float(map.population)
		"zufrieden":
			return float(map._zufrieden())
		"bauwerke":
			var eigene := {}   # einmal durch alle Objekte, nicht je Gebaeude (war sehr langsam)
			for o in map.objs:
				if o["owner"] == "player":
					eigene[o["type"]] = true
			var anzahl := 0
			for t in map.NEW_BUILDINGS:
				if eigene.has(t) and not t in map.treff.HAEUSER:   # Schule, Bank ... sind gekauft, nicht gebaut
					anzahl += 1
			return float(anzahl)
		"ideen":
			return float(map.researched.filter(func(p): return p != "stahl").size())
	return map.klima.menge(k) if map.klima.HAUPT.has(k) else map.klima.wert(k)

# In der Verlaengerung waechst die Stadt weiter: Restmuell je Einwohner stiege, sauberer Strom fiele, und wenn schon alles
# gebaut ist, ginge das Jahrzehnt nie zu Ende. Was einmal geschafft war, zaehlt dort weiter (Nutzer, 29.12.2026).
# CO2 nicht: Das laesst sich mit Umbauten immer weiter senken.
const HALTEN := ["staub", "muell", "wasser", "strom"]

func _gehalten(k: String) -> bool:
	return aktiv and gehalten.has(k)

func geschafft(z: Array) -> bool:
	return map._ended or _gehalten(z[0]) or _erreicht(z)   # am Ende waren alle geschafft

func _erreicht(z: Array) -> bool:
	return stand(z[0]) <= float(z[1]) if map.klima.HAUPT.has(z[0]) else stand(z[0]) >= float(z[1])

func alle() -> bool:
	return ziele().all(geschafft)

func name_von(k: String) -> String:
	if STADT.has(k):
		return "%s %s" % STADT[k]
	var d: Dictionary = map.klima.HAUPT[k] if map.klima.HAUPT.has(k) else map.klima.WERTE[k]
	return "%s %s" % [d["emoji"], d["kurz"]]

# "23 von 40 %" oder "560 t, höchstens 550 t". Gerundet wird so, dass ein knapp verfehltes Ziel nie wie erreicht aussieht.
# "höchstens 80 µg" oder "mindestens 30 %"
func ziel_text(z: Array) -> String:
	return ("höchstens " if map.klima.HAUPT.has(z[0]) else "mindestens ") + _wert_text(z[0], z[1])

func wert_jetzt(k: String) -> String:
	return _wert_text(k, stand(k))

func stand_text(z: Array) -> String:
	if _gehalten(z[0]) and not _erreicht(z):
		return "%s, war schon geschafft" % wert_jetzt(z[0])
	if map.klima.HAUPT.has(z[0]):
		return "%s, höchstens %s" % [map.klima.menge_text(z[0]), _wert_text(z[0], z[1])]
	if STADT.has(z[0]):
		return "%s von %s" % [_wert_text(z[0], floorf(stand(z[0]))), _wert_text(z[0], z[1])]
	return "%d von %d %%" % [floori(stand(z[0])), int(z[1])]

const BALKEN_1980 := {"co2": START_CO2, "staub": 113.0, "muell": 240.0, "wasser": 14.0, "strom": 4.0}   # so beginnt das Spiel

func anteil(z: Array) -> float:
	if STADT.has(z[0]):
		if geschafft(z):
			return 1.0
		var von: float = _start(z[0]) if dek() > 1980 else float({"einwohner": 5000.0, "zufrieden": 40.0}.get(z[0], 0.0))
		return clampf((stand(z[0]) - von) / maxf(1.0, float(z[1]) - von), 0.0, 1.0)
	# Balken immer vom Stand zu Beginn des Jahrzehnts (leer) bis zum Ziel (voll)
	var s: float = _start(z[0]) if dek() > 1980 else float(BALKEN_1980.get(z[0], 0.0))
	if geschafft(z):
		return 1.0
	if s < 0.0 or absf(float(z[1]) - s) < 0.001:
		return 0.0
	return clampf((stand(z[0]) - s) / (float(z[1]) - s), 0.0, 1.0)

# Sind weniger Leute da als zu Beginn, bleibt der Balken leer: dann steht der Grund auf der Karte (Wunsch des Nutzers 28.12.2026)
func _leer_grund(k: String) -> String:
	if k != "einwohner":
		return ""
	var von: float = _start(k) if dek() > 1980 else 5000.0
	if stand(k) >= von:
		return ""
	var grund: String = "Feinstaub über 60 µg bremst den Zuzug." if map._luft_not() > 0.05 else "Zufriedene Leute ziehen eher zu."
	return "Balken zählt ab %s. %s" % [map.projekte.punkte(von), grund]

func fehlt_text() -> String:
	return ", ".join(ziele().filter(func(z): return not geschafft(z)).map(func(z): return "%s %s" % [name_von(z[0]), stand_text(z)]))

# CO2-Soll fuer die Uhr: gleichmaessig vom Ziel des letzten Jahrzehnts zum jetzigen
func co2_soll(jahr: int) -> float:
	var d: int = clampi(jahr / 10 * 10, 1980, 2030)
	var von: float = START_CO2 if d == 1980 else _co2_ziel(d - 10)
	var bis: float = _co2_ziel(d)
	if d == dek() and d > 1980 and _start("co2") >= 0.0:   # dieselben Zahlen wie auf der Zielkarte
		von = _start("co2")
		bis = _ziel_wert("co2", bis)
	return lerpf(von, bis, clampf((jahr - d) / 9.0, 0.0, 1.0))

func _co2_ziel(d: int) -> float:
	for z in ZIELE[d][1]:
		if z[0] == "co2":
			return z[1]
	return 0.0

func stern_text(d: int) -> String:
	var n: int = int(sterne.get(str(d), 0))
	return "⭐".repeat(n) + ("💡" if n > 0 and quiz_voll(d) else "")

# Alle Quizfragen des Jahrzehnts geloest: Zusatz-Stern
func quiz_voll(d: int) -> bool:
	var l: Array = map.klima.QUIZ.keys().filter(func(j): return j / 10 * 10 == d)
	return not l.is_empty() and l.all(map.klima.quiz_geloest)

func _gebaeude_schluessel() -> Array:
	return map.objs.filter(func(o): return o["owner"] == "player" and not (o["type"] in ["leer", "baustelle", "abriss"])).map(func(o): return "%s|%s" % [o["id"], o["type"]])

# In welchem Jahrzehnt kam das Gebaeude dazu?
func gebaut_dek(o: Dictionary) -> int:
	if not gebaut_da and dek() > 1980:   # aelterer Spielstand: nach dem Jahrzehnt der Bauart schaetzen
		gebaut_da = true
		for x in map.objs:
			if x["owner"] == "player" and int(map.BUILD_YEAR.get(x["type"], 1980)) < dek():
				gebaut["%s|%s" % [x["id"], x["type"]]] = 1980 if int(map.BUILD_YEAR.get(x["type"], 1980)) < 1990 else int(map.BUILD_YEAR[x["type"]]) / 10 * 10
	return int(gebaut.get("%s|%s" % [o["id"], o["type"]], dek()))

# ---- Jahreswechsel ----

# So viele Tage hat Max in diesem Jahrzehnt schon gebraucht, die Verlaengerung zaehlt mit
func tage() -> float:
	return (int(map._year()) % 10 + jahre) * map.DAYS_PER_YEAR + map._days_done

# So viele Punkte gaebe es, wenn jetzt alles geschafft waere
func punkte_jetzt() -> int:
	return roundi(GEPLANT - (fertig_am if fertig_am >= 0.0 else tage()))

# Einmal geschafft bleibt geschafft, auch wenn ein Wert wieder faellt, bevor die Karte frei ist
func pruefen() -> bool:
	for z in umweltziele():
		if z[0] in HALTEN and not gehalten.has(z[0]) and _erreicht(z):
			gehalten[z[0]] = true
	if fertig_am < 0.0 and not map._ended and alle():
		fertig_am = tage()
	return fertig_am >= 0.0

# Wer frueher fertig ist, springt ins naechste Jahrzehnt: Die uebersprungenen Jahre kosten seine Erfindungen nichts
func ueberspringen(n: int) -> void:
	for pid in map.researched:
		map.res_year[pid] = map._res_year(pid) + n
	for pid in map._lic_blocked:
		map._lic_blocked[pid] = int(map._lic_blocked[pid]) + n

func zeugnis_offen() -> bool:
	return zeugnis != null and is_instance_valid(zeugnis) and not zeugnis.is_queued_for_deletion()

# Vor dem Wechsel gerufen. true = Verlaengerung, der Kalender bleibt stehen
func jahresende() -> bool:
	if map._year() % 10 != 9:
		return false
	if pruefen():
		return false
	aktiv = true
	jahre += 1
	_altern()
	return true

# In der Verlaengerung steht der Kalender, aber alles andere wird ein Jahr aelter
func _altern() -> void:
	for pid in map.researched:
		map.res_year[pid] = map._res_year(pid) - 1
	for pid in map._lic_blocked:
		map._lic_blocked[pid] = int(map._lic_blocked[pid]) - 1
	map.prod.auftrag_jahr.clear()   # Zuzug laeuft ueber _next_year auch in der Verlaengerung weiter
	map.filt._angebot_jahr = 0

func punkte_jetzt_fertig() -> int:
	var n: int = roundi(GEPLANT - fertig_am) if fertig_am >= 0.0 else 0
	fertig_am = -1.0
	return n

# Direkt nach dem Wechsel gerufen; alt = Jahrzehnt davor
func neues_jahrzehnt(alt: int) -> void:
	var zeugnis: Array = []
	for z in ZIELE[alt][1]:
		zeugnis.append([z[0], float(anfang.get(z[0], -1.0)), stand(z[0])])
	for k in STADT:
		zeugnis.append([k, -1.0, stand(k)])
	punkte[str(alt)] = punkte_jetzt_fertig()
	sterne[str(alt)] = 3 if jahre == 0 else (2 if jahre <= 2 else 1)
	aktiv = false
	jahre = 0
	gehalten = {}
	map.brach.tick()   # Brachvogels neue Werke (ab 2000) zuerst, sonst fehlt ihr CO2 im Startwert und das Ziel ist zu streng
	anfang = {}
	anfang["bauwerke"] = stand("bauwerke")
	anfang["ideen"] = stand("ideen")
	anfang["probleme"] = 1.0
	for k in map.klima.HAUPT.keys() + map.klima.WERTE.keys() + STADT.keys():
		anfang[k] = stand(k)
	_co2_problem()
	if map._ki != null and not map._ended:
		map._ki.zeige("✨ Max, neues Jahrzehnt, neue Probleme: mehr Autos, mehr Verpackungen, mehr Stromverbrauch und höhere Erwartungen. Jedes neue Bauwerk und jede neue Erfindung hilft. Nach %d Stück ist es geschafft." % int(PROBLEM_WEG))
	for key in _gebaeude_schluessel():
		if not gebaut.has(key):
			gebaut[key] = alt
	gebaut_da = true
	if map.dash != null:
		map.dash.player_capital += PRAEMIE
	verlauf[str(dek())] = werte_jetzt()
	_zeugnis(alt, zeugnis)

# Was K.I. in diesem Jahr zum Ziel sagt ("" = nichts)
func ki_text(jahr: int) -> String:
	if alle():
		return ""
	match jahr % 10:
		6:
			return "🎯 Halbzeit, Max! Es fehlt noch: %s. %s" % [fehlt_text(), ZIELE[dek()][2]]
		8:
			return "🎯 Nur noch dieses und nächstes Jahr! Es fehlt noch: %s." % fehlt_text()
	return ""

func ki_verlaengerung() -> String:
	return "⏳ Verlängerung, Max! Das Jahr %d geht weiter, bis alle Ziele geschafft sind. Jeder Tag kostet jetzt einen Punkt. Es fehlt noch: %s. Tipp: %s" % [map._year(), fehlt_text(), ZIELE[dek()][2]]

func ki_antwort() -> String:
	var d: int = dek()
	var l: Array = ziele().map(func(z): return "%s %s %s" % ["✔" if geschafft(z) else "✖", name_von(z[0]), stand_text(z)])
	return "Dein Ziel der %der heißt „%s“:\n%s\n%s" % [d, ZIELE[d][0], "\n".join(l), "Alles geschafft, super!" if alle() else ZIELE[d][2] + (" Vorher beginnt das nächste Jahrzehnt nicht." if d < 2030 else "")]

# ---- Fenster ----

func _wert_text(k: String, w: float) -> String:
	if k == "einwohner":
		return map.projekte.punkte(w)
	if k in ["bauwerke", "ideen"]:
		return str(int(w))
	return "%d %s" % [ceili(w - 0.001), map.klima.HAUPT[k]["einheit"]] if map.klima.HAUPT.has(k) else "%d %%" % floori(w)

# Zeugnis der Stadt am Ende eines Jahrzehnts, dazu das neue Ziel
func _zeugnis(alt: int, werte: Array) -> void:
	var p = map.projekte
	var root := PanelContainer.new()
	root.z_index = 90
	zeugnis = root
	root.add_theme_stylebox_override("panel", p._kasten(Color(0.97, 0.94, 0.83), 20, Color(0.3, 0.55, 0.25), 5))
	# oben das X, darunter der Text zum Scrollen, ganz unten der Knopf (immer sichtbar)
	var aussen := VBoxContainer.new()
	aussen.add_theme_constant_override("separation", 8)
	root.add_child(aussen)
	var kreuz := Button.new()
	kreuz.text = "✖"
	kreuz.tooltip_text = "Schließen"
	kreuz.focus_mode = Control.FOCUS_NONE
	kreuz.size_flags_horizontal = Control.SIZE_SHRINK_END
	kreuz.custom_minimum_size = Vector2(40, 40)
	var finale: bool = map._year() >= map.END_YEAR
	kreuz.pressed.connect(func():
		root.queue_free()
		if finale:
			_finale())
	aussen.add_child(kreuz)
	var rollen := ScrollContainer.new()
	rollen.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	aussen.add_child(rollen)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 8)
	rollen.add_child(v)
	var dunkel := Color(0.15, 0.2, 0.1)
	var zeile := func(s: String, g: int, farbe: Color = Color(0.15, 0.2, 0.1)) -> void:
		var l: Label = p._text(map.Stadt.t(s), g, farbe)
		l.custom_minimum_size.x = 520.0
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	zeile.call("📜 Zeugnis für Smogville: die %der" % alt, 24)
	zeile.call("⭐".repeat(int(sterne[str(alt)])), 30)
	var pkt: int = int(punkte.get(str(alt), 0))
	zeile.call("🏆 %d Tage früher als geplant: +%d Punkte" % [pkt, pkt] if pkt > 0 else ("🏆 Genau nach Plan: 0 Punkte" if pkt == 0 else "🏆 %d Tage später als geplant: %d Punkte" % [-pkt, pkt]), 21, Color(0.1, 0.45, 0.2) if pkt >= 0 else Color(0.7, 0.2, 0.1))
	if punkte.size() > 1:
		zeile.call("Zusammen: %s Punkte" % RanglisteScript.zahl(gesamt()), 17)
	v.add_child(RanglisteScript.spalten(map, alt, 5, dunkel, Color(0.1, 0.45, 0.2)))
	v.add_child(HSeparator.new())
	zeile.call({3: "Alles pünktlich geschafft!", 2: "Geschafft, mit kurzer Verlängerung.", 1: "Geschafft! Durchhalten lohnt sich."}[int(sterne[str(alt)])], 17)
	for w in werte:
		zeile.call("✔ %s: %s%s" % [name_von(w[0]), "von %s auf " % _wert_text(w[0], w[1]) if w[1] >= 0.0 else "", _wert_text(w[0], w[2])], 18)
	zeile.call("💶 Fördergeld für die Stadt: +%s €" % p.punkte(PRAEMIE), 17)
	if alt == 1980:
		zeile.call("👔 Max hat sein Studium geschafft: Er ist jetzt ein junger Unternehmer mit eigener Firma. Sie bringt ihm %s € jeden Monat." % p.punkte(map.CHEF_GEHALT), 17, Color(0.1, 0.4, 0.2))
	if quiz_voll(alt):
		zeile.call("💡 Zusatz-Stern: alle Quizfragen der %der gelöst!" % alt, 17)
	if map._year() < map.END_YEAR:
		v.add_child(HSeparator.new())
		var d: int = dek()
		zeile.call("🎯 Neues Ziel der %der: %s" % [d, ZIELE[d][0]], 20, Color(0.1, 0.4, 0.2))
		zeile.call("   ".join(umweltziele().map(func(z): return "%s %s%s" % [name_von(z[0]), "höchstens " if map.klima.HAUPT.has(z[0]) else "", _wert_text(z[0], z[1])])), 17)
		zeile.call("   ".join(stadtziele().map(func(z): return "%s mindestens %s" % [name_von(z[0]), _wert_text(z[0], z[1])])), 17)
		zeile.call(ZIELE[d][2] + " " + STADT_TIPP, 15, dunkel.lightened(0.15))
	var b := Button.new()
	b.text = "✨ Zum großen Finale!" if finale else "Weiter in die %der" % dek()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(func():
		root.queue_free()
		if finale:
			_finale())
	aussen.add_child(b)
	map._area.add_child(root)
	var mitte := func() -> void:
		if not is_instance_valid(root):
			return
		# so hoch wie der Text, hoechstens so hoch wie der Bildschirm erlaubt
		var frei: float = map.get_viewport().get_visible_rect().size.y - 190.0
		rollen.custom_minimum_size = Vector2(v.get_combined_minimum_size().x + 14.0, minf(v.get_combined_minimum_size().y, frei))
		root.reset_size()
		root.position = ((map.get_viewport().get_visible_rect().size - root.size) / 2.0).max(Vector2(8, 8))
	mitte.call()
	map.get_tree().process_frame.connect(mitte, CONNECT_ONE_SHOT)

func gesamt() -> int:
	return punkte.values().reduce(func(s, p): return s + int(p), 0)

# Feuerwerk und Siegerbild zum Spielende 2040
func _finale() -> void:
	var f: Control = load("res://scripts/Finale.gd").new()
	map._area.add_child(f)
	f.start(map)

# Karte oben in der Uebersicht: drei Balken, ein Klick zeigt, was hilft
func karte(liste: VBoxContainer) -> void:
	var p = map.projekte
	var d: int = dek()
	var kopf := "🎯 Ziel der %der: %s" % [d, ZIELE[d][0]]
	if aktiv:
		kopf += "   ⏳ Verlängerung"
	kopf += "   🏆 heute fertig: %s Punkte" % RanglisteScript.zahl(punkte_jetzt())
	if map._ended:
		kopf = "🏆 2040: Alle Ziele geschafft! Das Spiel ist zu Ende."
	liste.add_child(p._text(kopf, 17, p.GELB))
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 8)
	liste.add_child(reihe)
	var nr := 0
	for z in ziele():
		if nr == umweltziele().size():   # zweite Reihe: die Stadt
			reihe = HBoxContainer.new()
			reihe.add_theme_constant_override("separation", 8)
			liste.add_child(reihe)
		nr += 1
		var gut: bool = geschafft(z)
		var pc := PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.mouse_filter = Control.MOUSE_FILTER_PASS
		pc.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pc.tooltip_text = "Klick: Was hilft dabei?"
		pc.add_theme_stylebox_override("panel", p._kasten(Color(0.2, 0.26, 0.22), 8, p.GRUEN if gut else Color(0.5, 0.45, 0.25), 2))
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_theme_constant_override("separation", 3)
		pc.add_child(v)
		v.add_child(p._text("%s%s: %s" % ["✔ " if gut else "", name_von(z[0]), stand_text(z)], 15))
		v.add_child(p._balken(anteil(z), p.GRUEN if gut else p.GELB, 10.0))
		var warum: String = "" if gut else _leer_grund(z[0])
		var unten: Label = p._text("geschafft" if gut else (warum if warum != "" else "Was hilft? Hier klicken"), 12, Color(0.78, 0.86, 0.76) if warum == "" else p.GELB)
		if warum != "":
			unten.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			unten.custom_minimum_size.x = 170
		v.add_child(unten)
		if not gut:
			var tipp := Button.new()
			tipp.text = "💡 Tipp"
			tipp.focus_mode = Control.FOCUS_NONE
			tipp.mouse_filter = Control.MOUSE_FILTER_STOP
			tipp.custom_minimum_size = Vector2(0, 38)
			tipp.pressed.connect(func(): map.ziel_tipp.oeffne(z))
			v.add_child(tipp)
		pc.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed and not Wischen.gewischt:
				map._ziel_hilfe(z[0]))
		reihe.add_child(pc)

# ---- Uebersicht: alle Werte je Jahrzehnt, je Gruppe zum Aufklappen ----

const GRUPPEN := [
	["🌍 Umwelt", [["co2", "CO2", "t"], ["staub", "Feinstaub", "µg"], ["muell", "Restmüll", "kg"], ["wasser", "Sauberes Wasser", "%"], ["strom", "Sauberer Strom", "%"]]],
	["💶 Geld", [["geld", "Geld auf dem Konto", "€"], ["ein", "Einnahmen im Monat", "€"], ["aus", "Ausgaben im Monat", "€"]]],
	["🏙️ Stadt", [["einwohner", "Einwohner", ""], ["ohne", "Ohne Arbeit", ""], ["zufrieden", "Zufriedenheit", "%"], ["gebaeude", "Max' Gebäude", ""]]],
]
const START_WERTE := {"co2": START_CO2, "staub": 115.0, "muell": 240.0, "wasser": 20.0, "strom": 4.0, "geld": 10000.0, "einwohner": 5000.0}   # Anfang 1980

func werte_jetzt() -> Dictionary:
	var p = map.projekte
	var d := {}
	for k in ["co2", "staub", "muell", "wasser", "strom"]:
		d[k] = stand(k)
	d["geld"] = float(map.dash.player_capital) if map.dash != null else 0.0
	d["ein"] = p.summe(p.einnahmen())
	d["aus"] = p.summe(p.ausgaben())
	d["einwohner"] = float(map.population)
	d["ohne"] = float(map._leute()["ohne"])
	d["zufrieden"] = float(map._zufrieden())
	d["gebaeude"] = float(map.objs.filter(func(o): return o["owner"] == "player" and o["type"] != "leer" and o["id"] != map.MAX_HOME).size())
	return d

func _anfang_von(d: int) -> Dictionary:
	if verlauf.has(str(d)):
		return verlauf[str(d)]
	if d == 1980:
		return START_WERTE
	return anfang if d == dek() else {}   # aeltere Spielstaende kennen nur die Umweltwerte

func uebersicht(liste: VBoxContainer) -> void:
	var p = map.projekte
	liste.add_child(p._text("📈 Jahrzehnte im Überblick", 17, p.GELB))
	var jahrzehnte: Array = range(1980, dek() + 1, 10)
	var jetzt: Dictionary = werte_jetzt()
	for g in GRUPPEN:
		var b := Button.new()
		b.text = "%s %s" % ["⬇" if offen.has(g[0]) else "▶", g[0]]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func():
			if not offen.erase(g[0]):
				offen[g[0]] = true
			p._fuellen.call_deferred())
		liste.add_child(b)
		if not offen.has(g[0]):
			continue
		var tab := GridContainer.new()
		tab.columns = jahrzehnte.size() + 2
		tab.add_theme_constant_override("h_separation", 18)
		liste.add_child(tab)
		tab.add_child(p._text("", 13))
		for d in jahrzehnte:
			tab.add_child(p._text("Anfang %d" % d, 13, Color(0.78, 0.86, 0.76)))
		tab.add_child(p._text("Jetzt", 13, p.GELB))
		for z in g[1]:
			tab.add_child(p._text(z[1], 14))
			for d in jahrzehnte:
				tab.add_child(p._text(_zahl(_anfang_von(d), z), 14))
			tab.add_child(p._text(_zahl(jetzt, z), 14, p.GELB))

func _zahl(werte: Dictionary, z: Array) -> String:
	if not werte.has(z[0]):
		return "–"
	var w: float = float(werte[z[0]])   # gerundet wie in der Leiste: Mengen nach oben, Prozent nach unten
	w = ceilf(w - 0.001) if z[0] in ["co2", "staub", "muell"] else (floorf(w) if z[2] == "%" else roundf(w))
	return ("%s %s" % [map.projekte.punkte(w), z[2]]).strip_edges()

# Hilft dieses Bauwerk bei einem Wert?
func hilft(t: String, k: String) -> bool:
	if k == "einwohner":
		return map.WOHNPLAETZE.has(t)
	if k == "zufrieden":
		return map.WOHNPLAETZE.has(t) or map.BauKatalogScript.FREUDE.has(t)
	if k == "co2":
		return map.NEW_BUILDINGS.has(t) and float(map.NEW_BUILDINGS[t][2]) > 0.0
	return map.klima.BAUWERK[map.klima.ROH.get(k, k)].has(t)

# Erfindungen, die bei einem Wert helfen und schon moeglich sind
func erfindungen(k: String) -> Array:
	if STADT.has(k):
		return []
	var l: Array = ["co2waesche"] if k == "co2" else map.klima.ERFINDUNG[map.klima.ROH.get(k, k)].keys()
	if k == "staub":
		l = map.filt.FILTER.keys().filter(func(f): return f != "co2waesche") + l
	return l.filter(map._prod_ok)
