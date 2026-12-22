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
	var rand: int = mini(mini(k.x + w.RAND, w.N + w.RAND - 1 - k.x), mini(k.y + w.RAND, w.N + w.RAND - 1 - k.y))
	return rand >= 2 and w.boden.get(k, "gras") == "gras" and not w.strassen.has(k) and not w.schienen.has(k) \
		and not w.wege.has(k) and not w.radwege.has(k) and w.land_index_bei(k) < 0 and not map._tile_belegt(k)

# Erst Sackgassen weiterfuehren, sonst von einer geraden Strasse abzweigen; nie zwei Strassen nebeneinander
func _strasse(w) -> void:
	var enden: Array = []
	var aeste: Array = []
	for k in w.strassen.keys():
		if w.boden.get(k, "gras") == "wasser":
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
			if _frei(w, neu) and not w.strassen.has(neu + seite) and not w.strassen.has(neu - seite):
				w.strassen[neu] = true
				return

# Eine Nebenbahn zweigt vom grossen Gleis ab und wird jedes Jahr laenger, ab 2000 mit Oberleitung
func _schiene(w, jahr: int) -> void:
	if w.bahn == null:
		return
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
	return _frei(w, k) or (w.strassen.has(k) and w.boden.get(k, "gras") == "gras" and not w.schienen.has(k))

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

# Freies Land oder eine querende Strasse; nie neben einer laengs laufenden (sonst wird es ein Parkplatz)
func _darf_autobahn(w, k: Vector2i) -> bool:
	if not w.kachel_gueltig(k) or w.boden.get(k, "gras") != "gras" or w.schienen.has(k) or w.land_index_bei(k) >= 0 or map._tile_belegt(k):
		return false
	for seite in [Vector2i(1, 0), Vector2i(-1, 0)]:
		if w.strassen.has(k + seite) and (w.strassen.has(k + seite + Vector2i(0, 1)) or w.strassen.has(k + seite - Vector2i(0, 1))):
			return false
	return true
