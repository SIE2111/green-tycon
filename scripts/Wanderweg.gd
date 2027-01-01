extends Node2D
# Selbst gemalte Wanderwege (Wunsch des Nutzers 1.1.2027), auch ueber die Berge: schmaler Pfad von Feld zu Feld
# mit der rot-weiss-roten Markierung der Alpen. Im Flachland liegt er am Boden, am Berg ueber dem Bergbild.

var welt = null
var am_berg := false

func _ready() -> void:
	draw.connect(_zeichne)

static func im_berg(w, k: Vector2i) -> bool:
	return k.y < w.Berg.ort.y + w.Berg.GROESSE and k.x >= w.Berg.ort.x - 6

func _nachbarn(k: Vector2i) -> Array:   # schraeg nur, wenn es nicht auch ueber Eck geht
	var felder: Dictionary = welt.wanderwege
	return [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1), Vector2i(-1, 1)].filter(func(d):
		return felder.has(k + d) and not (d.x != 0 and d.y != 0 and (felder.has(k + Vector2i(d.x, 0)) or felder.has(k + Vector2i(0, d.y))))).map(func(d): return k + d)

func _mitte(k: Vector2i) -> Vector2:
	return welt.iso(Vector2(k) + Vector2(0.5, 0.5)) - position

func _ort(k: Vector2i) -> Vector2:   # zwischen zwei Nachbarn geglaettet, sonst laeuft der Weg in Stufen
	var n: Array = _nachbarn(k)
	if n.size() != 2:
		return _mitte(k)
	return _mitte(k) * 0.5 + (_mitte(n[0]) + _mitte(n[1])) * 0.25

func _zeichne() -> void:
	var felder: Dictionary = welt.wanderwege
	var linien: Array = []
	for k in felder:
		if im_berg(welt, k) != am_berg:
			continue
		var n: Array = _nachbarn(k)
		for e in n:
			if e.x > k.x or (e.x == k.x and e.y > k.y):   # jede Verbindung nur einmal
				linien.append([_ort(k), _ort(e)])
		if n.is_empty():
			linien.append([_ort(k) - Vector2(14, 0), _ort(k) + Vector2(14, 0)])
	for stil in [[11.0, Color(0.36, 0.27, 0.16, 0.85)], [7.0, Color(0.86, 0.74, 0.52)]]:
		for l in linien:
			draw_line(l[0], l[1], stil[1], stil[0])
			draw_circle(l[0], stil[0] / 2.0, stil[1])
			draw_circle(l[1], stil[0] / 2.0, stil[1])
	for k in felder:
		if im_berg(welt, k) != am_berg or posmod(hash(k), 4) != 0:
			continue
		var p: Vector2 = _ort(k) + Vector2(11, -13)
		draw_rect(Rect2(p - Vector2(6, 5), Vector2(12, 10)), Color(0.32, 0.22, 0.14))
		for i in 3:
			draw_rect(Rect2(p + Vector2(-5, -4 + i * 2.7), Vector2(10, 2.7)), Color(0.97, 0.97, 0.94) if i == 1 else Color(0.82, 0.14, 0.12))
