extends Node2D
# Stadt-Projekt „Staumauer und Wasserkraftwerk“ in der Schlucht (Wunsch des Nutzers 1.1.2027, ab 1988): Mauer vor dem oberen Wasserfall, dahinter der Stausee,
# Druckrohr zum Krafthaus am Fluss. Alle Punkte sind Punkte in schlucht.png. Mauer und Krafthaus sind gemalt, See und Rohr gezeichnet.
const MAUER := preload("res://assets/landschaft/staumauer.png")           # Bogen SW3, `python tools/staumauer_schneiden.py`
const KRAFTHAUS := preload("res://assets/landschaft/kraftwerk_haus.png")
const BRUECKE := preload("res://assets/landschaft/schlucht_bruecke.png")  # die Haengebruecke liegt vor der Mauer
const MAUER_ORT := Vector2(677, 184)
const MAUER_MASS := 0.46
const HAUS := Vector2(800, 752)      # Mitte unten des Krafthauses
const HAUS_MASS := 0.28
const SEE := [Vector2(700, 201), Vector2(755, 201), Vector2(824, 209), Vector2(898, 230), Vector2(971, 267), Vector2(1027, 308), Vector2(1075, 275), Vector2(1128, 230), Vector2(1108, 200), Vector2(1092, 164),
	Vector2(1140, 150), Vector2(1165, 124), Vector2(1110, 108), Vector2(1055, 115), Vector2(1000, 138), Vector2(960, 122), Vector2(900, 130), Vector2(846, 122), Vector2(832, 160), Vector2(800, 184), Vector2(740, 185)]
const ROHR := [Vector2(1038, 322), Vector2(1030, 400), Vector2(988, 470), Vector2(938, 552), Vector2(915, 625), Vector2(884, 660)]
const RAND := Color(0.16, 0.17, 0.18)

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

var teil := 1.0   # so weit ist der Bau: Die Mauer waechst, dann Krafthaus und Rohr, zum Schluss fuellt sich der See

func setze(t: float) -> void:
	if not is_equal_approx(t, teil):
		teil = t
		queue_redraw()

func _draw() -> void:
	if teil >= 1.0:
		_see()
	var g: Vector2 = MAUER.get_size()
	var h: float = g.y * clampf(teil / 0.9, 0.05, 1.0)   # die Mauer waechst von unten
	draw_texture_rect_region(MAUER, Rect2(MAUER_ORT + Vector2(0, g.y - h) * MAUER_MASS, Vector2(g.x, h) * MAUER_MASS), Rect2(0, g.y - h, g.x, h))
	draw_texture(BRUECKE, Vector2.ZERO)
	if teil > 0.6:
		_rohr()
	if teil > 0.4:
		var m: Vector2 = KRAFTHAUS.get_size() * HAUS_MASS
		draw_texture_rect(KRAFTHAUS, Rect2(HAUS - Vector2(m.x / 2.0, m.y), m), false)

func _see() -> void:
	var p := PackedVector2Array()
	for i in SEE.size():   # weiches Ufer
		for j in 4:
			p.append((SEE[i] as Vector2).cubic_interpolate(SEE[(i + 1) % SEE.size()], SEE[posmod(i - 1, SEE.size())], SEE[(i + 2) % SEE.size()], j / 4.0))
	var f := PackedColorArray()
	for q in p:
		f.append(Color(0.52, 0.72, 0.76).lerp(Color(0.28, 0.50, 0.58), clampf((q.y - 110.0) / 150.0, 0.0, 1.0)))
	draw_polygon(p, f)
	var ufer := p.slice(20)
	ufer.append(p[0])
	draw_polyline(ufer, Color(0.55, 0.52, 0.45), 6.0)
	draw_polyline(ufer, RAND, 1.5)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 30:   # Wellen
		var q := Vector2(rng.randf_range(720, 1100), rng.randf_range(130, 260))
		var l: float = rng.randf_range(10, 28)
		if Geometry2D.is_point_in_polygon(q, p) and Geometry2D.is_point_in_polygon(q + Vector2(l, 0), p):
			draw_line(q, q + Vector2(l, 0), Color(0.88, 0.95, 0.97, 0.55), 1.5)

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
