extends Node2D
# Stadt-Projekt „Staumauer und Wasserkraftwerk“ in der Schlucht (Wunsch des Nutzers 1.1.2027, ab 1988): Mauer vor dem oberen Wasserfall, dahinter der Stausee,
# Druckrohr zum Krafthaus am Fluss. Alle Punkte sind Punkte in schlucht.png. Gibt es das gemalte Bild schlucht_damm.png
# (docs/seilbahn_staumauer_bogen.md, gleich gross wie schlucht.png), liegt das darueber.
const BILD := "res://assets/landschaft/schlucht_damm.png"
const SEE := [Vector2(703, 212), Vector2(688, 200), Vector2(740, 185), Vector2(800, 184), Vector2(832, 160), Vector2(846, 122), Vector2(900, 130), Vector2(960, 122), Vector2(1000, 138), Vector2(1055, 115),
	Vector2(1110, 108), Vector2(1165, 124), Vector2(1140, 150), Vector2(1092, 164), Vector2(1108, 200), Vector2(1128, 230), Vector2(1080, 258), Vector2(1046, 276)]
const OBEN := [Vector2(703, 212), Vector2(886, 184), Vector2(1046, 276)]     # Bogen der Mauerkrone (Anfang, Zugpunkt, Ende)
const FUSS := [Vector2(796, 352), Vector2(880, 392), Vector2(1000, 382)]
const ROHR := [Vector2(1040, 318), Vector2(1030, 400), Vector2(985, 470), Vector2(905, 560), Vector2(850, 640), Vector2(806, 690)]
const HAUS := Vector2(762, 742)
const RAND := Color(0.16, 0.17, 0.18)

static func _bogen(b: Array, t: float) -> Vector2:
	return (b[0] as Vector2).lerp(b[1], t).lerp((b[1] as Vector2).lerp(b[2], t), t)

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

var teil := 1.0   # so weit ist der Bau: Die Mauer waechst, dann Krafthaus und Rohr, zum Schluss fuellt sich der See

func setze(t: float) -> void:
	if not is_equal_approx(t, teil):
		teil = t
		queue_redraw()

func _hoch(t: float) -> Vector2:
	return _bogen(FUSS, t).lerp(_bogen(OBEN, t), minf(1.0, teil / 0.9))

func _draw() -> void:
	if teil >= 1.0 and ResourceLoader.exists(BILD):
		draw_texture(load(BILD), Vector2.ZERO)
		return
	if teil >= 1.0:
		_see()
	_mauer()
	if teil > 0.6:
		_rohr()
	if teil > 0.4:
		_haus()

func _see() -> void:
	var p := PackedVector2Array()
	for i in SEE.size():   # weiches Ufer
		for j in 4:
			p.append((SEE[i] as Vector2).cubic_interpolate(SEE[(i + 1) % SEE.size()], SEE[posmod(i - 1, SEE.size())], SEE[(i + 2) % SEE.size()], j / 4.0))
	var f := PackedColorArray()
	for q in p:
		f.append(Color(0.47, 0.68, 0.73).lerp(Color(0.24, 0.49, 0.58), clampf((q.y - 110.0) / 130.0, 0.0, 1.0)))
	draw_polygon(p, f)
	p.append(p[0])
	draw_polyline(p, Color(0.55, 0.52, 0.45), 7.0)
	draw_polyline(p, RAND, 2.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 26:   # Wellen
		var q := Vector2(rng.randf_range(720, 1100), rng.randf_range(130, 235))
		var l: float = rng.randf_range(12, 34)
		if Geometry2D.is_point_in_polygon(q, p) and Geometry2D.is_point_in_polygon(q + Vector2(l, 0), p):
			draw_line(q, q + Vector2(l, 0), Color(0.85, 0.94, 0.96, 0.55), 2.0)

func _mauer() -> void:
	var n := 28
	for i in n:
		var a: float = i / float(n)
		var b: float = (i + 1) / float(n)
		var hell: float = 0.56 + 0.16 * sin(b * PI * 0.9)
		var oben := Color(hell, hell, hell * 0.97)
		draw_polygon([_hoch(a), _hoch(b), _bogen(FUSS, b), _bogen(FUSS, a)], [oben, oben, oben.darkened(0.3), oben.darkened(0.3)])
		if i % 4 == 0 and i > 0:
			draw_line(_hoch(a), _bogen(FUSS, a), Color(0.3, 0.3, 0.3, 0.45), 1.5)
	for h in [0.22, 0.42, 0.62, 0.82]:
		var fuge := PackedVector2Array()
		for i in n + 1:
			fuge.append(_hoch(i / float(n)).lerp(_bogen(FUSS, i / float(n)), h))
		draw_polyline(fuge, Color(0.3, 0.3, 0.3, 0.4), 1.5)
	var krone := PackedVector2Array()
	var hinten := PackedVector2Array()
	var fuss := PackedVector2Array()
	for i in n + 1:
		krone.append(_hoch(i / float(n)))
		hinten.append(krone[i] + Vector2(3, -13))
		fuss.append(_bogen(FUSS, i / float(n)))
	for i in n:
		draw_colored_polygon([krone[i], krone[i + 1], hinten[i + 1], hinten[i]], Color(0.78, 0.78, 0.75))
	draw_polyline(hinten, RAND, 2.5)
	draw_polyline(krone, RAND, 3.0)
	draw_polyline(fuss, RAND, 3.0)
	draw_line(krone[0], fuss[0], RAND, 3.0)
	draw_line(krone[n], fuss[n], RAND, 3.0)
	for i in range(0, n + 1, 2):   # Gelaender
		draw_line(krone[i], krone[i] + Vector2(0, -9), RAND, 1.5)
	var hand := PackedVector2Array()
	for k in krone:
		hand.append(k + Vector2(0, -9))
	draw_polyline(hand, RAND, 1.5)
	var rng := RandomNumberGenerator.new()   # Felsbrocken am Fuss
	rng.seed = 3
	for i in 15:
		var o: Vector2 = _bogen(FUSS, clampf(i / 14.0, 0.0, 1.0)) + Vector2(0, rng.randf_range(-3, 6))
		load("res://scripts/Hochalm.gd")._brocken(self, o, rng.randf_range(9, 16), rng)
	if teil < 1.0:
		return
	# unten bleibt immer Wasser im Bach (Restwasser), damit die Fische leben koennen
	var loch: Vector2 = _bogen(OBEN, 0.62).lerp(_bogen(FUSS, 0.62), 0.78)
	draw_circle(loch, 9.0, RAND)
	draw_colored_polygon([loch + Vector2(-6, 0), loch + Vector2(6, 0), loch + Vector2(-14, 40), loch + Vector2(-46, 44)], Color(0.9, 0.96, 0.98, 0.92))

func _rohr() -> void:
	var p := PackedVector2Array()
	for i in ROHR.size() - 1:
		for j in 8:
			p.append((ROHR[i] as Vector2).cubic_interpolate(ROHR[i + 1], ROHR[maxi(0, i - 1)], ROHR[mini(ROHR.size() - 1, i + 2)], j / 8.0))
	p.append(ROHR.back())
	for i in range(3, p.size(), 6):   # Sockel
		draw_rect(Rect2(p[i] + Vector2(-13, 2), Vector2(26, 12)), RAND)
		draw_rect(Rect2(p[i] + Vector2(-11, 3), Vector2(22, 9)), Color(0.66, 0.66, 0.63))
	draw_polyline(p, RAND, 19.0)
	draw_polyline(p, Color(0.42, 0.53, 0.50), 15.0)
	var glanz := PackedVector2Array()
	for q in p:
		glanz.append(q + Vector2(-3, -3))
	draw_polyline(glanz, Color(0.64, 0.75, 0.71), 4.0)

func _haus() -> void:
	var r := Vector2(74, -37)    # Kante nach rechts hinten
	var l := Vector2(-52, -26)   # Kante nach links hinten
	var h := Vector2(0, -50)
	var v: Vector2 = HAUS
	draw_colored_polygon([v + Vector2(0, 8), v + r * 1.1 + Vector2(6, 4), v + r * 1.1 + l * 1.1, v + l * 1.1 + Vector2(-8, 4)], Color(0.6, 0.6, 0.56))
	_flaeche([v, v + r, v + r + h, v + h], Color(0.93, 0.89, 0.79))
	_flaeche([v, v + l, v + l + h, v + h], Color(0.76, 0.71, 0.61))
	for i in 3:   # hohe Fenster der Turbinenhalle
		var a: Vector2 = v + r * (0.14 + i * 0.3)
		_flaeche([a + h * 0.25, a + r * 0.17 + h * 0.25, a + r * 0.17 + h * 0.82, a + h * 0.82], Color(0.45, 0.68, 0.78), 1.5)
	_flaeche([v + l * 0.28, v + l * 0.72, v + l * 0.72 + h * 0.62, v + l * 0.28 + h * 0.62], Color(0.25, 0.42, 0.38), 1.5)
	var ue := 1.12
	var mitte: Vector2 = v + (r + l) / 2.0
	var k := func(p: Vector2) -> Vector2: return mitte + (p - mitte) * ue + h
	var first: Vector2 = Vector2(0, -26)
	var f1: Vector2 = k.call(v + l / 2.0) + first
	var f2: Vector2 = k.call(v + l / 2.0 + r) + first
	_flaeche([k.call(v + l), k.call(v + l + r), f2, f1], Color(0.52, 0.28, 0.22))
	_flaeche([k.call(v), k.call(v + r), f2, f1], Color(0.70, 0.37, 0.27))
	_flaeche([k.call(v), f1, k.call(v + l)], Color(0.76, 0.71, 0.61))

func _flaeche(p: Array, farbe: Color, dick: float = 2.5) -> void:
	draw_colored_polygon(PackedVector2Array(p), farbe)
	p = p + [p[0]]
	draw_polyline(PackedVector2Array(p), RAND, dick)
