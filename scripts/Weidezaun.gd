extends Node2D
# Auftrag "Weidezaun bauen" (Wunsch des Nutzers 23.12.2026): direkt auf der Karte, auf einer Wiese am echten Fluss.
# Max setzt Pfosten an den Ecken der Kacheln, dazwischen waechst der Zaun. Ist er zu und gross genug, laufen 20 Kuehe
# hinein. Traenke hinein, Bach draussen, und das Holz ist knapp: Wer moeglichst quadratisch baut, bekommt mit gleich
# viel Zaun die groesste Weide. Dieselbe Datei zeichnet danach die fertige Weide (spiel = false), genau wie gebaut.

const Spiel = preload("res://scripts/spiele/KartenSpiel.gd")
const Regung = preload("res://scripts/Regung.gd")
const Gang = preload("res://scripts/TierGang.gd")
var KUEHE := 20
var STEINE := 4
const KLEIN := 0.55           # fertige Weide: so passt sie zu Haeusern und Menschen (Wunsch des Nutzers)

var welt = null
var k0 := Vector2i.ZERO      # linke obere Kachel der Wiese; alle Ecken und Kacheln hier zaehlen ab dort
var spalten := 9
var reihen := 7
var spiel := true            # false: fertige Weide, nur Schmuck
var fertig: Callable         # wenn alle Kuehe drin sind
var fehler: Callable         # Zaun zu, aber er passt nicht
var melde: Callable          # Satz in der Leiste
var gross := false           # im eigenen Fenster (29.12.2026): groessere Wiese mit gezeichnetem Bach, 40 Kuehe
var loesung := Rect2i()      # ein Zaun, der passt
var bach: Dictionary = {}    # Flusskacheln
var kahl: Dictionary = {}    # Sand am Ufer: kein Gras
var steine: Dictionary = {}
var traenke := Vector2i.ZERO
var holz := 0
var punkte: Array = []       # alle Ecken entlang des Zauns, eine je Kachelkante
var stuecke: Array = []      # Laenge jedes gebauten Stuecks (fuer "Zurueck")
var zu := false
var kuehe: Array = []        # Kacheln, auf denen die Kuehe stehen
var weide: Dictionary = {}   # nach dem Schliessen: was gespeichert wird
var _uhr := 0.0
var _gemeldet := false

# Sucht eine freie Wiese am Fluss, moeglichst nah an der Stadt; ohne Platz am Wasser eine ohne Bach.
# besetzt = Kacheln mit Gebaeuden, Wegen, Baeumen (BuildingMap._belegte_kacheln)
func neu(besetzt: Dictionary, knapp: bool) -> bool:
	var orte: Array = []
	var f: Rect2i = welt.SPIELFELD
	_art = {}
	for x in range(f.position.x, f.end.x - spalten + 1):
		for y in range(f.position.y, f.end.y - reihen + 1):
			orte.append(Vector2i(x, y))
	var mitte := Vector2(welt.N - spalten, welt.N - reihen) / 2.0
	orte.sort_custom(func(a, b): return Vector2(a).distance_to(mitte) < Vector2(b).distance_to(mitte))
	for v in [[true, true], [true, false], [false, true], [false, false]]:   # [draussen, mit Bach]
		for o in orte:
			if _wiese(o, besetzt, v[1]) and (not v[0] or Spiel.aussen(welt, o, spalten, reihen)) and _auslegen(knapp):
				_setze_position(Vector2(spalten, reihen) + Vector2(k0))
				von_vorn()
				return true
	return false

# Eigene Wiese fuer das grosse Fenster: Der Bach schlaengelt sich links oder rechts vorbei
func neu_gross(b: int, t: int, knapp: bool) -> void:
	gross = true
	spalten = b
	reihen = t
	KUEHE = 40
	STEINE = 9
	k0 = Vector2i.ZERO
	while true:
		bach = {}
		var x := randi_range(0, 2)
		var rechts: bool = randf() < 0.5
		for y in reihen:
			for i in 2:
				bach[Vector2i(spalten - 1 - x - i if rechts else x + i, y)] = true
			x = clampi(x + randi_range(-1, 1), 0, 2)
		if _auslegen(knapp):
			break
	_setze_position(Vector2(spalten, reihen))
	von_vorn()

# Kleine Weide auf der Karte von selbst fertig bauen (nach dem Spiel im grossen Fenster)
func vorbild() -> void:
	punkte = []
	stuecke = []
	var a: Vector2i = loesung.position
	for p in [a, loesung.end, a]:
		tippe(p)

# Was liegt auf dieser Kachel? Je Suche nur einmal nachgesehen, "" = belegt
var _art: Dictionary = {}

func _boden_art(k: Vector2i, besetzt: Dictionary) -> String:
	if not _art.has(k):
		var art: String = welt.boden.get(k, "gras")
		if welt.strassen.has(k) or welt.schienen.has(k) or (art != "wasser" and besetzt.has(k)) or (not art in ["wasser", "sand"] and not welt.flaeche_frei(k, 1)):
			art = ""
		_art[k] = art
	return _art[k]

# Passt das Feld ab o? Nur Wasser, Ufersand und freies Gras
func _wiese(o: Vector2i, besetzt: Dictionary, mit_bach: bool) -> bool:
	var w: Dictionary = {}
	var s: Dictionary = {}
	var gras := 0
	for x in spalten:
		for y in reihen:
			var k := o + Vector2i(x, y)
			var art: String = _boden_art(k, besetzt)
			if art == "" or (art == "wasser" and not mit_bach):
				return false
			if art == "wasser":
				w[Vector2i(x, y)] = true
			elif art == "sand":
				s[Vector2i(x, y)] = true
			else:
				gras += 1
	if gras < 36 or (mit_bach and (w.size() < 4 or w.size() > spalten * reihen / 3)) or (not mit_bach and not w.is_empty()):
		return false
	k0 = o
	bach = w
	kahl = s
	return true

# Steine und Traenke so legen, dass es mit hoechstens 26 Stueck Zaun geht
func _auslegen(knapp: bool) -> bool:
	for versuch in 30:
		steine = {}
		while steine.size() < STEINE:
			var k := Vector2i(randi() % spalten, randi() % reihen)
			if not bach.has(k) and not kahl.has(k):
				steine[k] = true
		traenke = Vector2i(randi() % spalten, randi() % reihen)
		if bach.has(traenke) or kahl.has(traenke) or steine.has(traenke):
			continue
		var noetig: int = _kuerzester()
		if noetig <= (36 if gross else 26):
			holz = noetig + (0 if knapp else 2)
			return true
	return false

# Kuerzester rechteckiger Zaun, der alles erfuellt
func _kuerzester() -> int:
	var best := 999
	for x0 in spalten:
		for x1 in range(x0 + 1, spalten + 1):
			for y0 in reihen:
				for y1 in range(y0 + 1, reihen + 1):
					var r := Rect2i(x0, y0, x1 - x0, y1 - y0)
					var lang: int = 2 * (r.size.x + r.size.y)
					if lang < best and r.get_area() >= KUEHE and r.has_point(traenke) and not bach.keys().any(r.has_point):
						if r.get_area() - 1 - steine.keys().filter(r.has_point).size() - kahl.keys().filter(r.has_point).size() >= KUEHE:
							best = lang
							loesung = r
	return best

# Fertige Weide aus dem Spielstand: {"g": Graskacheln, "p": Ecken, "s": Steine, "t": Traenke}
func zeige(d: Dictionary) -> void:
	spiel = false
	Regung.dazu(self, welt)
	zu = true
	weide = d
	var zurueck_k := func(l): return Vector2i(int(l[0]), int(l[1]))
	punkte = d["p"].map(zurueck_k)
	traenke = zurueck_k.call(d["t"])
	steine = {}
	for s in d.get("s", []):
		steine[zurueck_k.call(s)] = true
	kuehe = d["g"].map(zurueck_k).filter(func(k): return k != traenke).slice(0, KUEHE)
	var a := Vector2(punkte[0])
	var b := a
	for p in punkte:
		a = a.min(Vector2(p))
		b = b.max(Vector2(p))
	_setze_position((a + b) / 2.0)   # Mitte: dort schrumpft sie zusammen
	scale = Vector2(KLEIN, KLEIN)

func _setze_position(unten: Vector2) -> void:
	position = welt.iso(unten)

func von_vorn() -> void:
	if zu:
		return
	punkte = []
	stuecke = []
	queue_redraw()
	_sag("")

func zurueck() -> void:
	if zu:
		return
	if stuecke.is_empty():
		punkte = []
	else:
		punkte = punkte.slice(0, punkte.size() - int(stuecke.pop_back()))
	queue_redraw()
	_sag("")

func holz_rest() -> int:
	return holz - maxi(0, punkte.size() - 1)

func _sag(t: String) -> void:
	if melde.is_valid():
		melde.call(t)

func tippe(ecke: Vector2i) -> void:
	if zu:
		return
	if punkte.is_empty():
		punkte = [ecke]
		queue_redraw()
		_sag("")
		return
	if ecke == punkte.back():
		return
	var weg: Array = _weg(punkte.back(), ecke, true)
	if weg.is_empty():
		weg = _weg(punkte.back(), ecke, false)
	if weg.is_empty():
		_sag("Da steht schon ein Zaun.")
		return
	if weg.size() > holz_rest():
		_sag("Dafür reicht das Holz nicht, %d Stück fehlen." % (weg.size() - holz_rest()))
		return
	punkte.append_array(weg)
	stuecke.append(weg.size())
	queue_redraw()
	if ecke == punkte[0]:
		_pruefe()
	else:
		_sag("")

# Weg entlang der Kacheln, erst in die eine oder erst in die andere Richtung; leer, wenn schon Zaun im Weg steht
func _weg(a: Vector2i, b: Vector2i, x_zuerst: bool) -> Array:
	var weg: Array = []
	var p := a
	for achse in ([0, 1] if x_zuerst else [1, 0]):
		while p[achse] != b[achse]:
			p[achse] += signi(b[achse] - p[achse])
			if punkte.has(p) and not (p == punkte[0] and p == b and punkte.size() + weg.size() > 3):
				return []
			weg.append(p)
	return weg

func innen() -> Array:
	var rand := PackedVector2Array(punkte.slice(0, punkte.size() - 1).map(func(p): return Vector2(p)))
	var l: Array = []
	for x in spalten:
		for y in reihen:
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), rand):
				l.append(Vector2i(x, y))
	return l

func _pruefe() -> void:
	var drin: Array = innen()
	var gras: Array = drin.filter(func(k): return not bach.has(k) and not kahl.has(k) and not steine.has(k) and k != traenke)
	var satz := ""
	if drin.any(func(k): return bach.has(k)):
		satz = "Der Bach muss draußen bleiben. Kühe zertreten das Ufer, und Mist macht das Wasser schmutzig."
	elif not traenke in drin:
		satz = "Die Tränke fehlt! Kühe brauchen Wasser."
	elif gras.size() < KUEHE:
		satz = "Zu klein, nur Platz für %d Kühe. Bau größer!" % gras.size()
	if satz != "":
		zurueck()
		_sag(satz)
		if fehler.is_valid():
			fehler.call()
		return
	zu = true
	gras.sort_custom(func(a, b): return Vector2(a).distance_to(punkte[0]) > Vector2(b).distance_to(punkte[0]))
	kuehe = gras.slice(0, KUEHE)
	var fest := func(k): return [k.x + k0.x, k.y + k0.y]   # zum Speichern: Kacheln der Karte
	weide = {"g": (gras + [traenke]).map(fest), "p": punkte.map(fest), "s": steine.keys().filter(func(k): return k in drin).map(fest), "t": fest.call(traenke)}
	_uhr = 0.0
	_sag("🐄 Groß genug, die Kühe kommen!")

func _process(d: float) -> void:
	if not spiel or not zu:
		return
	_uhr += d
	queue_redraw()
	if _uhr > KUEHE * 0.12 + 2.2 and not _gemeldet:
		_gemeldet = true
		if fertig.is_valid():
			fertig.call()

# Punkt im Bild zu einem Punkt auf der Wiese
func _punkt(p: Vector2) -> Vector2:
	return welt.iso(Vector2(k0) + p) - position

func _flaeche(a: Vector2, b: Vector2) -> PackedVector2Array:
	return PackedVector2Array([_punkt(a), _punkt(Vector2(b.x, a.y)), _punkt(b), _punkt(Vector2(a.x, b.y))])

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if gross:
		Spiel.belag(self, _flaeche(Vector2.ZERO, Vector2(spalten, reihen)))
		for x in spalten:
			for y in reihen:
				if not bach.has(Vector2i(x, y)):
					Spiel.halme(self, _punkt(Vector2(x, y) + Vector2(0.5, 0.5)), hash(Vector2i(x, y)), false)   # weisse Blumen saehen aus wie Zaunpunkte
		for k in bach:
			Spiel.belag(self, _flaeche(Vector2(k), Vector2(k) + Vector2.ONE), true)
	if spiel:   # die Wiese, um die es geht
		var rahmen := _flaeche(Vector2.ZERO, Vector2(spalten, reihen))
		rahmen.append(rahmen[0])
		draw_polyline(rahmen, Color(1.0, 0.86, 0.3, 0.8), 3.0)
	if zu:
		var gras: Array = weide["g"].map(func(l): return Vector2(l[0], l[1]) - Vector2(k0))
		for s in steine.keys() + [traenke]:   # auch unter Steinen und Traenke waechst Gras, wenn sie in der Weide stehen
			var o := Vector2(s)
			if not o in gras and [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)].filter(func(n): return o + n in gras).size() >= 3:
				gras.append(o)
		for k in gras:
			if gross:   # dort liegt schon Gras: nur etwas heller, damit man die Weide sieht
				draw_colored_polygon(_flaeche(k, k + Vector2.ONE), Color(0.6, 0.85, 0.35, 0.22))
				continue
			Spiel.belag(self, _flaeche(k, k + Vector2.ONE), false, Color.WHITE, 1.0 if spiel else KLEIN)
			Spiel.halme(self, _punkt(k + Vector2(0.5, 0.5)), hash(Vector2i(k) + k0))
	elif spiel:
		for x in spalten + 1:
			for y in reihen + 1:
				draw_circle(_punkt(Vector2(x, y)), 3.0, Color(1, 1, 1, 0.75))
	# Alles, was steht, von hinten nach vorn: [Hoehe im Bild, Zeichnen]
	var dinge: Array = []
	for s in steine:
		var p: Vector2 = _punkt(Vector2(s) + Vector2(0.5, 0.5)) + Vector2(0, 8)
		dinge.append([p.y, stell.bind(self, "steine", p, 36.0)])
	var t: Vector2 = _punkt(Vector2(traenke) + Vector2(0.5, 0.5)) + Vector2(0, 10)
	dinge.append([t.y, stell.bind(self, "traenke", t, 44.0)])
	for i in range(1, punkte.size()):
		var a: Vector2 = _punkt(Vector2(punkte[i - 1]))
		var b: Vector2 = _punkt(Vector2(punkte[i]))
		dinge.append([(a.y + b.y) / 2.0, _zaunstueck.bind(a, b)])
	for i in kuehe.size():
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(Vector2i(kuehe[i]) + k0)
		var ziel: Vector2 = _punkt(Vector2(kuehe[i]) + Vector2(rng.randf_range(0.4, 0.65), rng.randf_range(0.45, 0.65)))
		var lauf := 1.0 if not spiel else clampf((_uhr - i * 0.12) / 1.6, 0.0, 1.0)
		if lauf <= 0.0:
			continue
		var p: Vector2 = _punkt(Vector2(punkte[0])).lerp(ziel, lauf)
		if lauf < 1.0:
			p.y -= absf(sin(lauf * 40.0)) * 1.0
		var zufall: int = rng.randi() % 1000
		if spiel:
			dinge.append([p.y + 12.0, kuh.bind(self, p, 1.15, zufall, _punkt(Vector2(punkte[0])).distance_to(p) if lauf < 1.0 else -1.0)])
		else:   # fertige Weide: Die Kuehe gehen herum und fressen
			var s: Array = Regung.streift(zufall, Vector2(18, 7))
			var art: String = ["kuh_schwarz", "kuh_schwarz", "kuh_braun", "kuh_schwarz", "kalb"][zufall % 5]
			if art == "kuh_schwarz" and not s[2]:
				art = "kuh_schwarz_grast"
			dinge.append([p.y + 12.0 + s[0].y, stell.bind(self, art, p + s[0] + Vector2(0, 16.8), 43.4 if art == "kalb" else 58.8, s[1], s[3] if s[2] else -1.0)])
	dinge.sort_custom(func(a, b): return a[0] < b[0])
	for d in dinge:
		d[1].call()
	if spiel and not zu and not punkte.is_empty():
		draw_arc(_punkt(Vector2(punkte[0])), 11.0, 0.0, TAU, 24, Color(1, 0.86, 0.3), 3.0)
		draw_circle(_punkt(Vector2(punkte.back())), 6.0, Color(1, 1, 1))

func _zaunstueck(a: Vector2, b: Vector2) -> void:
	var links: Vector2 = a if a.x < b.x else b
	var rechts: Vector2 = b if a.x < b.x else a
	if rechts.y <= links.y:   # steigt nach rechts, wie gemalt
		stueck(self, "zaun_schraeg", Vector2(0.13, 1.0), Vector2(0.87, 0.625), links, rechts)
	else:   # andere Richtung: gespiegelt
		stueck(self, "zaun_schraeg", Vector2(0.13, 1.0), Vector2(0.87, 0.625), rechts, links)

# Bilder aus assets/weide (Bogen W1 und W2, tools/weide_schneiden.py)
static var _bilder: Dictionary = {}

static func bild(id: String) -> Texture2D:
	if not _bilder.has(id):
		_bilder[id] = load("res://assets/weide/%s.png" % id)
	return _bilder[id]

# Bild mit der Unterkante mittig auf p
# weg: so weit ist das Tier schon gegangen, dann setzt es die Beine; < 0 = es steht
static func stell(c: CanvasItem, id: String, p: Vector2, breit: float, spiegeln: bool = false, weg: float = -1.0) -> void:
	var t: Texture2D = bild(id)
	var g := Vector2(breit, breit * t.get_height() / t.get_width())
	c.draw_set_transform(p, 0.0, Vector2(-1.0 if spiegeln else 1.0, 1.0))
	if weg >= 0.0 and Gang.kann(id):
		Gang.zeichne(c, id, Rect2(Vector2(-g.x / 2.0, -g.y), g), Gang.schritte(id, weg, breit))
	else:
		c.draw_texture_rect(t, Rect2(Vector2(-g.x / 2.0, -g.y), g), false)
	c.draw_set_transform(Vector2.ZERO)

# Zaunstueck so verziehen, dass die zwei Pfostenfuesse (p0, p1 als Anteil im Bild) auf a und b stehen
static func stueck(c: CanvasItem, id: String, p0: Vector2, p1: Vector2, a: Vector2, b: Vector2) -> void:
	var t: Texture2D = bild(id)
	var u: Vector2 = p0 * t.get_size()
	var v: Vector2 = p1 * t.get_size()
	var sx: float = (b.x - a.x) / (v.x - u.x)   # negativ = gespiegelt
	var x := Vector2(sx, (b.y - a.y - absf(sx) * (v.y - u.y)) / (v.x - u.x))
	var y := Vector2(0, absf(sx))
	c.draw_set_transform_matrix(Transform2D(x, y, a - x * u.x - y * u.y))
	c.draw_texture(t, Vector2.ZERO)
	c.draw_set_transform(Vector2.ZERO)

# Eine Kuh, p liegt in der Mitte, s = Groesse
static func kuh(c: CanvasItem, p: Vector2, s: float, zufall: int, weg: float = -1.0) -> void:
	var art: String = ["kuh_schwarz", "kuh_schwarz_grast", "kuh_braun", "kuh_schwarz", "kalb"][zufall % 5]
	if weg >= 0.0 and art == "kuh_schwarz_grast":
		art = "kuh_schwarz"
	stell(c, art, p + Vector2(0, 12.0 * s), (31.0 if art == "kalb" else 42.0) * s, zufall / 5 % 2 == 1, weg)
