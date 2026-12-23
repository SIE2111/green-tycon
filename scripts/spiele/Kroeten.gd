extends "res://scripts/spiele/KartenSpiel.gd"
# "Krötenzaun" (Wunsch des Nutzers 23.12.2026): an einer echten Strasse. Die Kroeten wandern im Fruehling vom Wald zum
# Teich. Erst Zaun und Eimer aufstellen, dann am Abend die Eimer ueber die Strasse tragen. Fakten in docs/klimawissen.md.
# Koordinaten: u laeuft an der Strasse entlang (0..9), v quer: 0..2 Waldseite, 3 Strasse, 4..5 Teichseite.

const LANG := 10
const EIMER := 4
const VOLL := 5              # so viele passen in einen Eimer
const KROETEN := 20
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

func _init() -> void:
	breit = LANG
	tief = 6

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
	return Vector2(kachel) + Vector2(laengs) * LANG / 2.0 + Vector2(quer) * 3.0 + Vector2(0.5, 0.5)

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
	zaun = {}
	eimer = {}
	tiere = []
	abend = false
	drueben = 0
	sag("Die Kröten wollen zum Teich. Tipp auf die %d Felder direkt an der Straße (Waldseite) und bau den Zaun." % LANG)

func kopf() -> String:
	if abend:
		return "🌙 %d von %d Kröten am Teich. Tipp auf einen Eimer, um ihn hinüberzutragen." % [drueben, KROETEN]
	if zaun.size() < LANG:
		return "Zaun: %d von %d" % [zaun.size(), LANG]
	return "Eimer: %d von %d" % [eimer.size(), EIMER]

func tippe(o: Vector2i) -> void:
	var u := o.x
	if abend:
		_antippen_abend(o)
		return
	if o.y != 2:
		sag("Der Zaun gehört auf die Waldseite, direkt an die Straße.")
		return
	if zaun.size() < LANG:
		zaun[u] = true
		sag("" if zaun.size() < LANG else "Der Zaun steht! Kröten laufen an ihm entlang. Grab %d Eimer ein: Von jedem Zaunfeld darf der nächste Eimer höchstens ein Feld weit sein." % EIMER)
		return
	if eimer.has(u):
		eimer.erase(u)
	elif eimer.size() < EIMER:
		eimer[u] = 0
	if eimer.size() == EIMER:
		for i in LANG:
			if eimer.keys().all(func(e): return absi(e - i) > 1):
				falsch("Am %d. Feld von links ist der nächste Eimer zu weit weg. Nimm einen Eimer weg und setz ihn besser." % (i + 1))
				return
		abend = true
		kommen = KROETEN
		_uhr = 0.0
		sag("Es ist ein milder, nasser Frühlingsabend. Die Kröten kommen!")
		return
	sag("")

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
		if absi(e - o.x) == 0 and o.y >= 1 and o.y <= 3:
			if int(eimer[e]) == 0:
				sag("Der Eimer ist noch leer.")
				return
			drueben += int(eimer[e])
			eimer[e] = 0
			sag("Hinüber zum Teich!")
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
	if kommen > 0 and _uhr <= 0.0:
		kommen -= 1
		_uhr = 0.9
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
	return welt.iso(Vector2(kachel) + Vector2(laengs) * (u + 0.5) + Vector2(quer) * (v + 0.5)) - position

func _viereck(u0: float, v0: float, u1: float, v1: float) -> PackedVector2Array:
	return PackedVector2Array([uv(u0, v0), uv(u1, v0), uv(u1, v1), uv(u0, v1)])

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if spiel:
		draw_colored_polygon(_viereck(-0.5, -0.5, LANG - 0.5, 2.5), Color(0.36, 0.55, 0.25, 0.55))
		draw_colored_polygon(_viereck(-0.5, 3.5, LANG - 0.5, 5.5), Color(0.42, 0.66, 0.28, 0.6))
		if not abend and zaun.size() < LANG:
			for u in LANG:
				if not zaun.has(u):
					draw_colored_polygon(_viereck(u - 0.45, 1.6, u + 0.45, 2.45), Color(1.0, 0.86, 0.3, 0.45))
		# der Teich
		draw_colored_polygon(_viereck(2.0, 3.8, LANG - 3.0, 5.3), Color(0.25, 0.55, 0.8, 0.95))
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
	for e in eimer:
		var p: Vector2 = uv(e, 2.0)
		dinge.append([p.y + 4.0, _eimer.bind(p, int(eimer[e]))])
	for t in tiere:
		var p: Vector2 = uv(t["p"].x, t["p"].y)
		dinge.append([p.y + (40.0 if t["weg"] else 2.0), _kroete.bind(p, t["weg"])])
	if not spiel:
		for i in 3:
			var p: Vector2 = uv(2.5 + i * 1.8, 4.5)
			dinge.append([p.y, ding.bind("kroete", p, 18.0)])
	dinge.sort_custom(func(a, b): return a[0] < b[0])
	for d in dinge:
		d[1].call()

func _plane(a: Vector2, b: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([a, b, b + Vector2(0, -13), a + Vector2(0, -13)]), Color(0.2, 0.42, 0.22, 0.95))
	draw_line(a + Vector2(0, -13), b + Vector2(0, -13), Color(0.6, 0.8, 0.45), 2.0)
	draw_line(a, a + Vector2(0, -16), Color(0.4, 0.26, 0.13), 3.0)

func _eimer(p: Vector2, n: int) -> void:
	ding("eimer", p + Vector2(0, 8), 30.0)
	if spiel and n > 0:
		for i in n:
			draw_circle(p + Vector2(-12 + i * 6, -22), 3.5, Color(0.95, 0.35, 0.2) if n >= VOLL else Color(1.0, 0.86, 0.3))

func _kroete(p: Vector2, weg: bool) -> void:
	if weg:
		draw_arc(p + Vector2(0, -6), 17.0, 0.0, TAU, 20, Color(1.0, 0.3, 0.2), 3.0)
	ding("kroete", p, 24.0)
