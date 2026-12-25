extends RefCounted
# Die Stadt waechst (Wunsch des Nutzers): jedes Jahr ein paar Felder neue Strasse und Nebenbahn.
# Gebaeude, Grundstuecke, Wasser und Landschaft bleiben frei. Der Stand steht in map._awards.

const STRASSE_JE_JAHR := 3
const SCHIENE_JE_JAHR := 1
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
		for i in SCHIENE_JE_JAHR:
			_schiene(w, j)
	map._awards["netz_bis"] = jahr
	w._rechne_zufahrten()
	w.queue_redraw()
	w.speichern()

func _frei(w, k: Vector2i) -> bool:
	if w.reserviert.has(k):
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

# Eine Nebenbahn zweigt vom grossen Gleis ab und wird jedes Jahr laenger, ab 2000 mit Oberleitung
func _schiene(w, jahr: int) -> void:
	if w.bahn == null or (jahr >= RING_AB and not map._awards.has("gleis_ast")):
		return   # ab 1990 waechst statt der Nebenbahn der Schienenkreis
	var start: int = w.bahn.spalte + 1
	if not map._awards.has("gleis_ast"):
		var beste_y := 0
		var beste_l := 0
		for y in range(-w.RAND + 3, w.N + w.RAND - 3):
			var l := 0
			while _darf_gleis(w, Vector2i(start + l, y)):
				l += 1
			if l > beste_l:
				beste_l = l
				beste_y = y
		if beste_l < 4:
			return
		map._awards["gleis_ast"] = [beste_y, 0]
	var ast: Array = map._awards["gleis_ast"]
	var k := Vector2i(start + int(ast[1]), int(ast[0]))
	if _darf_gleis(w, k):
		w.male(k, "gleis_strom" if jahr >= 2000 else "gleis")
		ast[1] = int(ast[1]) + 1
	if jahr >= 2000:   # die aelteren Stuecke bekommen den Fahrdraht
		for i in int(ast[1]):
			w.male(Vector2i(start + i, int(ast[0])), "gleis_strom")

# Schienen duerfen Strassen kreuzen (Bahnuebergang), sonst nur freies Land
func _darf_gleis(w, k: Vector2i) -> bool:
	if ARME.any(func(d): return map._tile_belegt(k + d)):   # nie direkt an einem Gebaeude vorbei
		return false
	return _frei(w, k) or (w.strassen.has(k) and not w.ist_parkplatz(k) and w.boden.get(k, "gras") == "gras" and not w.schienen.has(k))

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
	if not w.kachel_gueltig(k) or w.boden.get(k, "gras") != "gras" or w.schienen.has(k) or w.land_index_bei(k) >= 0 or map._tile_belegt(k) or w.zu_nah_am_wasser(k):
		return false
	for seite in [Vector2i(1, 0), Vector2i(-1, 0)]:
		if w.strassen.has(k + seite) and (w.strassen.has(k + seite + Vector2i(0, 1)) or w.strassen.has(k + seite - Vector2i(0, 1))):
			return false
	return true

# ---- Schienenkreis mit Bahnhof (Wunsch des Nutzers 22.12.2026) ----
# Ein Kreis (Rechteck mit schraegen Ecken) zweigt vom grossen Gleis ab. Auf der Aussenseite liegt der Bahnhofsgrund
# fuer den S-Bahnhof: dort laufen zwei Gleise durch, an beiden Enden eine Weiche mit grosser Kurve (2 x 22,5 Grad).
# Ab 1990 jedes Jahr ein paar Felder, ab 2000 mit Fahrdraht; ist der Kreis zu, faehrt ein Zug (RingZug.gd).
const RING_AB := 1990
const RING_JE_JAHR := 5
const RING_GROESSEN := [[12, 16], [10, 16], [12, 15], [10, 15], [8, 15]]
const RING_BAHNHOF := "ring_bahnhof"
const BAHNHOF_G := 5

func ring_fertig() -> bool:
	var r: Dictionary = map._awards.get("ring", {})
	return r.has("weg") and int(r.get("i", 0)) >= (r["weg"] as Array).size()

func _ring(w, jahr: int) -> void:
	if w.bahn == null or jahr < RING_AB:
		return
	if map._awards.has("ring") and map._awards["ring"].has("fehlt") and int(map._awards["ring"]["fehlt"]) < jahr:
		map._awards.erase("ring")   # im Jahr davor kein Platz: noch einmal suchen
	if map._awards.has("ring") and map._awards["ring"].has("weg") and int(map._awards["ring"].get("v", 1)) < 3:
		_ring_neu(w)   # alter Kreis mit 90-Grad-Ecke am Abzweig: neu planen
	if not map._awards.has("ring"):
		var alt: Array = _alte_nebenbahn(w)   # die gerade Nebenbahn von frueher wird zum Kreis umgebaut
		for k in alt:
			w.schienen.erase(k)
		map._awards["ring"] = _ring_planen(w, jahr)
		if map._awards["ring"].has("fehlt"):
			for k in alt:
				w.schienen[k] = 1
		else:
			map._awards.erase("gleis_ast")
		var neu: Dictionary = map._awards["ring"]
		if neu.has("platz") and map._find(RING_BAHNHOF).is_empty():
			map._plot_anlegen(RING_BAHNHOF, "Bahnhofsgrund am Schienenkreis", Vector2i(int(neu["platz"][0]), int(neu["platz"][1])), BAHNHOF_G, BAHNHOF_G)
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
	var r: Dictionary = map._awards.get("ring", {})
	if not r.has("weg"):
		return
	if int(r.get("v", 1)) < 3:   # alter Stand: gleich beim Laden neu planen
		_ring(w, map._year())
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

var _land: Dictionary = {}

# Einmal einen Platz suchen: moeglichst wenige Bahnuebergaenge, moeglichst nah an der Stadt.
# Laengs (Bahnhof an einer Seite in y-Richtung, mit Abzweig zum grossen Gleis) oder quer (Bahnhof in x-Richtung,
# Bild gespiegelt, ohne Abzweig).
func _ring_planen(w, jahr: int) -> Dictionary:
	var belegt: Dictionary = {}   # Kachel -> true (Gebaeude: auch nicht daneben) oder false (leerer Grund der Stadt: nur nicht darauf)
	for o in map.objs:
		var a: Vector2i = o["kachel"]
		var leer: bool = o["type"] == "leer" and o["owner"] == "city"
		for x in int(o["groesse"]):
			for y in map._tiefe(o):
				if not belegt.get(a + Vector2i(x, y), false):
					belegt[a + Vector2i(x, y)] = not leer
	_land = {}   # Kachel -> true (einzelner Baum, darf weg) oder false (Berg, Wald, Dorf ...)
	for i in w.land.size():
		var a: Vector2i = w.land[i][1]
		var g: int = int(w.land[i][2])
		var baum: bool = str(w.land[i][0]) in w.BAUM_IM_WEG and g == 1
		for x in g:
			for y in g:
				if not _land.has(a + Vector2i(x, y)):
					_land[a + Vector2i(x, y)] = baum
	var sp: int = w.bahn.spalte
	var lo: int = -w.RAND + 3
	var hi: int = w.N + w.RAND - 4
	var mitte := Vector2(w.N, w.N) / 2.0
	var beste: Dictionary = {}
	var beste_wert := 1e9
	for quer in [false]:   # quer gaebe einen Kreis ohne Anschluss: Schienen haengen immer am Netz (Wunsch des Nutzers)
		for seite in [1, -1]:
			for gr in RING_GROESSEN:
				var breit: int = gr[0]   # quer zur Bahnhofsseite
				var lang: int = gr[1]    # entlang der Bahnhofsseite
				var lagen: Array = []    # [u1, v1, yb]
				if not quer:
					for abstand in range(0, 12, 2):   # gerades Verbindungsstueck zum grossen Gleis
						var u1: int = sp + 2 + abstand if seite == 1 else sp - 1 - breit - abstand
						for v1 in range(lo, hi - lang + 1, 2):
							lagen.append([u1, v1, abstand])
				else:
					for u1 in range(lo + 4, hi - breit - 3, 2):
						for v1 in range(lo, hi - lang + 1, 2):
							if v1 - 3 <= sp + 1 and v1 + lang + 3 >= sp - 1:
								continue   # nicht ueber das grosse Gleis
							lagen.append([u1, v1, 0])
				for l in lagen:
					var u1: int = l[0]
					var v1: int = l[1]
					var u2: int = u1 + breit - 1
					if u1 - 1 < lo or u2 + 1 > hi:
						continue
					var abzweige: Array = range(v1 + 6, v1 + lang - 3, 2) if not quer else [-1]
					for vb in abzweige:   # Abzweig irgendwo an der Innenseite
						var plan: Dictionary = _ring_weg(u1, u2, v1, v1 + lang - 1, seite, quer, sp, vb)
						var wert: float = _ring_wert(w, plan, belegt)
						if wert < 0.0:
							continue
						var m := Vector2(float(u1 + u2) / 2.0, float(v1) + lang / 2.0)
						if quer:
							m = Vector2(m.y, m.x)
						wert += m.distance_to(mitte) * 0.1 + float(l[2]) * 2.0 + (8.0 if quer else 0.0)
						if wert < beste_wert:
							beste_wert = wert
							beste = plan
						break
	if beste.is_empty():
		return {"fehlt": jahr}
	beste["i"] = 0
	beste["v"] = 3
	return beste

# Ein angefangener Kreis alter Art wird weggeraeumt und neu geplant, solange niemand den Bahnhofsgrund gekauft hat
func _ring_neu(w) -> void:
	var r: Dictionary = map._awards["ring"]
	var grund: Dictionary = map._find(RING_BAHNHOF)
	if not grund.is_empty() and (grund["owner"] != "city" or grund["type"] != "leer"):
		r["v"] = 3   # schon gekauft oder bebaut: so lassen (ohne Rueckweiche: der grosse Zug faehrt dann nicht hinein)
		return
	for i in mini(int(r.get("i", 0)), (r["weg"] as Array).size()):
		var k := Vector2i(int(r["weg"][i][0]), int(r["weg"][i][1]))
		w.schienen.erase(k)
		w.schraeg["gleis"].erase(k)
	w.reserviert.clear()
	w.gleis_trenn.clear()
	if not grund.is_empty():
		map._obj_entferne(grund)
	if w.get("ring_zug") != null and is_instance_valid(w.ring_zug):
		w.ring_zug.queue_free()
		w.ring_zug = null
	w.ring_pfad = {}
	map._awards.erase("ring")

# Die Felder in Bau-Reihenfolge: [x, y, Partner-x, Partner-y, Achse] (Achse 0 = laengs x, 1 = laengs y, -1 = Ecke/Weiche).
# Gerechnet wird im Rahmen u (quer zur Bahnhofsseite) und v (entlang); quer = true tauscht u und v.
func _ring_weg(u1: int, u2: int, v1: int, v2: int, seite: int, quer: bool, sp: int, vb: int) -> Dictionary:
	var feld := func(u: int, v: int) -> Vector2i:
		return Vector2i(v, u) if quer else Vector2i(u, v)
	var ua: int = u1 if seite == 1 else u2   # Innenseite (beim grossen Gleis)
	var us: int = u2 if seite == 1 else u1   # Aussenseite mit dem Bahnhof
	var ys: int = (v1 + v2) / 2 - 2           # erste Reihe des Bahnhofs
	var start: int = vb if vb >= 0 else (v1 + v2) / 2
	var weg: Array = []
	var schleife: Array = []
	var letzt: Array = [feld.call(sp, start + 1) if not quer else feld.call(ua, start + 1)]   # in einer Liste: die Funktion unten aendert ihn
	var dazu := func(k: Vector2i, gerade: bool, im_kreis: bool) -> void:
		var vor: Vector2i = letzt[0]
		var achse: int = -1
		if gerade:
			achse = 0 if k.y == vor.y else 1
		weg.append([k.x, k.y, vor.x, vor.y, achse])
		if im_kreis:
			schleife.append([k.x, k.y])
		letzt[0] = k
	if not quer:
		# Abzweig vom grossen Gleis: gerade hinueber, das letzte Stueck geht schraeg auf den Kreis.
		# Keine 90-Grad-Ecke, die zeichnete eine Haarnadel (Wunsch des Nutzers 22.12.2026)
		var uv: int = sp + seite
		while uv != ua:
			dazu.call(feld.call(uv, start + 1), uv != ua - seite and uv != sp + seite, false)
			uv += seite
	var v := start
	while v >= v1 + 1:                               # Innenseite hinauf
		dazu.call(feld.call(ua, v), v != start and v != v1 + 1, true)
		v -= 1
	var u := ua + seite
	while u != us:                                   # schraeg in die Ecke, dann entlang
		dazu.call(feld.call(u, v1), u != ua + seite, true)
		u += seite
	# Im Bahnhofsbild steht auf einem Gleis schon ein gemalter Zug: der fahrende Zug nimmt das andere
	# (bei seite == -1 liegt der Kreis selbst unter dem gemalten Zug, dann faehrt er ueber die Weiche aufs zweite Gleis)
	var ueber_weiche: bool = seite == -1
	v = v1 + 1
	while v <= v2 - 1:                               # Aussenseite mit dem Bahnhof
		var im_bahnhof: bool = v > ys - 3 and v < ys + 7
		dazu.call(feld.call(us, v), (v < ys - 3 or v > ys + 7) and v != v1 + 1, not (ueber_weiche and im_bahnhof))
		if ueber_weiche and v == ys - 2:
			for yy in range(ys - 1, ys + 6):
				var t: Vector2i = feld.call(us + seite, yy)
				schleife.append([t.x, t.y])
		v += 1
	u = us - seite
	while u != ua:                                   # zurueck
		dazu.call(feld.call(u, v2), u != us - seite, true)
		u -= seite
	v = v2 - 1
	while v > start:                                 # Innenseite bis zum Anfang
		dazu.call(feld.call(ua, v), v != v2 - 1, true)
		v -= 1
	# zweites Gleis am Bahnhof: Weiche mit grosser Kurve hinein, gerade durch, wieder zusammen
	letzt[0] = feld.call(us, ys - 3)
	for yy in range(ys - 1, ys + 6):
		dazu.call(feld.call(us + seite, yy), false, false)
	var ende: Vector2i = feld.call(us, ys + 7)
	var vor: Vector2i = feld.call(us + seite, ys + 5)
	weg.append([ende.x, ende.y, vor.x, vor.y, -1])
	# zweite Weiche (Wunsch des Nutzers): eine Weiche gilt nur in einer Fahrtrichtung. Der Zug kommt ueber die erste hinein
	# und ueber diese zweite, weiter oben an der Innenseite, wieder aufs grosse Gleis, in derselben Fahrtrichtung.
	var rueck: Array = []
	var rueck_von: Array = []
	if not quer:
		var rb: int = start - 3
		var von: Vector2i = feld.call(ua, rb + 1)
		rueck_von = [von.x, von.y]
		letzt[0] = von
		var uv2: int = ua - seite
		var vor_b: int = weg.size()
		while uv2 != sp:
			dazu.call(feld.call(uv2, rb), uv2 != ua - seite and uv2 != sp + seite, false)
			var kb: Vector2i = feld.call(uv2, rb)
			rueck.append([kb.x, kb.y])
			uv2 -= seite
	var ku: int = us - 1 if seite == 1 else us - 2
	var platz: Vector2i = feld.call(ku, ys)
	var halt: Vector2i = feld.call(us + seite if ueber_weiche else us, ys + 2)
	var trenn: Array = []   # Abzweig und Kreis liegen nebeneinander, verbinden sich aber nicht
	if not quer:
		var ta: Vector2i = feld.call(ua - seite, start + 1)
		var tb: Vector2i = feld.call(ua, start + 1)
		var tc: Vector2i = feld.call(ua - seite, start - 3)
		var td: Vector2i = feld.call(ua, start - 3)
		trenn = [[ta.x, ta.y, tb.x, tb.y], [tc.x, tc.y, td.x, td.y]]
	return {"rueck": rueck, "rueck_von": rueck_von, "trenn": trenn, "weg": weg, "schleife": schleife, "platz": [platz.x, platz.y], "halt": schleife.find([halt.x, halt.y]), "quer": quer}

func _ring_wert(w, plan: Dictionary, belegt: Dictionary) -> float:
	var weg: Array = plan["weg"]
	var meine: Dictionary = {}
	for s in weg:
		meine[Vector2i(int(s[0]), int(s[1]))] = true
	var kreuzungen := 0
	var bh = w.bahn
	var bahnhof_feld := Rect2i(bh.bahnhof, Vector2i(4, 4))
	for s in weg:
		var k := Vector2i(int(s[0]), int(s[1]))
		if not w.kachel_gueltig(k) or bahnhof_feld.has_point(k) or k.x == bh.spalte:
			return -1.0
		if not String(w.boden.get(k, "gras")) in ["gras", "feld"] or w.schienen.has(k) or w.wege.has(k) or w.radwege.has(k) or belegt.has(k):
			return -1.0
		if not _land.get(k, true):
			return -1.0
		for d in ARME:
			if belegt.get(k + d, false) or (w.schienen.has(k + d) and not meine.has(k + d)):
				return -1.0
		if w.strassen.has(k):
			var achse: int = int(s[4])
			if achse < 0:
				return -1.0
			var ax := Vector2i(1, 0) if achse == 0 else Vector2i(0, 1)
			if w.strassen.has(k + ax) or w.strassen.has(k - ax):   # Strasse muss quer laufen
				return -1.0
			kreuzungen += 1
	var p := Vector2i(int(plan["platz"][0]), int(plan["platz"][1]))
	for x in BAHNHOF_G:
		for y in BAHNHOF_G:
			var t := p + Vector2i(x, y)
			if not w.kachel_gueltig(t) or belegt.has(t) or w.strassen.has(t) or w.wege.has(t) or (w.schienen.has(t) and not meine.has(t)):
				return -1.0
			if not String(w.boden.get(t, "gras")) in ["gras", "feld"] or not _land.get(t, true):
				return -1.0
	return float(kreuzungen) * 10.0
