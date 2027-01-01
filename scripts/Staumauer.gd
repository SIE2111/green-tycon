extends Node2D
# Stadt-Projekt „Staumauer und Wasserkraftwerk“ in der Schlucht (Wunsch des Nutzers 1.1.2027, ab 1988): Mauer vor dem oberen Wasserfall, dahinter der Stausee,
# Druckrohr zum Krafthaus am Fluss. Alle Punkte sind Punkte in schlucht.png. Mauer und Krafthaus sind gemalt, See und Rohr gezeichnet.
const MAUER := preload("res://assets/landschaft/staumauer.png")           # Bogen SW3, `python tools/staumauer_schneiden.py`
const KRAFTHAUS := preload("res://assets/landschaft/kraftwerk_haus.png")
const BRUECKE := preload("res://assets/landschaft/schlucht_bruecke.png")  # die Haengebruecke liegt vor der Mauer
# Viel groesser (Meldung 1.1.2027): um GROSS gewachsen, der Fuss in der Mitte bleibt stehen, See und Rohr gehen mit
const GROSS := 1.5
const FUSS := Vector2(861, 466)      # Mitte unten der Mauer
const MAUER_MASS := 0.46 * GROSS
const MAUER_ORT := FUSS - Vector2(800, 612) * Vector2(0.5, 1.0) * MAUER_MASS
const KRONE_HUB := (FUSS.y - 201.0) * (GROSS - 1.0)   # so viel hoeher liegt die Mauerkrone
const HAUS := Vector2(800, 752)      # Mitte unten des Krafthauses
const HAUS_MASS := 0.28
const SEE := [Vector2(700, 201), Vector2(755, 201), Vector2(824, 209), Vector2(898, 230), Vector2(971, 267), Vector2(1027, 308), Vector2(1075, 275), Vector2(1128, 230), Vector2(1108, 200), Vector2(1092, 164),
	Vector2(1140, 150), Vector2(1165, 124), Vector2(1110, 108), Vector2(1055, 115), Vector2(1000, 138), Vector2(960, 122), Vector2(900, 130), Vector2(846, 122), Vector2(832, 160), Vector2(800, 184), Vector2(740, 185)]
const ROHR := [Vector2(1040, 318), Vector2(1030, 404), Vector2(962, 522), Vector2(928, 622), Vector2(884, 662)]   # gerade Stuecke mit Knicken
const RAND := Color(0.16, 0.17, 0.18)
const MUND := Vector2(1280, -15)   # hier muendet der Bergbach: dort keine Steine (Wunsch des Nutzers 1.1.2027)
const MUND_WEIT := 62.0

var _strahl: Node2D = null   # Wasser an Mauer und Krafthaus (Wasserlauf.gd)
var _auslauf: Node2D = null

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var m: Vector2 = KRAFTHAUS.get_size() * HAUS_MASS
	_strahl = load("res://scripts/Wasserlauf.gd").neu("res://assets/landschaft/staumauer", Rect2(MAUER_ORT, MAUER.get_size() * MAUER_MASS))
	_auslauf = load("res://scripts/Wasserlauf.gd").neu("res://assets/landschaft/kraftwerk_haus", Rect2(HAUS - Vector2(m.x / 2.0, m.y), m))
	for n in [_strahl, _auslauf]:
		n.visible = teil >= 1.0
	add_child(_strahl)
	var steg := Sprite2D.new()   # die Bruecke liegt vor dem Wasser, das sonst darueber floesse (Meldung des Nutzers)
	steg.texture = BRUECKE
	steg.centered = false
	steg.use_parent_material = true
	add_child(steg)
	add_child(_auslauf)

func farbe(wie: ShaderMaterial) -> void:
	for n in [_strahl, _auslauf]:
		if n != null:
			n.farbe(wie)

var teil := 1.0   # so weit ist der Bau: Die Mauer waechst, dann Krafthaus und Rohr, zum Schluss fuellt sich der See

func setze(t: float) -> void:
	if not is_equal_approx(t, teil):
		teil = t
		for n in [_strahl, _auslauf]:
			if n != null:
				n.visible = teil >= 1.0   # Wasser erst, wenn alles fertig ist
		queue_redraw()

# Krafthaus nach dem Ausbau (Turbine.gd): Bilder kraftwerk_haus_1 und _2 (Bogen SW4), ohne Bild bleibt das alte
var _haus: Texture2D = KRAFTHAUS
var _ausbau := 0
func setze_ausbau(stufe: int) -> void:
	if stufe == _ausbau:
		return
	_ausbau = stufe
	_haus = KRAFTHAUS
	for i in range(stufe, 0, -1):
		var pfad: String = "res://assets/landschaft/kraftwerk_haus_%d.png" % i
		if ResourceLoader.exists(pfad):
			_haus = load(pfad)
			break
	queue_redraw()

# Krafthaus oder Mauer unter diesem Punkt (in schlucht.png)?
func unter(q: Vector2) -> String:
	var m: Vector2 = KRAFTHAUS.get_size() * HAUS_MASS
	if teil > 0.4 and Rect2(HAUS - Vector2(m.x / 2.0, m.y), m).has_point(q):
		return "krafthaus"
	return "mauer" if teil > 0.0 and Rect2(MAUER_ORT, MAUER.get_size() * MAUER_MASS).has_point(q) else ""

func _draw() -> void:
	if teil >= 1.0:
		_see()
	var g: Vector2 = MAUER.get_size()
	var h: float = g.y * clampf(teil / 0.9, 0.05, 1.0)   # die Mauer waechst von unten
	draw_texture_rect_region(MAUER, Rect2(MAUER_ORT + Vector2(0, g.y - h) * MAUER_MASS, Vector2(g.x, h) * MAUER_MASS), Rect2(0, g.y - h, g.x, h))
	if teil > 0.6:
		_rohr()
	if teil > 0.4:
		var m: Vector2 = _haus.get_size() * HAUS_MASS
		draw_texture_rect(_haus, Rect2(HAUS - Vector2(m.x / 2.0, m.y), m), false)

func _see() -> void:
	var p := PackedVector2Array()
	var see: Array = SEE.map(func(q): return Vector2(FUSS.x + (q.x - FUSS.x) * GROSS, q.y - KRONE_HUB))
	for i in see.size():   # weiches Ufer
		for j in 4:
			p.append((see[i] as Vector2).cubic_interpolate(see[(i + 1) % see.size()], see[posmod(i - 1, see.size())], see[(i + 2) % see.size()], j / 4.0))
	var f := PackedColorArray()
	for q in p:
		f.append(Color(0.52, 0.72, 0.76).lerp(Color(0.28, 0.50, 0.58), clampf((q.y + KRONE_HUB - 110.0) / 150.0, 0.0, 1.0)))
	draw_polygon(p, f)
	var ufer := p.slice(20)
	ufer.append(p[0])
	_steine(ufer)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 30:   # Wellen
		var q := Vector2(FUSS.x + rng.randf_range(-141, 239) * GROSS, rng.randf_range(130, 260) - KRONE_HUB)
		var l: float = rng.randf_range(10, 28)
		if Geometry2D.is_point_in_polygon(q, p) and Geometry2D.is_point_in_polygon(q + Vector2(l, 0), p):
			draw_line(q, q + Vector2(l, 0), Color(0.88, 0.95, 0.97, 0.55), 1.5)

# Schmaler Rand aus Steinen am Ufer (Wunsch des Nutzers 1.1.2027)
func _steine(ufer: PackedVector2Array) -> void:
	var stueck := PackedVector2Array()
	for q in ufer:   # der Rand hat an der Muendung eine Luecke
		if q.distance_to(MUND) > MUND_WEIT:
			stueck.append(q)
			continue
		if stueck.size() > 1:
			draw_polyline(stueck, Color(0.50, 0.48, 0.42), 9.0)
		stueck = PackedVector2Array()
	if stueck.size() > 1:
		draw_polyline(stueck, Color(0.50, 0.48, 0.42), 9.0)
	var brocken = load("res://scripts/Hochalm.gd")
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var orte: Array = []
	var rest := 0.0
	for i in ufer.size() - 1:
		var l: float = ufer[i].distance_to(ufer[i + 1])
		while rest < l:
			orte.append(ufer[i].lerp(ufer[i + 1], rest / l) + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 2)))
			rest += rng.randf_range(7.0, 13.0)
		rest -= l
	orte.sort_custom(func(a, b): return a.y < b.y)
	for o in orte:
		if o.distance_to(MUND) > MUND_WEIT:
			brocken._brocken(self, o, rng.randf_range(4.5, 9.5), rng)

# Druckrohr wie in echt: gerade Stuecke, Flanschringe, Betonsockel in Gras und Steinen (1.1.2027, die weiche Schlange sah nicht natuerlich aus)
func _rohr() -> void:
	var rohr: Array = ROHR.duplicate()
	rohr[0] = FUSS + (ROHR[0] - FUSS) * GROSS   # Anfang am rechten Ende der Mauer
	var p := PackedVector2Array([rohr[0]])
	for i in range(1, rohr.size() - 1):   # nur die Knicke sind rund
		var m: Vector2 = rohr[i]
		var vor: Vector2 = m + (rohr[i - 1] - m).normalized() * 16.0
		var nach: Vector2 = m + (rohr[i + 1] - m).normalized() * 16.0
		for j in 7:
			p.append(vor.lerp(m, j / 6.0).lerp(m.lerp(nach, j / 6.0), j / 6.0))
	p.append(rohr.back())
	var stellen: Array = []   # [Punkt, Richtung] alle 34 Bildpunkte
	var rest := 20.0
	for i in p.size() - 1:
		var l: float = p[i].distance_to(p[i + 1])
		while rest < l:
			stellen.append([p[i].lerp(p[i + 1], rest / l), (p[i + 1] - p[i]) / l])
			rest += 34.0
		rest -= l
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var schatten := PackedVector2Array()
	for q in p:
		schatten.append(q + Vector2(9, 8))
	draw_polyline(schatten, Color(0.08, 0.12, 0.08, 0.3), 16.0, true)
	for i in range(1, stellen.size(), 2):   # Sockel: ein Betonklotz mit Deckflaeche
		var q: Vector2 = stellen[i][0] + Vector2(0, 5)
		_flaeche([q + Vector2(-13, 0), q + Vector2(1, 6), q + Vector2(1, 18), q + Vector2(-13, 12)], Color(0.55, 0.54, 0.50))
		_flaeche([q + Vector2(1, 6), q + Vector2(14, -1), q + Vector2(14, 11), q + Vector2(1, 18)], Color(0.70, 0.69, 0.63))
		_flaeche([q + Vector2(-13, 0), q + Vector2(0, -7), q + Vector2(14, -1), q + Vector2(1, 6)], Color(0.80, 0.78, 0.71))
	draw_polyline(p, RAND, 17.0, true)
	draw_polyline(p, Color(0.31, 0.39, 0.33), 14.0, true)
	for streifen in [[-1.5, 9.0, Color(0.47, 0.56, 0.47)], [-3.0, 5.0, Color(0.60, 0.69, 0.57)], [-4.0, 1.8, Color(0.78, 0.84, 0.72)]]:   # rund: Licht von links oben
		var s := PackedVector2Array()
		for i in p.size():
			var r: Vector2 = (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
			var quer := Vector2(-r.y, r.x)
			if quer.x + quer.y > 0.0:
				quer = -quer
			s.append(p[i] - quer * streifen[0])
		draw_polyline(s, streifen[2], streifen[1], true)
	for st in stellen:   # Flanschringe mit Nieten, dazwischen etwas Rost
		var r: Vector2 = st[1]
		var quer := Vector2(-r.y, r.x)
		var q: Vector2 = st[0]
		draw_line(q - quer * 10.0, q + quer * 10.0, RAND, 7.0)
		draw_line(q - quer * 9.0, q + quer * 9.0, Color(0.43, 0.52, 0.44), 4.5)
		for j in [-6.0, 0.0, 6.0]:
			draw_circle(q + quer * j, 1.0, RAND)
		if rng.randf() < 0.6:
			draw_line(q + r * 6.0 + quer * rng.randf_range(-3, 3), q + r * rng.randf_range(10, 18) + quer * rng.randf_range(-3, 3), Color(0.55, 0.36, 0.22, 0.6), 2.0)
	for i in range(1, stellen.size(), 2):   # Steine und Gras am Sockel, er steht nicht glatt auf der Wiese
		var q: Vector2 = stellen[i][0] + Vector2(0, 20)
		for seite in [-1.0, 1.0]:
			load("res://scripts/Hochalm.gd")._brocken(self, q + Vector2(seite * rng.randf_range(10, 16), rng.randf_range(-6, 2)), rng.randf_range(3.5, 6.5), rng)
		for j in 9:
			var g: Vector2 = q + Vector2(rng.randf_range(-19, 19), rng.randf_range(-3, 5))
			for h in 3:
				draw_line(g, g + Vector2((h - 1) * 2.5, -rng.randf_range(5, 11)), Color(0.40, 0.48, 0.24) if h != 1 else Color(0.58, 0.65, 0.33), 1.5, true)

func _flaeche(p: Array, farbe: Color, dick: float = 1.5) -> void:
	draw_colored_polygon(PackedVector2Array(p), farbe)
	p = p + [p[0]]
	draw_polyline(PackedVector2Array(p), RAND, dick, true)
