extends RefCounted
# Kiesbett unter allen Gleisen (Wunsch des Nutzers 30.12.2026): ein Streifen Steine mit losem Rand (assets/boden/kiesbett.png,
# `python tools/kiesbett.py`). Wo eine Strasse kreuzt, liegen statt Kies Bretter zwischen den Schienen.
# So: Kiesbett.vorbereiten(self) einmal, dann in _draw k.strecke(...) und k.zeichne(self). Alles auf einmal, wie Strich.gd.

const BILD := preload("res://assets/boden/kiesbett.png")
const HALB := 0.5          # halbe Breite des Streifens in Kacheln (die Steine liegen dicht bis 0,4)
const LANG := 4.0          # so viele Kacheln ist das Bild lang
# Farben aller Gleise, so hell wie das gemalte Gleis am alten Bahnhof (Wunsch des Nutzers 1.1.2027)
const SCHWELLE_RAND := Color(0.32, 0.23, 0.15)
const SCHWELLE := Color(0.68, 0.52, 0.35)
const SCHIENE := Color(0.33, 0.32, 0.32)
const SCHIENE_GLANZ := Color(0.80, 0.80, 0.79)
const BRETT := 0.34
const HOLZ := Color(0.64, 0.52, 0.38)
const FUGE := Color(0.43, 0.33, 0.23)

var _p := PackedVector2Array()
var _uv := PackedVector2Array()
var _i := PackedInt32Array()
var _bretter: Array = []

static func vorbereiten(ziel: CanvasItem) -> void:
	ziel.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	ziel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

# Liegt hier eine Strasse? Dann keine Steine und keine Schwellen
static func uebergang(welt, p: Vector2) -> bool:
	var k := Vector2i(p.floor())
	return welt.strassen.has(k) and not welt.kreuz_felder.has(k)   # Ueber- oder Unterfuehrung: keine Bretter

# linie in Kachel-Koordinaten; ohne(p) = true laesst ein Stueck aus (Bruecke)
func strecke(welt, linie: Array, rund := false, ohne := Callable()) -> void:
	var n: int = linie.size()
	var u: float = 0.0
	if n > 1:   # gerade Stuecke schliessen aneinander an
		u = floorf(linie[0].x + linie[0].y + 0.01)
	for i in (n if rund else n - 1):
		var a: Vector2 = linie[i]
		var b: Vector2 = linie[(i + 1) % n]
		var lang: float = a.distance_to(b)
		if lang < 0.001:
			continue
		var qa: Vector2 = _quer(linie, i, rund)
		var qb: Vector2 = _quer(linie, (i + 1) % n, rund)
		var t0 := 0.0
		for t1 in _schnitte(a, b):
			var m: Vector2 = a.lerp(b, (t0 + t1) / 2.0)
			if t1 - t0 > 0.0001 and not (ohne.is_valid() and ohne.call(m)):
				var va: Vector2 = a.lerp(b, t0)
				var vb: Vector2 = a.lerp(b, t1)
				var ra: Vector2 = qa.lerp(qb, t0)
				var rb: Vector2 = qa.lerp(qb, t1)
				if uebergang(welt, m):
					_bretter.append(PackedVector2Array([welt.iso(va + ra * BRETT), welt.iso(vb + rb * BRETT), welt.iso(vb - rb * BRETT), welt.iso(va - ra * BRETT)]))
				else:
					_viereck(welt, va, vb, ra * HALB, rb * HALB, (u + lang * t0) / LANG, (u + lang * t1) / LANG)
			t0 = t1
		u += lang

func _viereck(welt, a: Vector2, b: Vector2, qa: Vector2, qb: Vector2, u0: float, u1: float) -> void:
	var o: int = _p.size()
	_p.append_array([welt.iso(a + qa), welt.iso(b + qb), welt.iso(b - qb), welt.iso(a - qa)])
	_uv.append_array([Vector2(u0, 0.0), Vector2(u1, 0.0), Vector2(u1, 1.0), Vector2(u0, 1.0)])
	_i.append_array([o, o + 1, o + 2, o, o + 2, o + 3])

func _quer(linie: Array, i: int, rund: bool) -> Vector2:
	var n: int = linie.size()
	var vor: Vector2 = linie[(i + n - 1) % n] if rund else linie[maxi(i - 1, 0)]
	var nach: Vector2 = linie[(i + 1) % n] if rund else linie[mini(i + 1, n - 1)]
	return (nach - vor).normalized().orthogonal()

# Wo die Strecke in die naechste Kachel kommt (Anteile von 0 bis 1), damit Bretter genau auf der Strasse liegen
func _schnitte(a: Vector2, b: Vector2) -> Array:
	var l: Array = [1.0]
	for achse in 2:
		var von: float = minf(a[achse], b[achse])
		var bis: float = maxf(a[achse], b[achse])
		for g in range(ceili(von + 0.001), ceili(bis - 0.001)):
			l.append((g - a[achse]) / (b[achse] - a[achse]))
	l.sort()
	return l

func zeichne(ziel: CanvasItem) -> void:
	if not _i.is_empty():
		RenderingServer.canvas_item_add_triangle_array(ziel.get_canvas_item(), _i, _p, PackedColorArray([Color.WHITE]), _uv, PackedInt32Array(), PackedFloat32Array(), BILD.get_rid())
	if not _bretter.is_empty():
		var st = preload("res://scripts/Strich.gd").new()
		for b in _bretter:
			st.flaeche(b, HOLZ)
			for i in range(1, 6):   # Fugen zwischen den Brettern
				st.linie(b[0].lerp(b[3], i / 6.0), b[1].lerp(b[2], i / 6.0), FUGE, 1.2)
		st.zeichne(ziel)
	_p.clear()
	_uv.clear()
	_i.clear()
	_bretter.clear()
