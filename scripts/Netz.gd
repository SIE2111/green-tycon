extends RefCounted
# Die Stadt waechst (Wunsch des Nutzers): jedes Jahr ein paar Felder neue Strasse, ab 2000 eine Autobahn.
# Gebaeude, Grundstuecke, Wasser und Landschaft bleiben frei. Der Stand steht in map._awards.

const STRASSE_JE_JAHR := 3
const AUTOBAHN_AB := 2000
const AUTOBAHN_JE_JAHR := 4
const ARME := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var map   # BuildingMap

func _init(karte = null) -> void:
	map = karte

# Holt alle Jahre bis heute nach
func wachsen() -> void:
	var w = map._welt
	if w == null or map._plan_mode:
		return
	var bis: int = int(map._awards.get("netz_bis", 1980))
	var jahr: int = map._year()
	_autobahn(w, jahr)
	_ring(w, jahr)
	if jahr <= bis:
		return
	for j in range(bis + 1, jahr + 1):
		for i in STRASSE_JE_JAHR:
			_strasse(w)
	map._awards["netz_bis"] = jahr
	w._rechne_zufahrten()
	w.queue_redraw()
	w.speichern()

func _frei(w, k: Vector2i) -> bool:
	if w.reserviert.has(k) or w.orte_zu.has(k) or w.am_bergfuss(k):
		return false
	var rand: int = mini(mini(k.x + w.RAND, w.N + w.RAND - 1 - k.x), mini(k.y + w.RAND, w.N + w.RAND - 1 - k.y))
	return rand >= 2 and w.boden.get(k, "gras") == "gras" and not w.strassen.has(k) and not w.schienen.has(k) \
		and not w.wege.has(k) and not w.radwege.has(k) and w.land_index_bei(k) < 0 and not map._tile_belegt(k)

# Erst Sackgassen weiterfuehren, sonst von einer geraden Strasse abzweigen; nie zwei Strassen nebeneinander
func _strasse(w) -> void:
	var enden: Array = []
	var aeste: Array = []
	for k in w.strassen.keys():
		if w.boden.get(k, "gras") == "wasser" or w.ist_parkplatz(k):
			continue
		var nachbarn: Array = ARME.filter(func(d): return w.strassen.has(k + d))
		if nachbarn.size() == 1:
			enden.append([k, -(nachbarn[0] as Vector2i)])
		elif nachbarn.size() == 2 and (nachbarn[0] as Vector2i) == -(nachbarn[1] as Vector2i) and posmod(k.x + k.y, 7) == 0:
			var quer := Vector2i(absi(nachbarn[0].y), absi(nachbarn[0].x))
			aeste.append([k, quer])
			aeste.append([k, -quer])
	for liste in [enden, aeste]:
		liste.sort_custom(func(a, b): return posmod(a[0].x * 37 + a[0].y * 91, 997) < posmod(b[0].x * 37 + b[0].y * 91, 997))
		for e in liste:
			var d: Vector2i = e[1]
			var neu: Vector2i = e[0] + d
			var seite := Vector2i(absi(d.y), absi(d.x))
			if not w.zu_nah_am_wasser(neu) and _frei(w, neu) and not w.strassen.has(neu + seite) and not w.strassen.has(neu - seite):
				w.strassen[neu] = true
				return

# Ab 2000 eine Autobahn von Rand zu Rand, laengs zum Fluss, jedes Jahr ein paar Felder
func _autobahn(w, jahr: int) -> void:
	var bis: int = int(map._awards.get("autobahn_bis", AUTOBAHN_AB - 1))
	if jahr <= bis:
		return
	if not map._awards.has("autobahn"):
		var beste: Array = []
		for x in range(-w.RAND + 2, w.N + w.RAND - 2):
			var lauf: Array = []
			for y in range(-w.RAND, w.N + w.RAND):
				if _darf_autobahn(w, Vector2i(x, y)):
					lauf.append(y)
					if beste.is_empty() or lauf.size() > int(beste[2]):
						beste = [x, lauf[0], lauf.size()]
				else:
					lauf.clear()
		if beste.is_empty() or int(beste[2]) < 8:
			return
		map._awards["autobahn"] = [beste[0], beste[1], beste[2], 0]
	var a: Array = map._awards["autobahn"]
	var mehr: int = mini((jahr - bis) * AUTOBAHN_JE_JAHR, int(a[2]) - int(a[3]))
	for i in mehr:
		var k := Vector2i(int(a[0]), int(a[1]) + int(a[3]))
		if _darf_autobahn(w, k):   # inzwischen Bebautes bleibt stehen
			w.male(k, "autobahn")
		a[3] = int(a[3]) + 1
	map._awards["autobahn_bis"] = jahr
	if mehr > 0:
		w._rechne_zufahrten()
		w.queue_redraw()
		w.speichern()

# Freies Land oder eine querende Strasse; nie neben einer laengs laufenden
func _darf_autobahn(w, k: Vector2i) -> bool:
	if not w.kachel_gueltig(k) or w.boden.get(k, "gras") != "gras" or w.schienen.has(k) or w.orte_zu.has(k) or w.land_index_bei(k) >= 0 or map._tile_belegt(k) or w.zu_nah_am_wasser(k):
		return false
	for seite in [Vector2i(1, 0), Vector2i(-1, 0)]:
		if w.strassen.has(k + seite) and (w.strassen.has(k + seite + Vector2i(0, 1)) or w.strassen.has(k + seite - Vector2i(0, 1))):
			return false
	return true

# ---- Schienenkreis mit Bahnhof (Wunsch des Nutzers 22.12.2026) ----
# Ein Kreis (Rechteck mit schraegen Ecken) zweigt vom grossen Gleis ab. Auf der Aussenseite liegt der Bahnhofsgrund
# fuer den S-Bahnhof: dort laufen zwei Gleise durch, an beiden Enden eine Weiche mit grosser Kurve (2 x 22,5 Grad).
# Ab 1990 jedes Jahr ein paar Felder, ab 2000 mit Fahrdraht; ist der Kreis zu, faehrt ein Zug (RingZug.gd).
# Seit 27.12.2026 baut die Stadt keine Weichen mehr (Wunsch des Nutzers): Ein Gleis laeuft rund um das ganze Spielfeld
# (Aussenring.gd). Der alte Kreis bleibt nur in Staenden, in denen sein Bahnhofsgrund schon gekauft ist.
const RING_AB := 1990
const RING_JE_JAHR := 5
const RING_BAHNHOF := "ring_bahnhof"
const BAHNHOF_G := 5

func ring_fertig() -> bool:
	var r: Dictionary = map._awards.get("ring", {})
	return r.has("weg") and int(r.get("i", 0)) >= (r["weg"] as Array).size()

func _ring(w, jahr: int) -> void:
	if w.bahn == null or jahr < RING_AB:
		return
	_altes_weg(w)
	if not map._awards.has("ring"):
		return
	var r: Dictionary = map._awards["ring"]
	if not r.has("weg"):
		return
	ring_auffrischen(w)
	var weg: Array = r["weg"]
	var bis: int = int(r.get("bis", RING_AB - 1))
	var geaendert := false
	if jahr > bis:
		var mehr: int = (jahr - bis) * RING_JE_JAHR
		var faellen := false
		while mehr > 0 and int(r["i"]) < weg.size():
			var s: Array = weg[int(r["i"])]
			var k := Vector2i(int(s[0]), int(s[1]))
			var v := Vector2i(int(s[2]), int(s[3]))
			if w._baum_bei(k):
				w.land.remove_at(w.land_index_bei(k))
				faellen = true
			w.male(k, "gleis_strom" if jahr >= 2000 else "gleis")
			if (k - v).x != 0 and (k - v).y != 0:
				w.schraeg_verbinden("gleis", v, k)
			r["i"] = int(r["i"]) + 1
			mehr -= 1
		if faellen:
			w.baue_landschaft()
		r["bis"] = jahr
		geaendert = true
	if _ring_strom(w, r):
		geaendert = true
	if geaendert:
		w.queue_redraw()
		w._schienen_bild.queue_redraw()
	ring_auffrischen(w)

# Auch gleich nach dem Laden: Platz freihalten, Bahnhofsbild gespiegelt (querer Kreis), Zug faehrt
func ring_auffrischen(w) -> void:
	_altes_weg(w)
	var r: Dictionary = map._awards.get("ring", {})
	if not r.has("weg"):
		return
	if bool(r.get("quer", false)):
		w.spiegeln[RING_BAHNHOF] = true
	for t in r.get("trenn", []):
		w.gleis_trenn[Vector2i(int(t[0]), int(t[1]))] = Vector2i(int(t[2]), int(t[3]))
		w.gleis_trenn[Vector2i(int(t[2]), int(t[3]))] = Vector2i(int(t[0]), int(t[1]))
	_ring_strom(w, r)
	_ring_anschluss(w, r)
	if w.reserviert.is_empty():
		for s in r["weg"]:
			w.reserviert[Vector2i(int(s[0]), int(s[1]))] = true
	if w.ring_zug != null and is_instance_valid(w.ring_zug):
		w.ring_zug.elektrisch = map._year() >= 2000
	ring_zug(w)

# Die zwei Weichen zwischen grossem Gleis und Kreis: ein langer, weicher Bogen, der an beiden Enden in Fahrtrichtung
# einlaeuft (Wunsch des Nutzers 25.12.2026; vorher stiess das Gleis ohne Weiche im rechten Winkel an).
# Das Gleis (Schienen.gd) und der Zug (Bahn.gd) nehmen dieselbe Linie. Gilt auch fuer Kreise aus alten Staenden.
const WEICHE_LANG := 5.0

func _weiche(von: Vector2, bis: Vector2) -> Array:
	var h := Vector2(0, (bis.y - von.y) / 2.0)
	var l: Array = []
	for i in 17:
		l.append(von.bezier_interpolate(von + h, bis - h, bis, i / 16.0))
	return l

func _ring_anschluss(w, r: Dictionary) -> void:
	w.gleis_boegen = []
	w.gleis_ohne = {}
	if w.bahn == null or (r["weg"] as Array).is_empty() or (r["schleife"] as Array).is_empty() or bool(r.get("quer", false)):
		return
	var sp: int = w.bahn.spalte
	var xh: float = w.bahn.bahnhof.x + w.bahn.GLEIS
	var s0: Array = r["weg"][0]
	var anfang: Array = r["schleife"][0]
	if int(s0[2]) != sp:
		return
	var nah: bool = absi(int(anfang[0]) - sp) == 2   # genau ein Feld dazwischen
	var teile: Array = [[Vector2i(int(s0[0]), int(s0[1])), 1, Vector2(int(anfang[0]), int(anfang[1]))]]
	if not (r.get("rueck", []) as Array).is_empty():
		var letzt: Array = (r["rueck"] as Array).back()
		teile.append([Vector2i(int(letzt[0]), int(letzt[1])), -1, Vector2(int(r["rueck_von"][0]), int(r["rueck_von"][1]))])
	for p in teile:
		var k: Vector2i = p[0]
		var richt: int = p[1]
		var ring_p: Vector2 = (p[2] as Vector2) + Vector2(0.5, 0.5)
		if nah:
			w.gleis_ohne[k] = true
			if w.schienen.has(k):
				var haupt := Vector2(xh, ring_p.y + richt * WEICHE_LANG)
				w.gleis_boegen.append({"punkte": _weiche(haupt, ring_p) if richt > 0 else _weiche(ring_p, haupt), "strom": int(w.schienen[k]) == 2})
		else:   # weiter weg: gerades Stueck, nur das letzte Feld laeuft schraeg ein
			if not w.gleis_trenn.has(k):
				w.gleis_trenn[k] = Vector2i(sp, k.y)
			if w.schienen.has(k):
				w.schraeg_verbinden("gleis", k, Vector2i(sp, k.y + richt))
	if w._schienen_bild != null:
		w._schienen_bild.queue_redraw()

func _ring_strom(w, r: Dictionary) -> bool:
	if map._year() < 2000 or bool(r.get("strom", false)):
		return false
	r["strom"] = true
	for i in mini(int(r["i"]), (r["weg"] as Array).size()):
		w.male(Vector2i(int(r["weg"][i][0]), int(r["weg"][i][1])), "gleis_strom")
	return true

func _alte_nebenbahn(w) -> Array:
	var l: Array = []
	if not map._awards.has("gleis_ast") or w.bahn == null:
		return l
	var ast: Array = map._awards["gleis_ast"]
	for i in int(ast[1]):
		var k := Vector2i(w.bahn.spalte + 1 + i, int(ast[0]))
		if w.schienen.has(k):
			l.append(k)
	return l

# Der Zug faehrt, sobald der Kreis geschlossen ist
func ring_zug(w) -> void:
	if not ring_fertig() or (w.get("ring_zug") != null and is_instance_valid(w.ring_zug)):
		return
	var r: Dictionary = map._awards["ring"]
	var punkte: Array = []
	for t in r["schleife"]:
		punkte.append(Vector2(int(t[0]), int(t[1])) + Vector2(0.5, 0.5))
	var z = load("res://scripts/RingZug.gd").new()
	z.welt = w
	z.weg = punkte
	z.halt_bei = int(r["halt"])
	z.elektrisch = map._year() >= 2000
	z.bahnhof = Rect2(Vector2(int(r["platz"][0]), int(r["platz"][1])), Vector2(BAHNHOF_G, BAHNHOF_G))
	z.bahnhof_id = RING_BAHNHOF
	w.add_child(z)
	w.ring_zug = z
	# Weg vom Hauptgleis in den Kreis: der grosse Zug biegt ab und mal ab (Bahn.gd)
	var kreis := {}
	for t in r["schleife"]:
		kreis[Vector2i(int(t[0]), int(t[1]))] = true
	var abz: Array = []
	for s in r["weg"]:
		var k := Vector2i(int(s[0]), int(s[1]))
		if kreis.has(k):
			break
		abz.append(Vector2(k) + Vector2(0.5, 0.5))
	var rueck: Array = []
	for s in r.get("rueck", []):
		rueck.append(Vector2(int(s[0]), int(s[1])) + Vector2(0.5, 0.5))
	var ri := -1
	var sl: Array = r["schleife"]
	if r.has("rueck_von") and not (r["rueck_von"] as Array).is_empty():
		for i in sl.size():
			if int(sl[i][0]) == int(r["rueck_von"][0]) and int(sl[i][1]) == int(r["rueck_von"][1]):
				ri = i
				break
	var richt := 0
	if sl.size() > 1:
		richt = signi(int(sl[1][1]) - int(sl[0][1]))
	var ein: float = float(r["weg"][0][1]) + 1.5   # dort verlaesst der Zug das grosse Gleis, dort kommt er zurueck
	var aus: float = (rueck.back() as Vector2).y - 1.0 if not rueck.is_empty() else 0.0
	if w.gleis_boegen.size() == 2:
		abz = (w.gleis_boegen[0]["punkte"] as Array).duplicate()
		rueck = (w.gleis_boegen[1]["punkte"] as Array).duplicate()
		ein = (abz[0] as Vector2).y
		aus = (rueck.back() as Vector2).y
	w.ring_pfad = {}
	if not rueck.is_empty() and ri >= 0 and richt != 0:   # ohne zweite Weiche faehrt der grosse Zug nicht hinein
		w.ring_pfad = {"abz": abz, "schleife": punkte, "halt": int(r["halt"]), "row": ein, "bahnhof": z.bahnhof, "id": RING_BAHNHOF, "elektrisch": z.elektrisch, "rueck": rueck, "rueck_y": aus, "rueck_i": ri, "richtung": richt}

# Die alte Nebenbahn mit Weiche und ein alter Kreis verschwinden, solange niemand den Bahnhofsgrund gekauft hat
func _altes_weg(w) -> void:
	var neu := false
	if map._awards.has("gleis_ast"):
		for k in _alte_nebenbahn(w):
			w.schienen.erase(k)
		map._awards.erase("gleis_ast")
		neu = true
	var r: Dictionary = map._awards.get("ring", {})
	if not r.is_empty() and int(r.get("v", 1)) < 4:
		_ring_weg(w)
		neu = true
	if neu:
		w._schienen_bild.queue_redraw()
		w.queue_redraw()
		w.speichern()

func _ring_weg(w) -> void:
	var r: Dictionary = map._awards["ring"]
	if not r.has("weg"):
		map._awards.erase("ring")
		return
	var grund: Dictionary = map._find(RING_BAHNHOF)
	if not grund.is_empty() and (grund["owner"] != "city" or grund["type"] != "leer"):
		r["v"] = 4   # schon gekauft oder bebaut: so lassen
		return
	for i in mini(int(r.get("i", 0)), (r["weg"] as Array).size()):
		var k := Vector2i(int(r["weg"][i][0]), int(r["weg"][i][1]))
		w.schienen.erase(k)
		w.schraeg["gleis"].erase(k)
	w.reserviert.clear()
	w.gleis_trenn.clear()
	w.gleis_boegen = []
	w.gleis_ohne = {}
	if not grund.is_empty():
		map._obj_entferne(grund)
	if w.get("ring_zug") != null and is_instance_valid(w.ring_zug):
		w.ring_zug.queue_free()
		w.ring_zug = null
	w.ring_pfad = {}
	map._awards.erase("ring")
