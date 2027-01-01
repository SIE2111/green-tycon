extends Node2D
# Kletterer an einer Felswand (Hochalm, seit 1.1.2027 auch am Gipfel des grossen Bergs): je Route eine Person, die
# sich hochzieht, und unten eine, die sie sichert. Die Punkte sind Punkte der Karte: [Start, oben, Sicherung].

const BILD := "res://assets/verkehr/%s.png"
const FARBEN := [[Color(0.85, 0.2, 0.18), Color(0.2, 0.68, 0.68), Color(0.45, 0.45, 0.48)], [Color(0.95, 0.8, 0.2), Color(0.95, 0.52, 0.18), Color(0.2, 0.26, 0.45)],
	[Color(0.2, 0.4, 0.8), Color(0.6, 0.8, 0.5), Color(0.45, 0.32, 0.22)], [Color(0.95, 0.5, 0.15), Color(0.5, 0.35, 0.65), Color(0.15, 0.15, 0.18)]]
const MENSCH := 46.0   # groesser als in der Stadt, sonst sieht man sie an der grossen Wand kaum (31.12.2026)

var routen: Array = []
var _wer: Array = []          # {f: wie weit oben, warten, t}
var _bilder: Dictionary = {}

func _init(r: Array) -> void:
	setze(r)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for n in ["kletter_1", "kletter_2", "kletter_3", "sichern"]:
		for i in [1, 2]:
			var pfad: String = BILD % ("%s_%d" % [n, i])
			if ResourceLoader.exists(pfad):
				_bilder["%s_%d" % [n, i]] = load(pfad)

func setze(r: Array) -> void:
	routen = r
	_wer = r.map(func(_i): return {"f": randf(), "warten": 0.0, "t": randf()})
	queue_redraw()

func lauf(delta: float) -> void:
	for l in _wer:
		l["t"] += delta
		if l["warten"] > 0.0:
			l["warten"] -= delta
			if l["warten"] <= 0.0:
				l["f"] = 0.0
			continue
		l["f"] += delta * (0.018 if fmod(l["t"], 1.6) < 1.0 else 0.004)   # greifen, hochziehen
		if l["f"] >= 1.0:   # oben angekommen: geht ueber die Alm weg
			l["warten"] = randf_range(6.0, 14.0)
	queue_redraw()

func _draw() -> void:
	for i in routen.size():
		var a: Vector2 = routen[i][0]
		var b: Vector2 = routen[i][1]
		var unten: Vector2 = routen[i][2]
		var l: Dictionary = _wer[i]
		var zieht: bool = fmod(l["t"], 3.2) < 1.6
		var hand: Vector2 = unten + Vector2(0, -MENSCH * 0.55)
		if l["warten"] > 0.0:
			_mensch("sichern", 1, unten, 3, false)
			continue
		var p: Vector2 = a.lerp(b, l["f"]) + Vector2(sin(l["f"] * 19.0) * 7.0, 0)
		draw_line(b, p + Vector2(0, -MENSCH * 0.5), Color(0.9, 0.85, 0.7, 0.9), 2.2)   # Seil: oben umgelenkt, unten gesichert
		draw_line(b, hand, Color(0.9, 0.85, 0.7, 0.75), 2.2)
		_mensch("sichern", 1 if zieht else 2, unten, 3, false)
		_mensch("kletter_%d" % (i % 3 + 1), 1 if zieht else 2, p, i % 3, true)

func _mensch(wer: String, pose: int, fuss: Vector2, farbe: int, klettert: bool) -> void:
	var tex: Texture2D = _bilder.get("%s_%d" % [wer, pose])
	if tex != null:   # alle Bilder haben denselben Massstab: 200 Punkte = aufrecht
		var g: Vector2 = tex.get_size() * MENSCH / 200.0
		draw_texture_rect(tex, Rect2(fuss - Vector2(g.x / 2.0, g.y), g), false)
		return
	var f: Array = FARBEN[farbe]
	var s: float = 1.0 if pose == 1 else -1.0
	var haut := Color(0.9, 0.72, 0.58)
	var huefte: Vector2 = fuss + Vector2(0, -12)
	var schulter: Vector2 = fuss + Vector2(0, -21)
	if klettert:
		draw_line(huefte, fuss + Vector2(-3 * s, 0), f[2], 3.5)
		draw_line(huefte, huefte + Vector2(6 * s, 2), f[2], 3.5)
		draw_line(huefte + Vector2(6 * s, 2), huefte + Vector2(4 * s, 7), f[2], 3.0)
		draw_line(schulter, schulter + Vector2(-5 * s, -11), haut, 2.6)
		draw_line(schulter, schulter + Vector2(7 * s, -3), haut, 2.6)
	else:
		draw_line(huefte, fuss + Vector2(-3, 0), f[2], 3.5)
		draw_line(huefte, fuss + Vector2(3, 0), f[2], 3.5)
		draw_line(schulter, schulter + Vector2(5, 4 + s), haut, 2.6)
	draw_line(huefte, schulter, f[1], 8.0)
	draw_circle(schulter + Vector2(0, -6), 4.2, haut)
	draw_circle(schulter + Vector2(0, -7.5), 4.4, f[0])
