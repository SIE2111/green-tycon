extends Node2D
# Kleiner Erdhaufen neben jedem Bauarbeiter, der graebt (Wunsch des Nutzers 1.1.2027). Gezeichnet, nur Schmuck.

var nr := 0

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = nr * 31 + 7
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, 19.0, Color(0.36, 0.27, 0.17, 0.45))   # lose Erde rundherum
	draw_set_transform(Vector2.ZERO)
	var umriss := PackedVector2Array()
	for p in [Vector2(-16, 1), Vector2(-11, -5), Vector2(-5, -11), Vector2(1, -13), Vector2(7, -9), Vector2(12, -4), Vector2(16, 1), Vector2(9, 4), Vector2(0, 5), Vector2(-9, 4)]:
		umriss.append(p + Vector2(rng.randf_range(-1.2, 1.2), rng.randf_range(-1.0, 1.0)))
	draw_colored_polygon(umriss, Color(0.47, 0.34, 0.21))
	draw_colored_polygon(PackedVector2Array([umriss[1], umriss[2], umriss[3], Vector2(0, -4), Vector2(-4, 2), umriss[9]]), Color(0.60, 0.45, 0.29))   # Licht von links
	umriss.append(umriss[0])
	draw_polyline(umriss, Color(0.22, 0.15, 0.09), 1.2)
	for i in 14:
		var p := Vector2(rng.randf_range(-13, 13), rng.randf_range(-7, 5))
		p.y = maxf(p.y, -11.0 + absf(p.x) * 0.6)
		draw_circle(p, rng.randf_range(0.9, 2.0), Color(0.66, 0.51, 0.34) if i % 3 == 0 else Color(0.34, 0.24, 0.15))
	for i in 3:   # Steine am Fuss
		var p := Vector2(rng.randf_range(-19, 19), rng.randf_range(3, 7))
		draw_circle(p, 2.4, Color(0.25, 0.22, 0.2))
		draw_circle(p - Vector2(0.4, 0.5), 1.7, Color(0.6, 0.57, 0.52))
