extends Node2D
# Leben am Fluss nach dem Projekt "Der Fluss lebt wieder" (Auftraege.gd): Schilf mit Blumen, Kiesbank
# oder ein Fisch, der ab und zu aus dem Wasser springt. Nur Schmuck.

const FISCHE := ["forelle", "aesche", "barbe", "lachs", "hecht", "barsch", "rotauge", "aal"]   # assets/fluss/<id>.png, docs/fische_bogen.md
const FISCH_LANG := 46.0
const SPRUNG := 1.1        # Sekunden in der Luft

var art := "schilf"
var zufall := 0
var welt = null
var orte: Array = []       # Kacheln, in denen der Fisch springen darf
var uhr := 0.0
var bild: Texture2D = null   # gemalter Fisch; ohne Bild einfache Formen

func _ready() -> void:
	_neuer_fisch()
	set_process(art == "fisch")
	uhr = -2.0 - zufall * 1.7

func _process(d: float) -> void:
	uhr += d
	if uhr > SPRUNG + 0.6:
		uhr = -randf_range(2.0, 6.0)
		_neuer_fisch()
		if not orte.is_empty():
			position = welt.iso(Vector2(orte[randi() % orte.size()]) + Vector2(0.5, 0.5))
	if uhr > -0.1:
		queue_redraw()

# Jeder Sprung zeigt eine andere Art
func _neuer_fisch() -> void:
	if art != "fisch":
		return
	var da: Array = FISCHE.filter(func(f): return ResourceLoader.exists("res://assets/fluss/%s.png" % f))
	bild = load("res://assets/fluss/%s.png" % da[randi() % da.size()]) if not da.is_empty() else null

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = zufall
	match art:
		"schilf":
			for i in 9:
				var x: float = rng.randf_range(-20.0, 20.0)
				var h: float = rng.randf_range(20.0, 40.0)
				var spitze := Vector2(x + rng.randf_range(-7.0, 7.0), -h)
				draw_line(Vector2(x, rng.randf_range(-3.0, 4.0)), spitze, Color(0.30 + rng.randf() * 0.15, 0.55, 0.22), 2.6, true)
				if i % 3 == 0:
					draw_line(spitze, spitze + Vector2(0, 11), Color(0.42, 0.26, 0.12), 5.0, true)
			for i in 3:
				var p := Vector2(rng.randf_range(-24.0, 24.0), rng.randf_range(-8.0, 5.0))
				draw_circle(p, 3.6, [Color(0.95, 0.8, 0.2), Color(0.75, 0.45, 0.85), Color(0.98, 0.98, 0.95)][rng.randi() % 3])
				draw_circle(p, 1.4, Color(0.9, 0.55, 0.1))
		"kies":
			for i in 14:
				var g: float = rng.randf_range(0.55, 0.8)
				draw_set_transform(Vector2(rng.randf_range(-26.0, 26.0), rng.randf_range(-9.0, 9.0)), 0.0, Vector2(1.0, 0.6))
				draw_circle(Vector2.ZERO, rng.randf_range(3.0, 6.0), Color(g, g * 0.97, g * 0.88))
			draw_set_transform(Vector2.ZERO)
		"fisch":
			if uhr < 0.0:
				return
			var t: float = uhr / SPRUNG
			if t < 1.0:
				var p := Vector2(lerpf(-26.0, 26.0, t), -42.0 * 4.0 * t * (1.0 - t))
				draw_set_transform(p, atan2(-42.0 * 4.0 * (1.0 - 2.0 * t), 52.0))
				if bild != null:
					var g: Vector2 = bild.get_size() * FISCH_LANG / bild.get_width()
					draw_texture_rect(bild, Rect2(-g / 2.0, g), false)
					draw_set_transform(Vector2.ZERO)
				else:
					_einfacher_fisch()
			for s in [[0.0, -26.0], [1.0, 26.0]]:   # Ringe beim Heraus- und Hineinspringen
				var a: float = (uhr - float(s[0]) * SPRUNG) / 0.6
				if a > 0.0 and a < 1.0:
					draw_set_transform(Vector2(s[1], 0), 0.0, Vector2(1.0, 0.5))
					draw_arc(Vector2.ZERO, 6.0 + a * 18.0, 0.0, TAU, 20, Color(1, 1, 1, 0.7 * (1.0 - a)), 2.5, true)
					draw_set_transform(Vector2.ZERO)

func _einfacher_fisch() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-12, 0), Vector2(-21, -7), Vector2(-21, 7)]), Color(0.55, 0.62, 0.66))
	var leib := PackedVector2Array()
	for i in 16:
		leib.append(Vector2(cos(i * TAU / 16.0) * 15.0, sin(i * TAU / 16.0) * 6.5))
	draw_colored_polygon(leib, Color(0.68, 0.74, 0.72))
	for i in 4:
		draw_circle(Vector2(-7.0 + i * 4.0, -1.5 + (i % 2) * 2.5), 1.3, Color(0.75, 0.25, 0.18))
	draw_circle(Vector2(10, -1.5), 1.5, Color(0.1, 0.1, 0.1))
	draw_set_transform(Vector2.ZERO)
