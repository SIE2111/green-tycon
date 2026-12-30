extends "res://scripts/spiele/KartenSpiel.gd"
# "Schafe am Deich" (Wunsch des Nutzers 23.12.2026): Wanderschaeferei am echten Fluss. Die Deichwiese hat fuenf
# Abschnitte. Max schickt die Herde 8-mal weiter: dorthin, wo das Gras hoch genug ist und kein Kiebitz bruetet.
# Regen laesst das Gras schneller wachsen. Die Wiese liegt nur auf einer Flussseite, jeder Abschnitt traegt ein Schild
# (Wunsch des Nutzers 25.12.2026: Was ist ein Deich? Das Spiel erklaert es jetzt selbst). Fakten in docs/klimawissen.md.

var ABSCHNITTE := 5
var ZUEGE := 8
const HOCH_MAX := 4

var bach: Dictionary = {}    # Flusskacheln (ab kachel gezaehlt)
var gras: Dictionary = {}    # Wiesenkacheln
var hoehe: Array = []        # Grashoehe je Abschnitt
var herde := -1              # Abschnitt, in dem die Schafe stehen
var nest := -1
var nest2 := -1              # im grossen Fenster brueten zwei
var regen := false
var zuege := 0
var reihen := 3               # so viele Kacheln tief soll die Wiese hinter dem Deich sein

func _init() -> void:
	breit = 8
	tief = ABSCHNITTE * 2
	seitlich = true

func suche(zu: Dictionary) -> bool:
	for n in [3, 2]:
		reihen = n
		if super(zu):
			return true
	return false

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

# Jede Reihe braucht Wiese, alles auf derselben Flussseite
func _passt(k: Vector2i, zu: Dictionary) -> bool:
	return not _wiese_bei(k, zu).is_empty()

func vorbild() -> void:
	hoehe = [2, 2, 2, 2, 2]
	herde = 2

func umziehen(k: Vector2i, zu: Dictionary) -> bool:
	for n in [3, 2]:
		reihen = n
		if _passt(k, zu):
			kachel = k
			_boden(zu)
			return true
	return false

# Wiesenkacheln (ab k gezaehlt) auf der Flussseite, die passt; leer, wenn keine passt
func _wiese_bei(k: Vector2i, zu: Dictionary) -> Array:
	for r in [-1, 1]:   # Wiese links oder rechts vom Fluss
		var l: Array = []
		for y in tief:
			var nass: Array = range(breit).filter(func(x): return welt.boden.get(k + Vector2i(x, y), "gras") == "wasser")
			var n := 0
			for x in breit:
				var t := k + Vector2i(x, y)
				if welt.strassen.has(t) or welt.schienen.has(t):
					l = []
					break
				if nass.is_empty() or (x > nass.min() if r < 0 else x < nass.max()):
					continue
				if welt.boden.get(t, "gras") not in ["wasser", "sand"] and not zu.has(t) and welt.flaeche_frei(t, 1):
					l.append(Vector2i(x, y))
					n += 1
			if n < reihen:
				l = []
				break
		if not l.is_empty():
			return l
	return []

func _boden(zu: Dictionary) -> void:
	bach = {}
	gras = {}
	for o in _wiese_bei(kachel, zu):
		gras[o] = true
	for x in breit:
		for y in tief:
			if welt.boden.get(kachel + Vector2i(x, y), "gras") == "wasser":
				bach[Vector2i(x, y)] = true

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
	if gross:   # eigenes Stueck Fluss, mehr Abschnitte; die Schilder verraten nicht mehr, wo es geht
		ABSCHNITTE = tief / 2
		ZUEGE = 12
		for y in tief:
			for x in breit:
				if x < 4:
					gras[Vector2i(x, y)] = true
				else:
					bach[Vector2i(x, y)] = true
	hoehe = []
	for a in ABSCHNITTE:
		hoehe.append(randi_range(1, 3))
	hoehe[randi() % ABSCHNITTE] = 4
	herde = -1
	zuege = 0
	_neue_runde()
	if gross:
		sag("Der Deich ist ein Damm aus Erde: Er schützt die Stadt vor Hochwasser. Die Schafe fressen sein Gras kurz, dann wächst es dicht und hält die Erde fest.\nDein Ziel: Führ die Schafe %d-mal auf eine gute Wiese.\n▶ Die ersten drei Male helfe ich dir: Tipp auf ein grünes Schild „Gras hoch“!" % ZUEGE)
		return
	sag("Ein Deich ist ein Damm aus Erde. Er hält Hochwasser von der Stadt ab. Kurzes, dichtes Gras hält die Erde fest, und dafür sorgen die Schafe.\n▶ Tipp auf eine Wiese mit grünem Schild!")

func blick() -> Vector2:   # die Wiese, nicht der Fluss: So verdeckt das Fenster nichts
	var m := Vector2.ZERO
	for o in gras:
		m += Vector2(o) + Vector2(0.5, 0.5)
	return Vector2(kachel) + m / maxi(1, gras.size()) + Vector2(0.1, 0.1)

func _neue_runde() -> void:
	regen = randf() < 0.4
	var frei: Array = range(ABSCHNITTE).filter(func(a): return a != herde)
	nest = frei[randi() % frei.size()] if randf() < 0.75 or gross else -1
	frei.erase(nest)
	nest2 = frei.pick_random() if gross else -1

# Die ersten drei Wiesen sind zum Lernen: Die Schilder sagen, was geht und was nicht (Wunsch des Nutzers 30.12.2026)
const UEBEN := 3
func _hilfe() -> bool:
	return not gross or zuege < UEBEN

func _wetter() -> String:
	return "🌧 Regen: Gras wächst um 2." if regen else "🌼 Sonne: Gras wächst um 1."

func _moeglich(a: int) -> bool:
	return a != herde and a != nest and a != nest2 and int(hoehe[a]) >= 2

func tippe(k: Vector2i) -> void:
	var a: int = k.y / 2
	if zuege >= ZUEGE:
		return
	if a == herde:
		sag("Hier haben die Schafe gerade gefressen. Führ sie auf eine andere Wiese.")
		return
	if a == nest or a == nest2:
		falsch("Halt! Dort brütet ein Kiebitz, das ist ein Vogel. Die Schafe würden sein Nest zertreten.")
		return
	if int(hoehe[a]) < 2:
		falsch("Dort ist das Gras zu kurz. Ist der Deich kahl, spült Hochwasser die Erde weg.")
		return
	herde = a
	for i in ABSCHNITTE:
		hoehe[i] = maxi(0, int(hoehe[i]) - 2) if i == a else mini(HOCH_MAX, int(hoehe[i]) + (2 if regen else 1))
	zuege += 1
	if zuege >= ZUEGE:
		sag("🌾 Geschafft, der Deich ist dicht bewachsen!")
		geschafft()
		return
	var regen_war: bool = regen
	_neue_runde()
	var satz: String = "Gut! Die Schafe haben hier 2 Striche Gras gefressen.\n" + ("Es hat geregnet: Auf den anderen Wiesen ist es um 2 Striche gewachsen." if regen_war else "Auf den anderen Wiesen ist es um 1 Strich gewachsen.")
	if _hilfe():
		satz += "\n▶ Wohin jetzt? Tipp auf ein grünes Schild."
	elif zuege == UEBEN:
		satz = "Super, jetzt kannst du es allein! Die Schilder helfen nicht mehr, schau selbst:\n✅ mindestens 2 helle Striche\n✅ kein Vogelnest im Gras\n▶ Tipp auf so eine Wiese."
	else:
		satz += "\n▶ Such eine Wiese mit 2 Strichen oder mehr und ohne Nest."
	sag(satz)

func farben() -> Array:
	if not _hilfe():
		return [[Color(0.65, 1.0, 0.45), "Striche: so hoch ist das Gras"], [Color(0.2, 0.36, 0.62), "Blau: Schafe sind da"]]
	return [[Color(0.13, 0.5, 0.2), "Grün: hier dürfen sie hin"], [Color(0.2, 0.36, 0.62), "Blau: Schafe sind da"], [Color(0.72, 0.4, 0.05), "Orange: Vogelnest, nicht stören"], [Color(0.68, 0.16, 0.13), "Rot: Gras zu kurz"], [Color(0.65, 1.0, 0.45), "Striche: so hoch ist das Gras"]]

func aktionen() -> Array:
	if spiel and zuege < ZUEGE and range(ABSCHNITTE).all(func(a): return not _moeglich(a)):
		return [["Warten, bis Gras wächst", func():
			for i in ABSCHNITTE:
				hoehe[i] = mini(HOCH_MAX, int(hoehe[i]) + (2 if regen else 1))
			_neue_runde()
			sag("Das Gras ist gewachsen. Wohin jetzt?"), true]]
	return []

# Der Satz in der Leiste: wievielte Weide und wie schnell das Gras nachwaechst
func kopf() -> String:
	return "Weide %d von %d · %s" % [mini(zuege + 1, ZUEGE), ZUEGE, _wetter()]

# Schild auf dem Abschnitt: was dort los ist, darunter vier Balken fuer die Grashoehe
func _schild(a: int) -> void:
	var felder_a: Array = gras.keys().filter(func(o): return o.y / 2 == a)
	if felder_a.is_empty():
		return
	var m := Vector2.ZERO
	for o in felder_a:
		m += Vector2(o) + Vector2(0.5, 0.5)
	var p: Vector2 = punkt(m / felder_a.size()) + Vector2(0, -20)
	var art: Array = ["Gras hoch", Color(0.13, 0.5, 0.2)]
	if a == herde:
		art = ["Schafe", Color(0.2, 0.36, 0.62)]
	elif not _hilfe():
		art = ["Gras", Color(0.25, 0.3, 0.25)]
	elif a == nest or a == nest2:
		art = ["Vogelnest", Color(0.72, 0.4, 0.05)]
	elif int(hoehe[a]) < 2:
		art = ["zu kurz", Color(0.68, 0.16, 0.13)]
	var schrift: Font = ThemeDB.fallback_font
	var wort: String = tr(art[0])
	var b: float = schrift.get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 14.0
	draw_style_box(_kasten(art[1]), Rect2(p + Vector2(-b / 2.0, -15), Vector2(b, 31)))
	draw_string(schrift, p + Vector2(-b / 2.0 + 7.0, 1), wort, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	for i in HOCH_MAX:
		draw_rect(Rect2(p + Vector2(-23 + i * 12, 6), Vector2(10, 5)), Color(0.65, 1.0, 0.45) if i < int(hoehe[a]) else Color(0, 0, 0, 0.4))

func _kasten(f: Color) -> StyleBoxFlat:
	var k := StyleBoxFlat.new()
	k.bg_color = f
	k.border_color = Color(1, 1, 1, 0.85)
	k.set_border_width_all(1)
	k.set_corner_radius_all(6)
	return k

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
	if gross:
		belag(self, raute(Vector2(4, 0), Vector2(breit, tief)), true)
	for o in gras:
		var a: int = o.y / 2
		var h: int = int(hoehe[a])
		var p := Vector2(o)
		if spiel:
			var farbe: Color = [Color(0.72, 0.62, 0.36), Color(0.66, 0.68, 0.32), Color(0.5, 0.68, 0.28), Color(0.36, 0.62, 0.22), Color(0.24, 0.52, 0.18)][h]
			belag(self, raute(p, p + Vector2.ONE), false, Color(farbe.r * 1.9, farbe.g * 1.4, farbe.b * 2.4))
			var rng := RandomNumberGenerator.new()
			rng.seed = hash(o)
			for i in h * 4:   # je hoeher, desto mehr und laengere Halme
				var q: Vector2 = punkt(p + Vector2(rng.randf_range(0.12, 0.88), rng.randf_range(0.12, 0.88)))
				draw_line(q, q + Vector2(rng.randf_range(-3, 3), -4.0 - h * 2.0), Color(0.16, 0.4, 0.1), 2.0)
			if (a == nest or a == nest2) and not gras.has(o + Vector2i.LEFT):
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
			if not spiel:
				dinge.append([q.y, tier.bind("lamm" if i % 4 == 3 else "schaf", "lamm" if i % 4 == 3 else "schaf_grast", q + Vector2(0, 8), 15.0 if i % 4 == 3 else 22.0, i, Vector2(18, 7))])
				continue
			dinge.append([q.y, ding.bind(["schaf", "schaf_grast", "schaf_grast", "lamm"][i % 4], q + Vector2(0, 8), 24.0 if i % 4 == 3 else 34.0, i % 2 == 1)])
	dinge.sort_custom(func(a, b): return a[0] < b[0])
	for d in dinge:
		d[1].call()
	if spiel:
		for a in ABSCHNITTE:
			_schild(a)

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

# Ein Stueck Deich: oben die Krone, vorne die bewachsene Boeschung, an beiden Enden laeuft er flach aus. Gemalte
# Boeschung (docs/deich_bogen.md): assets/spiele/deich_wasser.png und deich_land.png, bis dahin die Gras-Textur.
const HOCH := 26.0
const BILD_LANG := 2.2        # so viele Kacheln ist ein Bild lang, danach wiederholt es sich nahtlos
const KRONE := 0.32           # so viel vom Bild (oben) ist der Weg auf der Krone

# Hoehe des Deichs an der Stelle y (0 bis 1): faellt am Anfang und am Ende weich ab
func _hoch(x: float, y: float) -> float:
	var h := 1.0
	for r in [-1, 1]:
		var n: int = floori(y - 0.001 if y == floorf(y) and r > 0 else y)
		n = clampi(n, 0, tief - 1)
		for i in 2:   # die naechsten zwei Reihen: hoert der Deich dort auf?
			var w: Array = _wall(n + r * (i + 1)) if n + r * (i + 1) >= 0 and n + r * (i + 1) < tief else []
			if w.is_empty() or absf(float(w[0]) - x) > 0.1:
				var ende: float = float(n + i + 1) if r > 0 else float(n - i)
				h = minf(h, smoothstep(0.0, 1.5, absf(ende - y)))
				break
	return h

func _deich(x: float, y: int, r: float) -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var bild: Texture2D = textur("deich_wasser" if r > 0.0 else "deich_land")
	var teile := 6
	# Russ und Staub machen auch dieses Gras graugruen, genau wie die Wiese daneben
	var staub: float = float((welt.material as ShaderMaterial).get_shader_parameter("staub")) if welt.material is ShaderMaterial and (welt.material as ShaderMaterial).get_shader_parameter("staub") != null else 0.0
	for i in teile:
		var a: Array = _schnitt(x, y + float(i) / teile, r)
		var b: Array = _schnitt(x, y + float(i + 1) / teile, r)
		if bild != null:
			var ua: float = -(y + float(i) / teile) / BILD_LANG
			var ub: float = -(y + float(i + 1) / teile) / BILD_LANG
			var ton: Color = Color.WHITE.lerp(Color(0.74, 0.8, 0.84), staub)
			var ta := Color(ton, clampf(_hoch(x, y + float(i) / teile) * 4.0, 0.0, 1.0))   # an den Enden weich ausblenden
			var tb := Color(ton, clampf(_hoch(x, y + float(i + 1) / teile) * 4.0, 0.0, 1.0))
			_flicken(a[1], b[1], b[2], a[2], ta, bild, PackedVector2Array([Vector2(ua, 0.01), Vector2(ub, 0.01), Vector2(ub, KRONE), Vector2(ua, KRONE)]), tb)
			_flicken(a[2], b[2], b[3], a[3], ta, bild, PackedVector2Array([Vector2(ua, KRONE), Vector2(ub, KRONE), Vector2(ub, 0.99), Vector2(ua, 0.99)]), tb)
			continue
		_flicken(a[0], b[0], b[1], a[1], Color(0.7, 0.92, 0.52), GRAS)    # Boeschung hinten
		_flicken(a[1], b[1], b[2], a[2], Color(0.98, 1.0, 0.74), GRAS)    # Krone
		_flicken(a[2], b[2], b[3], a[3], Color(0.6, 0.8, 0.44), GRAS)     # Boeschung vorn
		if staub > 0.0:
			for t in 3:
				_flicken(a[t], b[t], b[t + 1], a[t + 1], Color([Color(0.4, 0.48, 0.37), Color(0.5, 0.57, 0.44), Color(0.31, 0.39, 0.28)][t], staub * 0.75), null)
	if bild == null:
		for i in 9:   # Grasbueschel, damit die Kanten nicht wie mit dem Lineal gezogen sind
			var g: int = absi(hash(Vector3i(y, i, 5)))
			var s: Array = _schnitt(x, y + (i + 0.5) / 9.0, r)
			var q: Vector2 = (s[2] as Vector2).lerp(s[3], [0.0, 1.0, float(g % 100) / 100.0][i % 3])
			for d in [-3.0, 0.0, 3.0]:
				draw_line(q + Vector2(d * 0.5, 1), q + Vector2(d * 1.5, -4.0 - float(g % 4)), Color(0.27, 0.45, 0.17, 0.9), 1.5)

# Vier Punkte quer durch den Deich: Fuss hinten, Krone hinten, Krone vorn, Fuss vorn (vorn = zum Betrachter)
func _schnitt(x: float, y: float, r: float) -> Array:
	var h: float = _hoch(x, y)
	var welle: float = sin(y * 2.3) * 0.05 + sin(y * 5.1) * 0.03
	var fuss: float = (0.75 if r > 0.0 else 0.6) * lerpf(0.25, 1.0, h) + welle
	var auf := Vector2(0, -HOCH * h)
	return [punkt(Vector2(x - 0.55 * lerpf(0.25, 1.0, h) + welle, y)), punkt(Vector2(x - 0.14, y)) + auf, punkt(Vector2(x + 0.14, y)) + auf, punkt(Vector2(x + fuss, y))]

func _flicken(a: Vector2, b: Vector2, c: Vector2, d: Vector2, f: Color, t: Texture2D, uv := PackedVector2Array(), f2 = null) -> void:   # f2 = Farbe an b und c
	if uv.is_empty():
		for p in [a, b, c, d]:
			uv.append((p + position) / Vector2(420.0, 300.0))
	for e in [[0, 1, 2], [0, 2, 3]]:   # zwei Dreiecke: ein flaches Viereck laesst sich sonst nicht fuellen
		var p := PackedVector2Array([[a, b, c, d][e[0]], [a, b, c, d][e[1]], [a, b, c, d][e[2]]])
		var farben_l: Array = [f, f if f2 == null else f2, f if f2 == null else f2, f]
		draw_primitive(p, PackedColorArray([farben_l[e[0]], farben_l[e[1]], farben_l[e[2]]]), PackedVector2Array([uv[e[0]], uv[e[1]], uv[e[2]]]), t)

func _nest(q: Vector2) -> void:
	oval(q, Vector2(13, 7), Color(0.45, 0.32, 0.16))
	for x in [-5.0, 0.0, 5.0]:
		oval(q + Vector2(x, -2), Vector2(3, 4), Color(0.85, 0.82, 0.6))
