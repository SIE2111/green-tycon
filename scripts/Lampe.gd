extends Node2D
# Neue gelbe Straßenlampe aus dem Stadt-Projekt (nur gezeichnet, Auftraege._lampen_auffrischen)

func _draw() -> void:
	draw_circle(Vector2(0, -34), 9.0, Color(1.0, 0.8, 0.2, 0.28))
	draw_line(Vector2.ZERO, Vector2(0, -34), Color(0.22, 0.22, 0.24), 2.5)
	draw_circle(Vector2(0, -34), 3.5, Color(1.0, 0.84, 0.3))
