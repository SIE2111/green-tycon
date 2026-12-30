extends Node2D
# Kleine Batterie ueber einem ladenden E-Auto: sie fuellt sich, bis es weiterfaehrt (Ladepark.gd)

var auto               # VerkehrTeil
var ganz := 1.0        # Sekunden, die es insgesamt laedt

func _draw() -> void:
	if not auto.parkt:
		return
	var voll: float = clampf(1.0 - auto.warten / ganz, 0.05, 1.0)
	var o := Vector2(-9, auto.hoehe - 35.0)
	draw_rect(Rect2(o, Vector2(18, 9)), Color(0.12, 0.15, 0.14))
	draw_rect(Rect2(o + Vector2(18, 2.5), Vector2(2, 4)), Color(0.12, 0.15, 0.14))
	draw_rect(Rect2(o + Vector2(1.5, 1.5), Vector2(15, 6)), Color(0.86, 0.9, 0.86))
	draw_rect(Rect2(o + Vector2(1.5, 1.5), Vector2(15 * voll, 6)), Color(0.93, 0.62, 0.15) if voll < 0.35 else Color(0.3, 0.75, 0.32))
	var b := o + Vector2(9, 4.5)   # Blitz
	draw_colored_polygon(PackedVector2Array([b + Vector2(1.5, -4), b + Vector2(-2.6, 0.7), b + Vector2(-0.3, 0.7)]), Color(1, 0.95, 0.35))
	draw_colored_polygon(PackedVector2Array([b + Vector2(-1.5, 4), b + Vector2(2.6, -0.7), b + Vector2(0.3, -0.7)]), Color(1, 0.95, 0.35))
