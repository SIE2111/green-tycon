extends Node2D
# Strassensperre (Wunsch des Nutzers 27.12.2026): Autos, Busse und Lastwagen drehen hier um, Leute und Raeder kommen
# an den Seiten vorbei. Gezeichnet: zwei rot-weisse Bretter auf zwei Beinen, dazu zwei Warnlichter.

var quer := Vector2(60, 30)   # von einem Bein zum anderen, quer ueber die Strasse (Bildschirm-Pixel)
var hoehe := 0.0              # Verschiebung, wenn die Sperre weiter vorne einsortiert ist

var _an := 0
var _uhr := 0.0

func _process(delta: float) -> void:
	_uhr += delta
	if _uhr >= 0.6:
		_uhr = 0.0
		_an = 1 - _an
		queue_redraw()

func _draw() -> void:
	var a := Vector2(0, hoehe) - quer / 2.0
	var hoch := Vector2(0, -1)
	draw_line(a + Vector2(3, 3), a + quer + Vector2(3, 3), Color(0, 0, 0, 0.22), 6.0)   # Schatten
	for p in [a + quer * 0.12, a + quer * 0.88]:
		draw_line(p + Vector2(-3, 1.5), p + hoch * 14.0, Color(0.2, 0.2, 0.22), 2.2)
		draw_line(p + Vector2(3, 1.5), p + hoch * 14.0, Color(0.2, 0.2, 0.22), 2.2)
	for h in [6.0, 12.0]:
		var rand := PackedVector2Array([a + hoch * (h - 1.0), a + quer + hoch * (h - 1.0), a + quer + hoch * (h + 4.6), a + hoch * (h + 4.6)])
		draw_colored_polygon(rand, Color(0.18, 0.14, 0.12))
		var teile := 7
		for i in teile:
			var u: Vector2 = a + quer * (0.02 + 0.96 * i / teile)
			var v: Vector2 = a + quer * (0.02 + 0.96 * (i + 1) / teile)
			draw_colored_polygon(PackedVector2Array([u + hoch * h, v + hoch * h, v + hoch * (h + 3.8), u + hoch * (h + 3.8)]), Color(0.85, 0.14, 0.1) if i % 2 == 0 else Color(0.98, 0.97, 0.94))
	for i in 2:   # die zwei Lampen blinken abwechselnd gelb (Wunsch des Nutzers)
		var l: Vector2 = a + quer * (0.12 if i == 0 else 0.88) + hoch * 19.0
		draw_circle(l, 2.8, Color(0.2, 0.15, 0.1))
		if i == _an:
			draw_circle(l, 6.0, Color(1.0, 0.8, 0.15, 0.35))
		draw_circle(l, 2.1, Color(1.0, 0.85, 0.2) if i == _an else Color(0.45, 0.32, 0.12))
