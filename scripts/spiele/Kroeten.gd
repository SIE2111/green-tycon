extends "res://scripts/spiele/KartenSpiel.gd"
# "Krötenzaun" (Wunsch des Nutzers 23.12.2026): an einer echten Strasse. Die Kroeten wandern im Fruehling vom Wald zum
# Teich. Erst Zaun und Eimer aufstellen, dann am Abend die Eimer ueber die Strasse tragen. Fakten in docs/klimawissen.md.
# Seit 25.12.2026 (Wunsch des Nutzers) in drei Schritten erklaert, mit gemaltem Teich und Kroeten, die schon warten.
# Koordinaten: u laeuft an der Strasse entlang (0..9), v quer: 0..2 Waldseite, 3 Strasse, 4..5 Teichseite.

var LANG := 10
var EIMER := 4
const VOLL := 5              # so viele passen in einen Eimer
var KROETEN := 20
const WARTEN := 7.0          # so lange wartet eine Kroete am vollen Eimer

var laengs := Vector2i(1, 0)
var quer := Vector2i(0, 1)
var zaun: Dictionary = {}    # u -> true
var eimer: Dictionary = {}   # u -> Kroeten darin
var abend := false
var tiere: Array = []        # {"p": Vector2(u, v), "w": Wartezeit, "weg": auf der Strasse, "t": Zeit auf der Strasse}
var kommen := 0              # noch im Wald
var drueben := 0
var _uhr := 0.0
var _gebracht := 0.0        # so lange huepfen Kroeten am Teich

func _init() -> void:
	breit = LANG
	tief = 6
	seitlich = true

func vorbild() -> void:
	eimer = {1: 0, 3: 0, 6: 0, 8: 0}
	for u in LANG:
		zaun[u] = true

func k(u: int, v: int) -> Vector2i:
	return kachel + laengs * u + quer * v

# Ein gerades Stueck Strasse mit Wiese auf beiden Seiten, moeglichst nah an der Stadt
func _suche(zu: Dictionary, draussen: bool) -> bool:
	var mitte_stadt := Vector2(welt.N, welt.N) / 2.0
	var best := 1e9
	var gut: Array = []
	for s in welt.strassen:
		var r := Vector2i(s)
		if Vector2(r).distance_to(mitte_stadt) >= best:
			continue
		for l in [Vector2i(1, 0), Vector2i(0, 1)]:
			for seite in [1, -1]:
				var q: Vector2i = Vector2i(l.y, l.x) * int(seite)
				# draussen: hinter der Waldseite kommt keine Strasse mehr (die letzte Strasse zum Rand hin)
				var wald: Vector2i = r - q * 3
				var ecke := Vector2i(mini(wald.x, wald.x + l.x * (LANG - 1) + q.x * 2), mini(wald.y, wald.y + l.y * (LANG - 1) + q.y * 2))
				if _passt(r, l, q, zu) and (not draussen or aussen(welt, ecke, LANG if l.x != 0 else 3, 3 if l.x != 0 else LANG)):
					best = Vector2(r).distance_to(mitte_stadt)
					gut = [r - q * 3, l, q]
	if gut.is_empty():
		return false
	kachel = gut[0]
	laengs = gut[1]
	quer = gut[2]
	return true

func umziehen(ziel: Vector2i, zu: Dictionary) -> bool:
	for r in [[laengs, quer], [laengs, -quer], [quer.abs(), laengs], [quer.abs(), -laengs]]:
		if _passt(ziel + r[1] * 3, r[0], r[1], zu):
			kachel = ziel
			laengs = r[0]
			quer = r[1]
			return true
	return false

func _passt(r: Vector2i, l: Vector2i, q: Vector2i, zu: Dictionary) -> bool:
	for u in LANG:
		if not welt.strassen.has(r + l * u):
			return false
		for v in [-3, -2, -1, 1, 2]:
			var t: Vector2i = r + l * u + q * v
			if zu.has(t) or not welt.flaeche_frei(t, 1):
				return false
	return true

func mitte() -> Vector2:
	return Vector2(kachel) + Vector2(laengs) * LANG / 2.0 + Vector2(quer) * 2.5 + Vector2(0.5, 0.5) - Vector2(laengs) * 0.5

func felder() -> Dictionary:
	var f := {}
	for u in LANG:
		for v in 6:
			f[Vector2i(u, v)] = k(u, v)
	return f

func kacheln() -> Array:
	var l: Array = []
	for u in LANG:
		for v in [0, 1, 2, 4, 5]:
			l.append(k(u, v))
	return l

func ecken() -> Array:
	return [Vector2(k(0, 0)), Vector2(k(LANG - 1, 0)), Vector2(k(0, 5)), Vector2(k(LANG - 1, 5))]

func klein() -> bool:
	return false

func start() -> void:
	if gross:   # laengerer Zaun, mehr Kroeten, jeder Eimer muss sitzen
		LANG = breit
		EIMER = 5
		KROETEN = 32
	zaun = {}
	eimer = {}
	tiere = []
	abend = false
	drueben = 0
	sag("Im Frühling wandern Kröten vom Wald zum Teich, dort legen sie ihre Eier. Auf der Straße werden viele überfahren.\n▶ Tipp auf die gelben Felder, dort kommt ein Zaun hin.")

func kopf() -> String:
	if abend:
		return "Schritt 3 von 3 · 🐸 %d von %d Kröten am Teich" % [drueben, KROETEN]
	if zaun.size() < LANG:
		return "Schritt 1 von 3 · Zaun: %d von %d" % [zaun.size(), LANG]
	return "Schritt 2 von 3 · Eimer: %d von %d" % [eimer.size(), EIMER]

func farben() -> Array:
	if abend:
		return [[Color(1.0, 0.86, 0.3), "Gelbe Punkte: Kröten im Eimer"], [Color(0.95, 0.35, 0.2), "Rote Punkte: Eimer voll"], [Color(1.0, 0.3, 0.2), "Roter Ring: Kröte auf der Straße"]]
	if zaun.size() < LANG:
		return [[Color(1.0, 0.86, 0.3), "Gelb: hier kommt der Zaun hin"]]
	return [[Color(1.0, 0.86, 0.3), "Gelb: noch kein Eimer nah"], [Color(0.45, 0.95, 0.35), "Grün: Eimer nah genug"]]

func tippe(o: Vector2i) -> void:
	var u := o.x
	if abend:
		_antippen_abend(o)
		return
	if o.y < 1 or o.y > 3:   # ein Feld daneben gilt auch
		sag("▶ Tipp auf die gelben Felder zwischen Wald und Straße.")
		return
	if zaun.size() < LANG:
		zaun[u] = true
		zaun[u + 1 if u % 2 == 0 else u - 1] = true   # ein Tipp baut zwei Felder
		sag("Gut, weiter so!" if zaun.size() < LANG else "Der Zaun steht! Die Kröten laufen an ihm entlang und fallen in Eimer.\n▶ Tipp auf den Zaun und grab %d Eimer ein, bis alle Felder grün sind." % EIMER)
		return
	if eimer.has(u):
		eimer.erase(u)
	elif eimer.size() < EIMER:
		eimer[u] = 0
	if eimer.size() == EIMER:
		for i in LANG:
			if eimer.keys().all(func(e): return absi(e - i) > 1):
				falsch("Auf den gelben Feldern ist der nächste Eimer zu weit weg. Tipp auf einen Eimer, dann ist er weg, und setz ihn besser.")
				return
		abend = true
		kommen = KROETEN
		_uhr = 0.0
		sag("🌙 Es ist Abend, die Kröten kommen!\n▶ Sind Kröten im Eimer, tipp ihn an. Dann trägt Max sie über die Straße zum Teich.")
		return
	sag("▶ Noch %d Eimer. Grün heißt: Hier ist ein Eimer nah genug." % (EIMER - eimer.size()))

func _antippen_abend(o: Vector2i) -> void:
	# eine Ausreisserin auf der Strasse einsammeln
	for t in tiere:
		if t["weg"] and absf(t["p"].x - o.x) <= 1.0 and absf(t["p"].y - o.y) <= 1.0:
			tiere.erase(t)
			drueben += 1
			sag("Gerettet!")
			_fertig_pruefen()
			return
	for e in eimer:
		if absi(e - o.x) <= 1 and (eimer.has(o.x) == (e == o.x)) and o.y >= 1 and o.y <= 3:
			if int(eimer[e]) == 0:
				sag("Der Eimer ist noch leer.")
				return
			drueben += int(eimer[e])
			eimer[e] = 0
			_gebracht = 2.0
			sag("Gut gemacht, sie sind am Teich! Tipp den nächsten Eimer mit Kröten an.")
			_fertig_pruefen()
			return

func _fertig_pruefen() -> void:
	if abend and drueben >= KROETEN:
		abend = false
		sag("🐸 Alle Kröten sind am Teich!")
		geschafft()

func _process(d: float) -> void:
	if not spiel or not abend:
		return
	_uhr -= d
	_gebracht -= d
	if kommen > 0 and _uhr <= 0.0:
		kommen -= 1
		_uhr = 0.7 if gross else 0.9
		tiere.append({"p": Vector2(randf_range(0.0, LANG - 1.0), -0.2), "w": 0.0, "weg": false, "t": 0.0})
	for t in tiere.duplicate():
		var p: Vector2 = t["p"]
		if t["weg"]:   # auf der Strasse: nach 6 s kommt ein Auto, die Kroete springt zurueck
			p.y = minf(3.0, p.y + d * 0.6)
			t["t"] += d
			if t["t"] > 6.0:
				t["weg"] = false
				p.y = -0.2
				t["w"] = 0.0
				t["t"] = 0.0
				falsch("🚗 Ein Auto! Die Kröte ist zurück in den Wald gesprungen.")
		elif p.y < 2.0:
			p.y = minf(2.0, p.y + d * 0.7)
		else:
			var ziel: int = eimer.keys()[0]
			for e in eimer:
				if absf(e - p.x) < absf(ziel - p.x):
					ziel = e
			if absf(p.x - ziel) > 0.05:
				p.x = move_toward(p.x, float(ziel), d * 0.8)
			elif int(eimer[ziel]) < VOLL:
				eimer[ziel] = int(eimer[ziel]) + 1
				tiere.erase(t)
				sag("Ein Eimer ist voll, trag ihn hinüber!" if int(eimer[ziel]) == VOLL else text)
				continue
			else:
				t["w"] += d
				if t["w"] > WARTEN:
					t["weg"] = true
					p.y = 2.4
					sag("Achtung, eine Kröte klettert auf die Straße! Tipp sie an.")
		t["p"] = p
	queue_redraw()

func speichern() -> Dictionary:
	return {"k": [kachel.x, kachel.y], "l": [laengs.x, laengs.y], "q": [quer.x, quer.y], "e": eimer.keys()}

func laden(d: Dictionary) -> void:
	super(d)
	laengs = Vector2i(int(d["l"][0]), int(d["l"][1]))
	quer = Vector2i(int(d["q"][0]), int(d["q"][1]))
	eimer = {}
	for e in d["e"]:
		eimer[int(e)] = 0
	zaun = {}
	for u in LANG:
		zaun[u] = true

# Punkt im Bild aus u (entlang) und v (quer), jeweils in Kacheln ab der ersten
func uv(u: float, v: float) -> Vector2:
	# Kachelmitte ist immer + 0,5, auch wenn quer ins Minus zeigt (sonst laege alles ein Feld daneben)
	return welt.iso(Vector2(kachel) + Vector2(laengs) * u + Vector2(quer) * v + Vector2(0.5, 0.5)) - position

func _viereck(u0: float, v0: float, u1: float, v1: float) -> PackedVector2Array:
	return PackedVector2Array([uv(u0, v0), uv(u1, v0), uv(u1, v1), uv(u0, v1)])

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if gross:   # im eigenen Fenster gibt es keine echte Strasse
		draw_colored_polygon(_viereck(-0.5, 2.45, LANG - 0.5, 3.55), Color(0.35, 0.36, 0.38))
		for u in LANG:
			draw_line(uv(u - 0.25, 3.0), uv(u + 0.25, 3.0), Color(1, 1, 1, 0.9), 3.0)
	if spiel:
		gruen(_viereck(-0.5, -0.5, LANG - 0.5, 2.45), Color(0.36, 0.55, 0.25, 0.6))
		if not abend:
			for u in LANG:
				var nah: bool = eimer.keys().any(func(e): return absi(e - u) <= 1)
				if zaun.size() == LANG or not zaun.has(u):
					draw_colored_polygon(_viereck(u - 0.44, 1.56, u + 0.44, 2.44), Color(0.45, 0.95, 0.35, 0.6) if nah else Color(1.0, 0.86, 0.3, 0.65))
	gruen(_viereck(-0.5 if spiel else 2.4, 3.55, LANG - 0.5 if spiel else 6.6, 5.5), Color(0.42, 0.62, 0.3, 0.6))
	_teich()
	var dinge: Array = []
	if spiel:
		for u in LANG:
			if u % 2 == 0:
				var w: Vector2 = uv(u, -0.7)
				dinge.append([w.y, ding.bind("baum_laub", w + Vector2(0, 14), 74.0)])
	for u in zaun:
		var a: Vector2 = uv(u - 0.5, 2.4)
		var b: Vector2 = uv(u + 0.5, 2.4)
		dinge.append([(a.y + b.y) / 2.0, _plane.bind(a, b)])
	for e in (eimer if spiel else {}):   # am fertigen Ort keine Rieseneimer mehr (Wunsch des Nutzers)
		var p: Vector2 = uv(e, 2.0)
		dinge.append([p.y + 4.0, _eimer.bind(p, int(eimer[e]))])
	for t in tiere:
		var p: Vector2 = uv(t["p"].x, t["p"].y)
		dinge.append([p.y + (40.0 if t["weg"] else 2.0), _kroete.bind(p, t["weg"])])
	if spiel and not abend and drueben == 0:   # sie warten schon am Waldrand
		for i in 6:
			var p: Vector2 = uv(0.6 + i * 1.6, 0.25 + 0.5 * (i % 2))
			dinge.append([p.y, ding.bind("kroete", p, 42.0, i % 2 == 0)])
	for i in (3 if not spiel else mini(8, ceili(drueben / 2.5))):   # am Teich angekommen
		var w: float = TAU * (i * 3 % 8) / 8.0
		var p: Vector2 = uv(4.5, 4.55) + Vector2(cos(w) * 78.0, sin(w) * 34.0 + 6.0)
		if _gebracht > 0.0:
			p.y -= absf(sin(_gebracht * 7.0 + i)) * 9.0
		if spiel:
			dinge.append([p.y, ding.bind("kroete", p, 34.0, i % 2 == 0)])
		else:
			dinge.append([p.y, tier.bind("kroete", "kroete", p, 20.0, i, Vector2(16, 5))])
	dinge.sort_custom(func(a, b): return a[0] < b[0])
	for d in dinge:
		d[1].call()

# Gemalter Teich (assets/landschaft/teich.png), ohne Bild ein blauer Fleck
func _teich() -> void:
	var m: Vector2 = uv(4.5, 4.55)
	var t: Texture2D = textur("teich")
	if t == null:
		oval(m, Vector2(70, 32), Color(0.25, 0.55, 0.8, 0.95))
		return
	var b: float = absf(welt.iso(Vector2(1, 0)).x - welt.iso(Vector2(0, 1)).x) * 2.7
	var g := Vector2(b, b * t.get_height() / t.get_width())
	draw_texture_rect(t, Rect2(m - g / 2.0, g), false)

func _plane(a: Vector2, b: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([a, b, b + Vector2(0, -13), a + Vector2(0, -13)]), Color(0.2, 0.42, 0.22, 0.95))
	draw_line(a + Vector2(0, -13), b + Vector2(0, -13), Color(0.6, 0.8, 0.45), 2.0)
	draw_line(a, a + Vector2(0, -16), Color(0.4, 0.26, 0.13), 3.0)

func _eimer(p: Vector2, n: int) -> void:
	ding("eimer", p + Vector2(0, 10), 44.0)
	if spiel and n > 0:
		for i in n:
			draw_circle(p + Vector2(-16 + i * 8, -20), 4.5, Color(0.95, 0.35, 0.2) if n >= VOLL else Color(1.0, 0.86, 0.3))

func _kroete(p: Vector2, weg: bool) -> void:
	if weg:
		draw_arc(p + Vector2(0, -6), 26.0, 0.0, TAU, 24, Color(1.0, 0.3, 0.2), 3.0)
	ding("kroete", p, 42.0)
