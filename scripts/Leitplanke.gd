extends Node2D
# Leitplanke aussen an einer engen Kurve (TileWorld._planken_neu). In kurzen Stuecken, damit Autos richtig davor oder dahinter fahren.

const R := 0.955           # Abstand vom Mittelpunkt der Kurve, am Rand des Gehsteigs
const STUECKE := 6
const HOCH := 13.0

var _p: Array = []         # Punkte entlang des Stuecks, von der eigenen Mitte aus

static func stelle_auf(welt, k: Vector2i, l: Array) -> Array:
	var a := Vector2(l[0])
	var b := Vector2(l[1])
	var c: Vector2 = Vector2(k) + Vector2(0.5, 0.5) + (a + b) * 0.5
	var knoten: Array = []
	for i in STUECKE:
		var punkte: Array = []
		for j in 4:
			var w: float = PI / 2.0 * (i + j / 3.0) / STUECKE
			punkte.append(welt.iso(c - (b * cos(w) + a * sin(w)) * R))
		var n = new()
		n.position = (punkte[0] + punkte[3]) / 2.0
		n._p = punkte.map(func(p): return p - n.position)
		welt._ebene.add_child(n)
		knoten.append(n)
	return knoten

func _draw() -> void:
	for i in [0, 3] if _p[0].x < _p[3].x else [3, 0]:   # Pfosten
		draw_rect(Rect2(_p[i] + Vector2(-1.2, -HOCH + 2.0), Vector2(2.4, HOCH - 1.0)), Color(0.42, 0.44, 0.47))
	for s in [[0.0, 6.0, Color(0.45, 0.48, 0.52)], [0.6, 2.0, Color(0.86, 0.88, 0.9)], [3.4, 1.8, Color(0.76, 0.79, 0.82)]]:
		for i in 3:
			var o := Vector2(0, -HOCH + float(s[0]))
			draw_primitive(PackedVector2Array([_p[i] + o, _p[i + 1] + o, _p[i + 1] + o + Vector2(0, s[1]), _p[i] + o + Vector2(0, s[1])]),
				PackedColorArray([s[2], s[2], s[2], s[2]]), PackedVector2Array())
