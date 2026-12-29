extends RefCounted
# Sammelt viele Striche und Flaechen und zeichnet sie auf einmal (29.12.2026, damit das Spiel nicht ruckelt):
# Jeder draw_line ist sonst ein eigener Auftrag an die Grafikkarte, allein die Gleise brauchten 3.400.
# So: var s = Strich.new(); s.linie(...); s.flaeche(...); s.zeichne(self) in _draw. Die Reihenfolge bleibt.

var _p := PackedVector2Array()
var _f := PackedColorArray()
var _i := PackedInt32Array()

func flaeche(ecken: PackedVector2Array, farbe: Color) -> void:   # Viereck oder anderes gewoelbtes Vieleck
	var n: int = _p.size()
	_p.append_array(ecken)
	for e in ecken.size():
		_f.append(farbe)
	for e in range(1, ecken.size() - 1):
		_i.append_array([n, n + e, n + e + 1])

# Mit weichem Rand, wie draw_line mit antialiased
func linie(a: Vector2, b: Vector2, farbe: Color, breite: float, weich := true) -> void:
	zug(PackedVector2Array([a, b]), farbe, breite, weich)

func zug(punkte: PackedVector2Array, farbe: Color, breite: float, weich := true) -> void:
	if punkte.size() < 2:
		return
	var abst: Array = [breite / 2.0, -breite / 2.0]
	var klar := Color(farbe, 0.0)
	var farben: Array = [farbe, farbe]
	if weich:
		abst = [breite / 2.0 + 1.0, breite / 2.0 - 0.25, -breite / 2.0 + 0.25, -breite / 2.0 - 1.0]
		farben = [klar, farbe, farbe, klar]
	var m: int = abst.size()
	var n: int = _p.size()
	for i in punkte.size():
		var vor: Vector2 = (punkte[i] - punkte[maxi(i - 1, 0)]).normalized()
		var nach: Vector2 = (punkte[mini(i + 1, punkte.size() - 1)] - punkte[i]).normalized()
		var r: Vector2 = (vor + nach).normalized()
		var q := Vector2(-r.y, r.x) / maxf(r.dot(nach if i == 0 else vor), 0.5)
		for j in m:
			_p.append(punkte[i] + q * abst[j])
			_f.append(farben[j])
		if i > 0:
			var o: int = n + i * m
			for j in m - 1:
				_i.append_array([o - m + j, o + j, o + j + 1, o - m + j, o + j + 1, o - m + j + 1])

func kreis(mitte: Vector2, r: float, farbe: Color) -> void:
	var e := PackedVector2Array()
	for i in 14:
		e.append(mitte + Vector2.from_angle(TAU * i / 14.0) * r)
	flaeche(e, farbe)

func viele(paare: PackedVector2Array, farbe: Color, breite: float) -> void:   # wie draw_multiline
	for i in range(0, paare.size() - 1, 2):
		var q: Vector2 = (paare[i + 1] - paare[i]).orthogonal().normalized() * breite / 2.0
		flaeche(PackedVector2Array([paare[i] + q, paare[i + 1] + q, paare[i + 1] - q, paare[i] - q]), farbe)

func zeichne(ziel: CanvasItem) -> void:
	if not _i.is_empty():
		RenderingServer.canvas_item_add_triangle_array(ziel.get_canvas_item(), _i, _p, _f)
	_p.clear()
	_f.clear()
	_i.clear()
