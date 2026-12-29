extends Node2D
# Enten, die auf Teichen herumschwimmen (Wunsch des Nutzers 29.12.2026), nur Schmuck. Haengt am Bild des Teichs;
# die Schwimmpunkte sucht tools/enten.py im Bild (EntenWege.gd). Stehen bleiben sie nie lange.

const EntenWege = preload("res://scripts/EntenWege.gd")
const ZAHL := {"auwald": 7, "froschteich": 3, "see": 6, "teich": 2}
const BREIT := 13.0      # Bildpunkte auf der Karte
const TEMPO := 9.0       # Bildpunkte je Sekunde
static var _bilder: Array = []

var id := ""
var welt = null
var _enten: Array = []   # {von, nach, weg, tempo, pause, bild, links, uhr}

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if _bilder.is_empty():
		for i in [1, 2, 3]:
			_bilder.append(load("res://assets/tiere/ente_%d.png" % i))
	var n: int = EntenWege.WEGE[id][0].size()
	var mehr: int = 2 if id == "teich" and get_parent().scale.x * get_parent().texture.get_width() > 260.0 else 0   # der See im Unipark
	for i in int(ZAHL[id]) + mehr:
		var p: int = (i * 7 + randi() % 3) % n
		_enten.append({"von": p, "nach": p, "weg": 1.0, "tempo": randf_range(0.8, 1.25), "pause": 0.0, "bild": i % 3, "links": i % 2 == 0, "uhr": randf() * 9.0})

func _ort(nr: int) -> Vector2:
	var s: Sprite2D = get_parent()
	return s.offset + EntenWege.WEGE[id][0][nr] * s.texture.get_size()

func _process(delta: float) -> void:
	if welt.verkehr != null and not welt.verkehr.zu_sehen(welt.verkehr.to_local(global_position)):
		return
	var mass: float = maxf(0.01, get_parent().scale.x)
	for e in _enten:
		e["uhr"] += delta
		if e["pause"] > 0.0:
			e["pause"] -= delta
			continue
		var a: Vector2 = _ort(e["von"])
		var b: Vector2 = _ort(e["nach"])
		e["weg"] += delta * TEMPO * e["tempo"] / mass / maxf(1.0, a.distance_to(b))
		if e["weg"] >= 1.0:
			var wahl: Array = EntenWege.WEGE[id][1][e["nach"]].filter(func(x): return x != e["von"])
			if wahl.is_empty():
				wahl = [e["von"]]
			e["von"] = e["nach"]
			e["nach"] = wahl.pick_random()
			e["weg"] = 0.0
			e["links"] = _ort(e["nach"]).x < _ort(e["von"]).x
			if randf() < 0.2:
				e["pause"] = randf_range(0.5, 1.5)
	queue_redraw()

func _draw() -> void:
	var s: Sprite2D = get_parent()
	var mass: float = maxf(0.01, s.scale.x)
	var l: Array = _enten.map(func(e): return [_ort(e["von"]).lerp(_ort(e["nach"]), e["weg"]), e])
	l.sort_custom(func(x, y): return x[0].y < y[0].y)
	for x in l:
		var e: Dictionary = x[1]
		var t: Texture2D = _bilder[e["bild"]]
		var g := Vector2(BREIT, BREIT * t.get_height() / t.get_width())
		var hin: float = 1.0 if e["links"] else -1.0
		if s.flip_h:
			hin = -hin
		# leichtes Wippen auf dem Wasser, dahinter zwei kleine Wellen
		draw_set_transform(x[0], 0.0, Vector2(hin, 1.0) / mass)
		if e["pause"] <= 0.0:
			for i in 2:
				var w: float = fmod(e["uhr"] * 0.9 + i * 0.5, 1.0)
				var m := Vector2(BREIT * (0.35 + w * 0.6), 0.5)
				var r: float = 1.2 + w * 2.2
				for q in [-1.0, 1.0]:   # zwei Striche statt eines Bogens, das ist viel schneller
					draw_line(m + Vector2(r, 0), m + Vector2(r * 0.4, r * 0.93 * q), Color(1, 1, 1, 0.55 * (1.0 - w)), 0.6)
		draw_set_transform(x[0], sin(e["uhr"] * 2.6) * 0.05 * hin, Vector2(hin, 1.0) / mass)
		draw_texture_rect(t, Rect2(-g.x / 2.0, -g.y + 1.0 + sin(e["uhr"] * 3.1) * 0.4, g.x, g.y), false)
