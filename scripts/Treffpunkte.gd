extends Node2D
# Kindergarten, Schule, Bank, Supermarkt, Feuerwehr, Rettung, Krankenhaus, Arzt und Polizei (Wunsch des Nutzers 27.12.2026): Sie stehen von Anfang an in der Stadt,
# gehoeren ihr und sind zu kaufen und zu modernisieren wie das Saegewerk. Davor stehen Leute auf dem Gehsteig:
# Kinder von 8 bis 13 Uhr (jede Stunde andere), Kunden von 8 bis 18 Uhr.
# Die Uhrzeit gibt es nur hier: Ein Spieltag dauert 8 Sekunden, darin koennte niemand herumstehen.

const Teilnehmer := preload("res://scripts/VerkehrTeil.gd")
const HAEUSER := ["altschule", "kindergarten", "feuerwehr", "krankenhaus", "schule", "supermarkt", "bankhaus", "polizei", "arzt", "rettung"]   # sucht in dieser Reihe seinen Platz, die grossen eher zuerst
const PLAETZE := ["friedhof"] + HAEUSER   # der Friedhof zuerst: nah am Dom, gehoert immer der Stadt (Wunsch des Nutzers 27.12.2026)
const AM_DOM := Vector2(4, 3)
const IMMER := ["feuerwehr", "rettung", "polizei", "krankenhaus"]   # Tag und Nacht im Einsatz
# Alle nah am Zentrum (Wunsch des Nutzers): Diese drei bekommen den Platz eines Altbaus, der nur Schmuck war
const STATT := {"altschule": "altbau_5", "kindergarten": "altbau_6", "feuerwehr": "altbau_1"}
const MITTE := Vector2(3, 9)          # Innenstadt: moeglichst nah dabei
const STUNDE := 10.0                  # so viele Sekunden dauert eine Stunde am Tag
const NACHTSTUNDE := 2.0              # von 18 bis 8 Uhr geht es schneller
const KINDER := {8: 6, 9: 4, 10: 6, 11: 4, 12: 5, 13: 6}   # Schulweg, Pause, Heimweg: da sind es mehr
const KUNDEN := {8: 2, 9: 3, 10: 4, 11: 3, 12: 4, 13: 2, 14: 3, 15: 3, 16: 4, 17: 4}
const LEUTE := ["mensch_einkauf", "mensch_opa", "mensch_buero", "mensch_studentin", "mensch_kinderwagen"]
const SCHULKINDER := ["mensch_schulkind", "mensch_maedchen", "mensch_junge"]
const KITAKINDER := ["mensch_kitakind_1", "mensch_kitakind_2"]
const SCHULEN := ["altschule", "schule", "kindergarten", "niedrigschule"]
const RAND_AB := 0.17                 # so weit vor dem Grundstueck: am Gehsteig

var map                               # BuildingMap
var uhr := 7.8
var _leute: Array = []                # {t, id, s, ziel, warten, geht, alpha}
var _orte: Dictionary = {}            # id -> {k, g, tief, von, bis, tuer, art}
var _takt := 0.0
var _gesucht := false

func _init(karte = null) -> void:
	map = karte
	y_sort_enabled = true

# ---- Platz in der Stadt ----
# Neue Stadt: gleich beim Aufbau, bevor die Grundstuecke zum Kaufen verteilt werden
func setzen() -> void:
	for id in PLAETZE:
		var o: Dictionary = map._find(id)
		if not o.is_empty() and not map._welt.objekt_pos.has(id):
			var k: Vector2i = _platz(o)
			if k.x < -90:
				map.objs.erase(o)
			else:
				_angebote_weg(k, int(o["groesse"]))
				_hinstellen(o, k)
	map._welt.baue_landschaft()
	map._welt.speichern()

# Nach "Stadt neu wuerfeln": alle zehn suchen sich noch einmal ihren Platz
func neu_setzen() -> void:
	var da: Array = PLAETZE.map(func(id): return map._find(id)).filter(func(o): return not o.is_empty())
	for o in da:
		map._welt.objekt_pos.erase(o["id"])
		o["kachel"] = Vector2i(-90, -90)
	for o in da:
		var k: Vector2i = _platz(o)
		if k.x < -90:
			continue
		_angebote_weg(k, int(o["groesse"]))
		_hinstellen(o, k)
		o["rect"] = map._welt.flaeche_rect(k, int(o["groesse"]), int(o["groesse"]))
		map._place_bau_img(o)
	map._welt.baue_landschaft()
	map._welt.speichern()

# Der Platz des Altbaus, sonst der naechste freie
func _platz(o: Dictionary) -> Vector2i:
	if STATT.has(o["id"]):
		var alt: Dictionary = map._find(STATT[o["id"]])
		if not alt.is_empty() and alt["type"] == "denkmal":
			var k: Vector2i = map._welt.objekt_pos.get(alt["id"], alt["kachel"])
			_weg(alt)
			map._welt.objekt_pos.erase(alt["id"])
			return k
		var fest: Vector2i = map.StadtGenerator.FEST[STATT[o["id"]]]
		if not map.objs.any(func(x): return Rect2i(_ort(x), Vector2i(int(x["groesse"]), map._tiefe(x))).intersects(Rect2i(fest, Vector2i(3, 3)))) and map._welt.flaeche_frei(fest, 3):
			return fest
	return _suche(int(o["groesse"]), AM_DOM if o["id"] == "friedhof" else MITTE)

func _weg(o: Dictionary) -> void:
	if map._buttons.has(o["id"]):
		map._obj_entferne(o)
	else:   # die Stadt wird gerade erst aufgebaut
		map.objs.erase(o)
		map._welt.entfernt.append(o["id"])

func _ort(o: Dictionary) -> Vector2i:   # beim Aufbau stehen die Plaetze erst in objekt_pos, danach gilt kachel
	return o["kachel"] if map._buttons.has(o["id"]) else map._welt.objekt_pos.get(o["id"], o["kachel"])

func _weicht(o: Dictionary) -> bool:   # leere Angebote der Stadt machen Platz
	return map._stadt_angebot(o) or o["owner"] == "city" and o["type"] == "leer" and o["id"] in ["bauplatz_sued", "bauplatz_nord", "bauplatz_fluss", "plot_old_quarry"]

# Aelterer Spielstand: erst wenn Bahn und Kohlelager stehen, damit nichts uebereinander liegt
var fehlen: Array = []
func nachholen() -> void:
	if _gesucht or fehlen.is_empty():
		return
	_gesucht = true
	fehlen.sort_custom(func(a, b): return PLAETZE.find(a["id"]) < PLAETZE.find(b["id"]))
	for o in fehlen:
		var k: Vector2i = _platz(o)
		if k.x < -90:
			continue
		_angebote_weg(k, int(o["groesse"]))
		_hinstellen(o, k)
		o["kachel"] = k
		o["rect"] = map._welt.flaeche_rect(k, int(o["groesse"]), int(o["groesse"]))
		map.objs.append(o)
		map._objekt_ui(o)
		map._place_bau_img(o)
	fehlen = []
	map._welt.baue_landschaft()
	map._welt.speichern()
	map._refresh_all()
	map._layout()

func _hinstellen(o: Dictionary, k: Vector2i) -> void:
	var g: int = int(o["groesse"])
	map._welt.objekt_pos[o["id"]] = k
	map._welt.objekt_groesse[o["id"]] = g
	o["kachel"] = k
	var feld := Rect2i(k, Vector2i(g, g))
	for i in range(map._welt.land.size() - 1, -1, -1):
		if not map._welt.land_fest(i) and feld.intersects(Rect2i(map._welt.land[i][1], Vector2i.ONE * int(map._welt.land[i][2]))):
			map._welt.land.remove_at(i)

func _angebote_weg(k: Vector2i, g: int) -> void:
	for x in map.objs.duplicate():
		if _weicht(x) and Rect2i(k, Vector2i(g, g)).intersects(Rect2i(_ort(x), Vector2i(int(x["groesse"]), map._tiefe(x)))):
			_weg(x)

# Der naechste freie Platz an der Innenstadt, bei dem eine der beiden vorderen Seiten an der Strasse liegt
func _suche(g: int, mitte: Vector2 = MITTE) -> Vector2i:
	var w = map._welt
	var zu: Dictionary = {}
	for o in map.objs:
		if _weicht(o) or o["id"] == "gewerbegrund_1" and not map._buttons.has(o["id"]):   # das Saegewerk zieht gleich in den Wald
			continue
		var a: Vector2i = _ort(o)
		for x in int(o["groesse"]):
			for y in map._tiefe(o):
				zu[a + Vector2i(x, y)] = true
	for i in w.land.size():
		if w.land_fest(i) or str(w.land[i][0]) == "brunnen" or str(w.land[i][0]).begins_with("box_"):
			for x in int(w.land[i][2]):
				for y in int(w.land[i][2]):
					zu[(w.land[i][1] as Vector2i) + Vector2i(x, y)] = true
	for t in w.boden:   # der Brunnenplatz bleibt frei
		if w.boden[t] == "platz":
			zu[t] = true
	for t in w.wege.keys() + w.radwege.keys() + w.zufahrten.keys():
		zu[t] = true
	var bester := Vector2i(-99, -99)
	var note := INF
	for x in range(-24, 34):
		for y in range(-16, 36):
			var k := Vector2i(x, y)
			var weit: float = (Vector2(k) + Vector2.ONE * g / 2.0).distance_to(mitte)
			if weit >= note:
				continue
			var vorne := 0
			for i in g:
				vorne += int(w.strassen.has(k + Vector2i(i, g))) + int(w.strassen.has(k + Vector2i(g, i)))
			if vorne < 2 or not w.flaeche_frei(k, g):
				continue
			if range(g * g).any(func(i): return zu.has(k + Vector2i(i % g, i / g))):
				continue
			if range(g).any(func(i): return zu.has(k + Vector2i(i, g)) or zu.has(k + Vector2i(g, i))):
				weit += 8.0   # direkt davor steht etwas: nur, wenn sonst nichts frei ist
				if weit >= note:
					continue
			note = weit
			bester = k
	return bester

# ---- Moderne Gebaeude ab 2000 und ab 2020 (Wunsch des Nutzers 27.12.2026): am Anfang stehen Haeuser der 1960er ----
const NEUBAU := {2000: 3.0, 2020: 5.0}      # Preis: so oft der Kaufpreis von 1980
const WERT_MAL := {"": 1.0, "2000": 3.0, "2020": 5.0}   # Einnahmen, Wartung und Modernisieren wachsen mit
const CO2_NEU := {"": 0.0, "2000": 6.0, "2020": 10.0}   # t weniger als das Haus der 1960er (Spielwert)

func wert_mal(o: Dictionary) -> float:
	return float(WERT_MAL.get(String(o.get("look", "")), 1.0)) if o["type"] in HAEUSER else 1.0

func co2_neubau(o: Dictionary) -> float:
	return float(CO2_NEU.get(String(o.get("look", "")), 0.0)) if o["type"] in HAEUSER else 0.0

# Welches moderne Gebaeude gibt es gerade, das noch nicht steht? 0 = keines
func _neu_jahr(o: Dictionary) -> int:
	if not o["type"] in HAEUSER:
		return 0
	var j: int = 2020 if map._year() >= 2020 else 2000 if map._year() >= 2000 else 0
	return j if j > int(String(o.get("look", ""))) else 0

func neu_preis(o: Dictionary) -> float:
	return float(map.NEW_BUILDINGS[o["type"]][1]) * float(NEUBAU.get(_neu_jahr(o), 3.0))

func co2_dazu(o: Dictionary) -> float:
	return float(CO2_NEU.get(String(o.get("modern", "")).trim_prefix("neu_"), 0.0)) - co2_neubau(o)

func aktionen(o: Dictionary) -> void:
	var j: int = _neu_jahr(o)
	if j == 0 or o["owner"] != "player" or map._bau_voll():
		return
	var spart: int = int(float(CO2_NEU[str(j)]) - co2_neubau(o))
	map._info.text += "\n\n✨ Neu: ein modernes Gebäude, gut gedämmt und mit Solardach. Es spart %d t CO2 und bringt mehr Geld im Monat." % spart
	map._add_action("✨ Modernes Gebäude bauen, dauert %s" % map._tage_text(map._umbau_tage(o, "neu_%d" % j)), neu_preis(o), func(): map._umbau_start("neu_%d" % j, neu_preis(o)))

func neu_fertig(o: Dictionary) -> String:
	var spart: float = co2_dazu(o)
	o["look"] = String(o["modern"]).trim_prefix("neu_")
	map._cut_co2(spart)
	map._place_bau_img(o)
	return "%s ist jetzt ein modernes Gebäude! CO2 -%d t." % [map.NEW_BUILDINGS[o["type"]][0], int(spart)]

# K.I. sagt es 2000 und 2020 je einmal
func ki_hinweis() -> bool:
	var j: int = 2020 if map._year() >= 2020 else 2000 if map._year() >= 2000 else 0
	if j == 0 or map._ki_gesagt.has("neubau_%d" % j) or map._find("schule").is_empty():
		return false
	map._ki_gesagt["neubau_%d" % j] = true
	map._ki.zeige("🏫 Schule, Krankenhaus, Feuerwehr, Supermarkt und die anderen gibt es jetzt als moderne Gebäude: gut gedämmt und mit Solardach. Gehört dir eines, tippe es an und wähle „Modernes Gebäude bauen“. Sonst kauf es zuerst.")
	return true

# ---- Uhrzeit ----
func offen(id_typ: String) -> bool:
	return uhr >= 8.0 and uhr < (13.5 if id_typ in SCHULEN else 18.0)

func text(o: Dictionary) -> String:
	var typ: String = o["type"]
	if not (typ in HAEUSER or typ in SCHULEN):
		return ""
	if typ in IMMER:
		return "\n🕙 Tag und Nacht im Einsatz."
	var zeit: String = "🕙 %d Uhr" % int(uhr)
	if typ in SCHULEN:
		return "\n" + zeit + (": Die Kinder sind da." if offen(typ) else ": Die Kinder sind zu Hause. Sie kommen um 8 Uhr.")
	return "\n" + zeit + (": offen bis 18 Uhr." if offen(typ) else ": geschlossen. Ab 8 Uhr ist wieder offen.")

func _soll(art: String) -> int:
	if not offen(art):
		return 0
	var n: int = int((KINDER if art in SCHULEN else KUNDEN).get(int(uhr), 0))
	if art in ["feuerwehr", "rettung", "polizei"]:   # nur ein, zwei Leute mit einem Anliegen
		return mini(2, n - 1)
	return maxi(2, n - 1) if art in ["kindergarten", "bankhaus", "arzt"] else n

# ---- Leute vor dem Haus ----
# Die beiden vorderen Seiten sind eine Linie: s = 0 links unten, g an der vorderen Ecke, g + tief rechts oben
func _punkt(o: Dictionary, s: float) -> Vector2:
	var g: float = o["g"]
	var k := Vector2(o["k"])
	if s <= g:
		return k + Vector2(s, float(o["tief"]) + RAND_AB)
	return k + Vector2(g + RAND_AB, float(o["tief"]) - (s - g))

func _feld(o: Dictionary, i: int) -> Vector2i:   # Kachel vor dem i-ten Stueck der Linie
	var g: int = o["g"]
	return o["k"] + (Vector2i(i, int(o["tief"])) if i < g else Vector2i(g, int(o["tief"]) - 1 - (i - g)))

func _orte_suchen() -> void:
	var w = map._welt
	var neu: Dictionary = {}
	for x in map.objs:
		var typ: String = x["type"]
		if not (typ in HAEUSER or typ in SCHULEN) or not map._angebunden(String(x["id"])):
			continue
		var o := {"k": x["kachel"], "g": int(x["groesse"]), "tief": map._tiefe(x), "art": typ}
		var n: int = int(o["g"]) + int(o["tief"])
		var frei: Array = range(n).map(func(i):
			var f: Vector2i = _feld(o, i)
			return map._obj_bei(f).is_empty() and w.boden.get(f, "gras") != "wasser" and not w.schienen.has(f) and w.land_index_bei(f) < 0)
		var mitte := -1   # Eingang: das Strassenfeld, das der Mitte einer Seite am naechsten liegt
		var weit := 99.0
		for i in n:
			var f: Vector2i = _feld(o, i)
			var quer: float = absf(i + 0.5 - int(o["g"]) / 2.0) if i < int(o["g"]) else absf(i + 0.5 - int(o["g"]) - int(o["tief"]) / 2.0)
			if frei[i] and (w.strassen.has(f) or w.wege.has(f) or w.zufahrten.has(f)) and quer < weit:
				weit = quer
				mitte = i
		if mitte < 0:
			continue
		var von := mitte
		var bis := mitte
		while von > 0 and frei[von - 1]:
			von -= 1
		while bis < n - 1 and frei[bis + 1]:
			bis += 1
		o["tuer"] = mitte + 0.5
		o["von"] = von + 0.2
		o["bis"] = bis + 0.8
		neu[x["id"]] = o
	for l in _leute.duplicate():
		if not neu.has(l["id"]) or neu[l["id"]]["k"] != _orte[l["id"]]["k"]:   # verschoben oder abgerissen
			l["t"].queue_free()
			_leute.erase(l)
	_orte = neu

func _stelle(o: Dictionary) -> float:
	var s: float = randf_range(maxf(o["von"], o["tuer"] - 2.0), minf(o["bis"], o["tuer"] + 2.0))
	return s

func _dazu(id: String, art: String, gleich: bool) -> void:
	var t = Teilnehmer.new()
	var kind: bool = art in SCHULEN
	var schon: Array = _leute.filter(func(l): return l["id"] == id and not l["geht"])
	if kind and art == "kindergarten" and schon.is_empty():   # eine Erwachsene ist immer dabei
		t.figur("mensch_kinderwagen")
	elif kind:
		t.figur((KITAKINDER if art == "kindergarten" else SCHULKINDER).pick_random())
	else:
		var da: Array = schon.map(func(l): return l["wer"])
		var wahl: Array = LEUTE.filter(func(f): return not f in da)
		t.figur(wahl.pick_random() if not wahl.is_empty() else LEUTE.pick_random())
	add_child(t)
	var o: Dictionary = _orte[id]
	var l := {"t": t, "id": id, "s": _stelle(o) if gleich else float(o["tuer"]), "ziel": 0.0, "warten": 0.0, "geht": false, "alpha": 1.0 if gleich else 0.0, "wer": t.figur_id}
	l["ziel"] = _stelle(o)
	_leute.append(l)

func _process(delta: float) -> void:
	if map == null or map._welt == null:
		return
	uhr = fposmod(uhr + delta / (STUNDE if uhr >= 8.0 and uhr < 18.0 else NACHTSTUNDE), 24.0)
	_takt -= delta
	if _takt <= 0.0:
		_takt = 1.0
		_orte_suchen()
		for id in _orte:
			var da: Array = _leute.filter(func(l): return l["id"] == id and not l["geht"])
			var soll: int = _soll(_orte[id]["art"])
			if da.size() < soll:   # einer nach dem anderen kommt an
				_dazu(id, _orte[id]["art"], false)
			elif da.size() > soll:
				var l: Dictionary = da.pick_random()
				l["geht"] = true
				l["ziel"] = float(_orte[id]["tuer"])
				l["warten"] = 0.0
	for l in _leute.duplicate():
		_schritt(l, delta)

func _schritt(l: Dictionary, delta: float) -> void:
	var t = l["t"]
	var o: Dictionary = _orte[l["id"]]
	var weg: float = l["ziel"] - l["s"]
	if l["warten"] > 0.0:
		l["warten"] -= delta
	elif absf(weg) < 0.03:
		if l["geht"]:   # an der Tuer: hinein
			l["alpha"] -= delta * 1.5
			if l["alpha"] <= 0.0:
				_leute.erase(l)
				t.queue_free()
				return
		else:
			l["ziel"] = _stelle(o)
			l["warten"] = randf_range(2.0, 7.0)
	else:
		l["s"] += signf(weg) * minf(absf(weg), t.tempo * delta)
		t.schritt += delta
		var vor: float = signf(weg)
		t.richtung = Vector2(vor, 0) if l["s"] < float(o["g"]) else Vector2(0, -vor)
	if not l["geht"]:
		l["alpha"] = minf(1.0, l["alpha"] + delta * 1.5)
	t.modulate.a = l["alpha"]
	var w = map._welt
	var kachel: Vector2 = _punkt(o, l["s"])
	var ort: Vector2 = w.iso(kachel)
	var sortier: float = w.verkehr._vor_haeusern(kachel, ort.x, ort.y)
	t.position = Vector2(ort.x, sortier)
	t.hoehe = ort.y - sortier
	t.queue_redraw()
