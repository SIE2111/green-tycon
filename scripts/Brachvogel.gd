extends RefCounted
# Brachvogels Gegenspiel ab 2000: seine alte Fabrik qualmt jaehrlich mehr, zwei neue Werke kommen dazu,
# und Buergermeister Lindner bringt ihn 2005 dazu, seine Werke teilweise zu filtern (nie ganz sauber).
# Werke ab 2000 kosten mindestens eine halbe Million. Die Demonstranten (BuildingMap._demo_werke) ziehen vor alle ungefilterten.

const AB := 2000
const WACHSTUM := 0.05          # so viel mehr CO2 stoesst die Alte Fabrik jedes Jahr aus ...
const WACHS_MAX := 1.6          # ... bis zu diesem Vielfachen
const LINDNER_JAHR := 2005
const LINDNER_MINUS := 0.4      # so viel weniger CO2 durch Lindners Filter-Initiative
const PREIS_BODEN := 500000.0   # ab 2000 kostet ein Werk mindestens so viel (vorher 1 Mio., Nutzer: zu teuer)
const BILLIG_AB := 2030          # Kohle will niemand mehr: die letzten alten Werke werden billiger (27.12.2026, mit der Simulation abgestimmt)
const BILLIG := 0.5
const PREIS_DECKE := 800000.0   # ... und hoechstens so viel, damit Max es sich leisten kann
const PREIS_IDS := ["fabrik", "giesserei", "zementwerk", "glashuette", "kraftwerk", "gewerbe", "grosskraftwerk", "chemiewerk"]
const FILTER_IDS := ["giesserei", "zementwerk", "glashuette", "kraftwerk", "gewerbe", "grosskraftwerk", "chemiewerk"]   # die Alte Fabrik nimmt keinen Filter
const NEUE := [
	{"id": "grosskraftwerk", "name": "Großkraftwerk Brachvogel", "emission": 90.0, "preis": 750000.0, "hint": "Brachvogels neues Kohle-Großkraftwerk. Es macht viel Strom und noch mehr CO2. Kohle ist der klimaschädlichste Brennstoff."},
	{"id": "chemiewerk", "name": "Chemiewerk Brachvogel", "emission": 70.0, "preis": 600000.0, "hint": "Brachvogels Chemiewerk. Es verbraucht viel Energie, und aus den Schornsteinen kommen Abgase."},
]

var map                      # BuildingMap
var neu_da: bool = false
var lindner: bool = false
var teilfilter: Array = []   # Werke mit Lindners Filtern
var ort: Dictionary = {}     # id -> [x, y]
var stand: Dictionary = {}   # id -> gespeicherter Zustand der neuen Werke
var preis0: Dictionary = {}  # id -> Preis zu Spielbeginn
var _preis_jahr: int = 0
var _letztes_jahr: int = 0
var _versuch_jahr: int = 0   # kein Platz: erst naechstes Jahr wieder suchen (die Suche ist teuer)

var geteilt: bool = false   # vor 2000: die drei Werke stossen zusammen so viel aus wie vorher die Alte Fabrik allein

# Die zwei Werke stehen und rauchen von Beginn an (Wunsch des Nutzers 1.1.2027), aber auf kleiner Flamme: die Summe mit
# der Alten Fabrik bleibt gleich. Bis 2000 nicht zu kaufen und ohne Filter, dann faehrt Brachvogel alle voll hoch.
func vor_start(id: String) -> bool:
	return not neu_da and ist_neu(id)

# Eines der zwei neuen Werke?
func ist_neu(id: String) -> bool:
	return NEUE.any(func(n): return n["id"] == id)

# Solange das Werk ihm gehoert, ist Max dafuer in der Alten Fabrik richtig; hinein kann er erst, wenn er es gekauft hat
func bei_brachvogel(id: String) -> bool:
	return ist_neu(id) and String(map._find(id).get("owner", "")) == "korf"

# In allen seinen Werken sagt Brachvogel Nein zu Max' Filtern. Erst wenn die Demonstranten so laut werden, dass der
# Buergermeister Druck macht (2005), nehmen die angeschlossenen Werke welche (Wunsch des Nutzers 2.1.2027)
func sperrt_filter(id: String) -> bool:
	return bei_brachvogel(id) and not lindner

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	var st: Dictionary = {}
	for n in NEUE:
		var o: Dictionary = map._find(n["id"])
		if not o.is_empty():
			st[n["id"]] = {"owner": o["owner"], "type": o["type"], "level": o["level"], "emission": o["emission"], "forsale": o["forsale"]}
	return {"neu": neu_da, "lindner": lindner, "teil": teilfilter, "geteilt": geteilt, "ort": ort, "stand": st, "letztes": _letztes_jahr}

func laden(d: Dictionary) -> void:
	neu_da = bool(d.get("neu", false))
	lindner = bool(d.get("lindner", false))
	geteilt = bool(d.get("geteilt", false))
	teilfilter = d.get("teil", [])
	ort = d.get("ort", {})
	stand = d.get("stand", {})
	_letztes_jahr = int(d.get("letztes", 0))

func gefiltert(id: String) -> bool:
	return id in teilfilter

# ---- Takt (alle 0.25 s): neue Werke anlegen, Preise nachziehen, Lindner ----
func tick() -> void:
	var j: int = map._year()
	var fehlt: Array = NEUE.filter(func(n): return map._find(n["id"]).is_empty())
	if not fehlt.is_empty() and j != _versuch_jahr:
		for n in fehlt:
			if not _anlegen(n):
				_versuch_jahr = j
	if j < AB and not neu_da and not geteilt:
		_teilen()
	if j >= AB and not neu_da and NEUE.all(func(n): return not map._find(n["id"]).is_empty()):
		neu_da = true
		for n in NEUE:
			_anwerfen(n)
		geteilt = false
		if map._ki != null:
			map._ki.wichtig("🏭 Max, Brachvogel fährt sein Kohle-Großkraftwerk, das Chemiewerk und die Alte Fabrik voll hoch! Das CO2 steigt wieder. Und seine Alte Fabrik qualmt jedes Jahr mehr. Die Bürger sind wütend und gehen vor den Werken demonstrieren.", "📍 Werk ansehen", func(): map._ansehen("grosskraftwerk"))
	if j >= LINDNER_JAHR and not lindner:
		_lindner()
	if j != _preis_jahr:
		_preis_jahr = j
		_preise(j)

func _preise(j: int) -> void:
	for o in map.objs:
		var id: String = String(o["id"])
		if not (id in PREIS_IDS) or String(o["owner"]) == "player" or float(o.get("price", 0.0)) <= 0.0 and not preis0.has(id):
			continue
		if not preis0.has(id):
			preis0[id] = float(o["price"])
		var f: float = float(map.DEKADE_PREIS[clampi((j / 10) * 10, 1980, 2030)])
		var p: float = float(preis0[id]) * f
		if j >= AB and id != "glashuette":   # klein und von Frau Kristall: bleibt bezahlbar
			p = clampf(p, PREIS_BODEN, PREIS_DECKE)
		for n in NEUE:
			if id == n["id"]:
				p = float(n["preis"])   # fester Preis, auch wenn ein alter Spielstand noch den alten hat
		if j >= BILLIG_AB:
			p = roundf(p * BILLIG / 1000.0) * 1000.0
		if id == "fabrik" and map.buerger.aktiv():   # pleite: billig zu haben
			p = map.buerger.FABRIK_PREIS
		o["price"] = p

# ---- einmal im Jahr (aus _next_year) ----
func jahr() -> void:
	var j: int = map._year()
	if j < AB or j == _letztes_jahr:
		return
	_letztes_jahr = j
	if j == BILLIG_AB and map._ki != null and map.objs.any(func(o): return String(o["id"]) in PREIS_IDS and String(o["owner"]) != "player"):
		map._ki.zeige("🏭 Max, Kohle will niemand mehr! Die letzten alten Werke kosten nur noch die Hälfte. Kaufe sie und baue sie um, dann sinkt das CO2 auf null.")
	if map.buerger.aktiv():   # keine Auftraege mehr: die Fabrik qualmt nicht noch mehr
		return
	var o: Dictionary = map._find("fabrik")
	if o.is_empty() or String(o["owner"]) == "player" or String(o["type"]) != "industrie":
		return
	var start: float = float(map.start_emission.get("fabrik", 130.0))
	var neu: float = minf(float(o["emission"]) * (1.0 + WACHSTUM), start * WACHS_MAX)
	var plus: float = neu - float(o["emission"])
	if plus <= 0.0:
		return
	o["emission"] = neu
	map._cut_co2(-plus)
	if map._ki != null and j % 5 == 0:
		map._ki.zeige("🏭 Max, Brachvogels Alte Fabrik stößt immer mehr CO2 aus: jetzt %d t. Sie hat keinen Filter. Nur wenn du sie kaufst und sauber umbaust, hört das auf." % int(neu))

func _lindner() -> void:
	lindner = true
	var n: int = 0
	for id in FILTER_IDS:
		var o: Dictionary = map._find(id)
		if o.is_empty() or String(o["owner"]) != "korf" or float(o["emission"]) <= 0.0:
			continue
		var weg: float = float(o["emission"]) * LINDNER_MINUS
		o["emission"] = float(o["emission"]) - weg
		map._cut_co2(weg)
		teilfilter.append(id)
		n += 1
	if n > 0 and map._ki != null:
		map._ki.zeige("📜 Max, Bürgermeister Lindner hat Brachvogel unter Druck gesetzt: Er baut jetzt in %d seiner Werke Filter ein. Das senkt ihr CO2 um etwa 40 %%, ganz sauber werden sie damit nicht. Die Alte Fabrik macht er nicht sauber, vor ihr demonstrieren die Bürger weiter. Im Großkraftwerk und im Chemiewerk nimmt er jetzt auch deine Filter, gegen den Feinstaub." % n)
	map._refresh_all()

# ---- Platz suchen und das Werk anlegen ----
func _passt(k: Vector2i) -> bool:
	var w = map._welt
	if not w.flaeche_frei(k, 4):
		return false
	for x in 4:
		for y in 4:
			var t := k + Vector2i(x, y)
			if not w.kachel_gueltig(t) or not map._obj_bei(t).is_empty():
				return false
			var li: int = w.land_index_bei(t)
			if li >= 0 and (w.land_fest(li) or str(w.land[li][0]).begins_with("box_")):
				return false
	return true

func _suche(nahe: Vector2) -> Array:
	var w = map._welt
	var alle: Array = []
	for x in range(-w.RAND, w.N + w.RAND - 4):
		for y in range(-w.RAND, w.N + w.RAND - 4):
			alle.append(Vector2i(x, y))
	alle.sort_custom(func(a, b): return Vector2(a).distance_squared_to(nahe) < Vector2(b).distance_squared_to(nahe))
	for k in alle:
		if _passt(k):
			return [k.x, k.y]
	return []

# Anteil je Werk vor 2000: so viel von der vollen Menge, dass alle drei zusammen die alte Fabrik ergeben
func _klein(n: Dictionary) -> float:
	var voll: float = float(map.start_emission.get("fabrik", 130.0))
	return roundf(float(n["emission"]) * voll / NEUE.reduce(func(s, x): return s + float(x["emission"]), voll))

func _teilen() -> void:
	var f: Dictionary = map._find("fabrik")
	if f.is_empty() or NEUE.any(func(n): return map._find(n["id"]).is_empty()):
		return
	geteilt = true
	for n in NEUE:
		var o: Dictionary = map._find(n["id"])
		o["emission"] = _klein(n)
		o["hint"] = n["hint"]
		f["emission"] = float(f["emission"]) - _klein(n)   # das CO2 der Stadt bleibt gleich
		map._place_bau_img(o)
	map._refresh_all()

func _anwerfen(n: Dictionary) -> void:
	var o: Dictionary = map._find(n["id"])
	if o.is_empty() or String(o["owner"]) != "korf" or String(o["type"]) != "industrie":
		return
	var plus: float = float(n["emission"]) - float(o["emission"])
	if geteilt:   # die Alte Fabrik laeuft auch wieder voll
		var f: Dictionary = map._find("fabrik")
		if not f.is_empty():
			f["emission"] = float(f["emission"]) + _klein(n)
			plus += _klein(n)
	o["emission"] = n["emission"]
	o["forsale"] = true
	o["hint"] = n["hint"]
	map._cut_co2(-plus)
	map._place_bau_img(o)
	map._refresh_all()

func _anlegen(n: Dictionary) -> bool:
	var id: String = n["id"]
	if ort.get(id, []).size() != 2:
		var nahe := Vector2(map._find("kraftwerk").get("kachel", Vector2i(19, 2)))
		ort[id] = _suche(nahe + Vector2(6, 6) * (1.0 if id == "chemiewerk" else -1.0))
	if ort[id].size() != 2:
		return false
	var w = map._welt
	if w.objekt_pos.has(id):   # im Planen verschoben: dort steht es (sonst Bild am alten Platz, Klickflaeche am neuen)
		var p: Vector2i = w.objekt_pos[id]
		ort[id] = [p.x, p.y]
	var k := Vector2i(int(ort[id][0]), int(ort[id][1]))
	var f := Rect2i(k, Vector2i(4, 4))
	for i in range(w.land.size() - 1, -1, -1):   # Baeume weichen dem Werk
		if f.intersects(Rect2i(w.land[i][1], Vector2i.ONE * int(w.land[i][2]))) and not w.land_fest(i):
			w.land_loesche(i)
	var o := {"id": id, "name": n["name"], "kachel": k, "groesse": 4, "rect": Rect2(), "owner": "korf", "type": "industrie", "level": 1, "emission": n["emission"] if neu_da else _klein(n) if geteilt else 0.0, "price": n["preis"], "forsale": neu_da, "hint": n["hint"]}
	if stand.has(id):   # geladener Spielstand
		var s: Dictionary = stand[id]
		o["owner"] = s["owner"]
		o["type"] = s["type"]
		o["level"] = s["level"]
		o["emission"] = s["emission"]
		o["forsale"] = s["forsale"]
	map.objs.append(o)
	map.start_emission[id] = float(n["emission"])
	map._objekt_ui(o)
	map._place_bau_img(o)
	map._strassen_zu_gebaeuden()
	map._refresh_all()
	map._layout()
	return true
