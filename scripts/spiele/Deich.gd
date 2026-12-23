extends "res://scripts/spiele/KartenSpiel.gd"
# "Schafe am Deich" (Wunsch des Nutzers 23.12.2026): Wanderschaeferei am echten Fluss. Die Deichwiese hat fuenf
# Abschnitte. Max schickt die Herde 8-mal weiter: dorthin, wo das Gras hoch genug ist und kein Kiebitz bruetet.
# Regen laesst das Gras schneller wachsen. Fakten in docs/klimawissen.md.

const ABSCHNITTE := 5
const ZUEGE := 8
const HOCH_MAX := 4

var bach: Dictionary = {}    # Flusskacheln (ab kachel gezaehlt)
var gras: Dictionary = {}    # Wiesenkacheln
var hoehe: Array = []        # Grashoehe je Abschnitt
var herde := -1              # Abschnitt, in dem die Schafe stehen
var nest := -1
var regen := false
var zuege := 0

func _init() -> void:
	breit = 8
	tief = ABSCHNITTE * 2

func _suche(zu: Dictionary, draussen: bool) -> bool:
	var mitte_stadt := Vector2(welt.N - breit, welt.N - tief) / 2.0
	var best := 1e9
	var wahl_k = null
	for x in range(-welt.RAND + 4, welt.N + welt.RAND - breit - 4):
		for y in range(-welt.RAND + 4, welt.N + welt.RAND - tief - 4):
			var k := Vector2i(x, y)
			var d: float = Vector2(k).distance_to(mitte_stadt)
			if d < best and _passt(k, zu) and (not draussen or aussen(welt, k, breit, tief)):
				best = d
				wahl_k = k
	if wahl_k == null:
		return false
	kachel = wahl_k
	_boden(zu)
	return true

# Jeder Abschnitt braucht Wiese, und am Feld muss Wasser liegen
func _passt(k: Vector2i, zu: Dictionary) -> bool:
	var nass := 0
	for a in ABSCHNITTE:
		var n := 0
		for y in [a * 2, a * 2 + 1]:
			for x in breit:
				var t := k + Vector2i(x, y)
				var art: String = welt.boden.get(t, "gras")
				if welt.strassen.has(t) or welt.schienen.has(t):
					return false
				if art == "wasser":
					nass += 1
				elif art != "sand" and not zu.has(t) and welt.flaeche_frei(t, 1):
					n += 1
		if n < 4:
			return false
	return nass >= tief and nass <= breit * tief / 2

func _boden(zu: Dictionary) -> void:
	bach = {}
	gras = {}
	for x in breit:
		for y in tief:
			var t := kachel + Vector2i(x, y)
			if welt.boden.get(t, "gras") == "wasser":
				bach[Vector2i(x, y)] = true
			elif welt.boden.get(t, "gras") != "sand" and not zu.has(t) and welt.flaeche_frei(t, 1):
				gras[Vector2i(x, y)] = true

func felder() -> Dictionary:
	var f := {}
	for o in gras:
		f[o] = kachel + o
	return f

func kacheln() -> Array:
	return gras.keys().map(func(o): return kachel + o)

func klein() -> bool:
	return false

func start() -> void:
	hoehe = []
	for a in ABSCHNITTE:
		hoehe.append(randi_range(1, 3))
	hoehe[randi() % ABSCHNITTE] = 4
	herde = -1
	zuege = 0
	_neue_runde()
	sag("Tipp auf den Abschnitt, auf den die Schafe zuerst sollen. Gras ab Höhe 2 macht sie satt.")

func _neue_runde() -> void:
	regen = randf() < 0.4
	var frei: Array = range(ABSCHNITTE).filter(func(a): return a != herde)
	nest = frei[randi() % frei.size()] if randf() < 0.75 else -1

func _wetter() -> String:
	return "🌧 Regen: Gras wächst um 2." if regen else "🌼 Sonne: Gras wächst um 1."

func _moeglich(a: int) -> bool:
	return a != herde and a != nest and int(hoehe[a]) >= 2

func tippe(k: Vector2i) -> void:
	var a: int = k.y / 2
	if zuege >= ZUEGE:
		return
	if a == herde:
		sag("Da stehen die Schafe schon.")
		return
	if a == nest:
		falsch("Halt! Dort brütet ein Kiebitz im Gras. Die Herde würde das Nest zertreten.")
		return
	if int(hoehe[a]) < 2:
		falsch("Abschnitt %d ist fast kahl. Kahler Deich reißt bei Hochwasser leichter auf." % (a + 1))
		return
	herde = a
	for i in ABSCHNITTE:
		hoehe[i] = maxi(0, int(hoehe[i]) - 2) if i == a else mini(HOCH_MAX, int(hoehe[i]) + (2 if regen else 1))
	zuege += 1
	if zuege >= ZUEGE:
		sag("🌾 Geschafft, der Deich ist dicht bewachsen!")
		geschafft()
		return
	_neue_runde()
	sag("Gut gefressen! Wohin als Nächstes?")

func aktionen() -> Array:
	if spiel and zuege < ZUEGE and range(ABSCHNITTE).all(func(a): return not _moeglich(a)):
		return [["Eine Woche warten", func():
			for i in ABSCHNITTE:
				hoehe[i] = mini(HOCH_MAX, int(hoehe[i]) + (2 if regen else 1))
			_neue_runde()
			sag("Das Gras ist gewachsen. Wohin jetzt?"), true]]
	return []

# Der Satz in der Leiste: Zug, Wetter, Grashoehe je Abschnitt
func kopf() -> String:
	var l: Array = []
	for a in ABSCHNITTE:
		l.append("%d: Höhe %d%s" % [a + 1, int(hoehe[a]), " (Nest)" if a == nest else (" (Schafe)" if a == herde else "")])
	return "Zug %d von %d · %s\n%s" % [mini(zuege + 1, ZUEGE), ZUEGE, _wetter(), "  ·  ".join(l)]

func speichern() -> Dictionary:
	return {"k": [kachel.x, kachel.y], "g": gras.keys().map(func(o): return [o.x, o.y]), "b": bach.keys().map(func(o): return [o.x, o.y])}

func laden(d: Dictionary) -> void:
	super(d)
	gras = {}
	for o in d["g"]:
		gras[Vector2i(int(o[0]), int(o[1]))] = true
	bach = {}
	for o in d["b"]:
		bach[Vector2i(int(o[0]), int(o[1]))] = true
	hoehe = [2, 2, 2, 2, 2]
	herde = 2

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var dinge: Array = []
	for o in gras:
		var a: int = o.y / 2
		var h: int = int(hoehe[a])
		var p := Vector2(o)
		if spiel:
			var farbe: Color = [Color(0.72, 0.62, 0.36), Color(0.66, 0.68, 0.32), Color(0.5, 0.68, 0.28), Color(0.36, 0.62, 0.22), Color(0.24, 0.52, 0.18)][h]
			draw_colored_polygon(raute(p, p + Vector2.ONE), Color(farbe, 0.85))
			var rng := RandomNumberGenerator.new()
			rng.seed = hash(o)
			for i in h * 4:   # je hoeher, desto mehr und laengere Halme
				var q: Vector2 = punkt(p + Vector2(rng.randf_range(0.12, 0.88), rng.randf_range(0.12, 0.88)))
				draw_line(q, q + Vector2(rng.randf_range(-3, 3), -4.0 - h * 2.0), Color(0.16, 0.4, 0.1), 2.0)
			if a == nest and not gras.has(o + Vector2i.LEFT):
				dinge.append([punkt(p + Vector2(0.6, 0.6)).y, _nest.bind(punkt(p + Vector2(0.6, 0.6)))])
	if spiel:
		for a in range(1, ABSCHNITTE):
			var x: Array = gras.keys().filter(func(o): return o.y == a * 2).map(func(o): return o.x)
			if not x.is_empty():
				draw_line(punkt(Vector2(x.min(), a * 2)), punkt(Vector2(x.max() + 1, a * 2)), Color(1.0, 0.86, 0.3, 0.9), 3.0)
	for y in tief:
		var w: Array = _wall(y)
		if not w.is_empty():
			dinge.append([punkt(Vector2(w[0], y + 0.5)).y - 20.0, _deich.bind(float(w[0]), y, float(w[1]))])
	if herde >= 0:
		var plaetze: Array = gras.keys().filter(func(o): return o.y / 2 == herde or not spiel)
		plaetze.sort_custom(func(a, b): return hash(a) < hash(b))
		for i in mini(8, plaetze.size()):
			var q: Vector2 = punkt(Vector2(plaetze[i]) + Vector2(0.5, 0.6))
			dinge.append([q.y, ding.bind(["schaf", "schaf_grast", "schaf_grast", "lamm"][i % 4], q + Vector2(0, 8), 24.0 if i % 4 == 3 else 34.0, i % 2 == 1)])
	dinge.sort_custom(func(a, b): return a[0] < b[0])
	for d in dinge:
		d[1].call()

# Wo liegt in Reihe y die Uferkante der Wiese? [x in Kacheln, Richtung zum Wasser]
func _wall(y: int) -> Array:
	var wasser: Array = range(breit).filter(func(x): return bach.has(Vector2i(x, y)))
	var wiese_x: Array = range(breit).filter(func(x): return gras.has(Vector2i(x, y)))
	if wasser.is_empty() or wiese_x.is_empty():
		return []
	var davor: Array = wiese_x.filter(func(x): return x < wasser.min())
	if not davor.is_empty():
		return [davor.max() + 1, 1]
	var dahinter: Array = wiese_x.filter(func(x): return x > wasser.max())
	return [] if dahinter.is_empty() else [dahinter.min(), -1]

# Ein Stueck Deich: flache Boeschung zur Wiese, steile zum Wasser, oben die Krone
func _deich(x: float, y: int, r: float) -> void:
	var hoch := Vector2(0, -22)
	var innen_a: Vector2 = punkt(Vector2(x - r * 0.45, y))
	var innen_b: Vector2 = punkt(Vector2(x - r * 0.45, y + 1))
	var aussen_a: Vector2 = punkt(Vector2(x + r * 0.3, y))
	var aussen_b: Vector2 = punkt(Vector2(x + r * 0.3, y + 1))
	var krone_a: Vector2 = punkt(Vector2(x, y)) + hoch
	var krone_b: Vector2 = punkt(Vector2(x, y + 1)) + hoch
	draw_colored_polygon(PackedVector2Array([aussen_a, aussen_b, krone_b, krone_a]), Color(0.36, 0.3, 0.17))
	draw_colored_polygon(PackedVector2Array([innen_a, innen_b, krone_b, krone_a]), Color(0.38, 0.6, 0.24))
	draw_line(krone_a, krone_b, Color(0.55, 0.76, 0.32), 9.0)
	draw_colored_polygon(PackedVector2Array([innen_b, krone_b, aussen_b]), Color(0.42, 0.34, 0.19))

func _nest(q: Vector2) -> void:
	oval(q, Vector2(13, 7), Color(0.45, 0.32, 0.16))
	for x in [-5.0, 0.0, 5.0]:
		oval(q + Vector2(x, -2), Vector2(3, 4), Color(0.85, 0.82, 0.6))
