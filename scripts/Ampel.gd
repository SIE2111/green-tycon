extends Node2D
# Ein Ampelmast an einer Kreuzung. achse 0 = fuer die eine Fahrtrichtung, 1 = quer dazu.

var achse := 0
var farbe := 0       # 0 rot, 1 gelb, 2 gruen
var hoehe := 0.0     # Verschiebung nach oben, wenn der Mast weiter vorne einsortiert ist

func _draw() -> void:
	var f := Vector2(0, hoehe)
	draw_line(f, f + Vector2(0, -22), Color(0.2, 0.2, 0.22), 2.5)
	draw_rect(Rect2(f + Vector2(-4.5, -44), Vector2(9, 23)), Color(0.12, 0.12, 0.14))
	var an := [Color(1.0, 0.2, 0.15), Color(1.0, 0.82, 0.15), Color(0.25, 1.0, 0.35)]
	for i in 3:
		var c: Color = an[i] if i == farbe else (an[i] as Color).darkened(0.75)
		draw_circle(f + Vector2(0, -39 + i * 7), 2.8, c)
