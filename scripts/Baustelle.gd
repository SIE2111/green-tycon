extends Node2D
# Baustelle auf der Karte (Wunsch des Nutzers 24.12.2026): Bauzaun aus Gittern rund um das Grundstueck und Staub,
# solange gebaut oder umgebaut wird. Nur Schmuck. Nullpunkt ist die untere Ecke des Grundstuecks.

const HOCH := 27.0
const RAND := 0.05            # so weit steht der Zaun innen (Kacheln)
const TAKT := 0.22            # Sekunden von Staubwolke zu Staubwolke (bei 3 x 3)
const LEBEN := 2.6
const STAHL := Color(0.62, 0.65, 0.68)
const NETZ := Color(0.78, 0.81, 0.84, 0.75)

enum { ZAUN_HINTEN, ZAUN_VORNE, STAUB }
var teil := ZAUN_VORNE
var g := 2.0                  # Breite und Tiefe in Kacheln
var tf := 2.0
var welt = null
var _wolken: Array = []       # [Ort, Tempo, Alter, Breite]
var _uhr := 0.0
static var _bild: Texture2D = null
var _st = preload("res://scripts/Strich.gd").new()

# x, y in Kacheln von der hinteren Ecke
func _ort(x: float, y: float) -> Vector2:
	return Vector2((x - g) - (y - tf), ((x - g) + (y - tf)) / 2.0) * 64.0

func _ready() -> void:
	set_process(teil == STAUB)
	if teil == STAUB:
		for i in 11:   # gleich Staub, nicht erst nach Sekunden
			_neu()
			_wolken[-1][2] = randf() * LEBEN

func _neu() -> void:
	# meist vorne am Boden, wo man ihn sieht
	var o: Vector2 = _ort(randf_range(0.15, 0.95) * g, tf * randf_range(0.75, 0.95)) if randf() < 0.5 else _ort(g * randf_range(0.75, 0.95), randf_range(0.15, 0.95) * tf)
	_wolken.append([o, Vector2(randf_range(-9.0, 14.0), -randf_range(9.0, 20.0)), 0.0, randf_range(80.0, 135.0)])

func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	for w in _wolken:
		w[0] += w[1] * d
		w[2] += d
	_wolken = _wolken.filter(func(w): return w[2] < LEBEN)
	_uhr += d
	if _uhr >= TAKT * 6.0 / (g + tf):
		_uhr = 0.0
		_neu()
	queue_redraw()

# Weiche helle Wolke aus mehreren runden Flecken
static func _staub_bild() -> Texture2D:
	var b := Image.create(96, 60, false, Image.FORMAT_RGBA8)
	var ballen := [Vector3(30, 36, 20), Vector3(50, 26, 22), Vector3(68, 36, 19), Vector3(48, 40, 18)]
	for x in 96:
		for y in 60:
			var a := 0.0
			for c in ballen:
				a = maxf(a, 1.0 - Vector2(x, y).distance_to(Vector2(c.x, c.y)) / c.z)
			b.set_pixel(x, y, Color(1, 1, 1, smoothstep(0.0, 0.75, a)))
	return ImageTexture.create_from_image(b)

func _draw() -> void:
	if teil == STAUB:
		if _bild == null:
			_bild = _staub_bild()
		for w in _wolken:
			var alt: float = w[2] / LEBEN
			var gr := Vector2(w[3], w[3] * 0.62) * lerpf(0.45, 1.0, alt)
			draw_texture_rect(_bild, Rect2(w[0] - gr / 2.0, gr), false, Color(0.93, 0.85, 0.70, 0.8 * minf(1.0, alt * 6.0) * (1.0 - alt * alt)))
		return
	var a := RAND
	if teil == ZAUN_HINTEN:
		_zaun(_ort(a, a), _ort(g - a, a), roundi(g * 2.0), -1)
		_zaun(_ort(a, a), _ort(a, tf - a), roundi(tf * 2.0), -1)
	else:
		_zaun(_ort(a, tf - a), _ort(g - a, tf - a), roundi(g * 2.0), roundi(g))   # hier faehrt der Laster hinein
		_zaun(_ort(g - a, a), _ort(g - a, tf - a), roundi(tf * 2.0), -1)
	_st.zeichne(self)

# Ein Gitter neben dem anderen; tor = dieses Feld ist eine rot-weisse Schranke (-1 = keins)
func _zaun(von: Vector2, bis: Vector2, n: int, tor: int) -> void:
	var oben := Vector2(0, -HOCH)
	for i in n:
		var p: Vector2 = von.lerp(bis, (i + 0.04) / n)
		var q: Vector2 = von.lerp(bis, (i + 0.96) / n)
		for f in [p, q]:   # Betonfuss
			_st.flaeche(PackedVector2Array([f + Vector2(-4, 0), f + Vector2(0, -2), f + Vector2(4, 0), f + Vector2(0, 2)]), Color(0.45, 0.44, 0.42))
		if i == tor:
			for s in 6:
				var u: Vector2 = p.lerp(q, s / 6.0)
				var v: Vector2 = p.lerp(q, (s + 1) / 6.0)
				_st.flaeche(PackedVector2Array([u + Vector2(0, -11), v + Vector2(0, -11), v + Vector2(0, -17), u + Vector2(0, -17)]), Color(0.83, 0.2, 0.15) if s % 2 == 0 else Color(0.96, 0.95, 0.92))
			for f in [p, q]:
				_st.linie(f, f + Vector2(0, -19), STAHL, 2.0, false)
			continue
		for s in range(1, 8):
			var u: Vector2 = p.lerp(q, s / 8.0)
			_st.linie(u + oben * 0.12, u + oben, NETZ, 0.7, false)
		for h in [0.34, 0.56, 0.78]:
			_st.linie(p + oben * h, q + oben * h, NETZ, 0.7, false)
		_st.linie(p + oben * 0.12, q + oben * 0.12, STAHL, 1.5, false)
		_st.linie(p + oben, q + oben, STAHL, 1.8, false)
		_st.linie(p, p + oben, STAHL, 1.8, false)
		_st.linie(q, q + oben, STAHL, 1.8, false)
