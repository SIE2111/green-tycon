extends Button
# Runder Tuerknopf ueber einem Haus (BuildingMap._eintritt_knopf). Herausgezoomt wird er kleiner gezeichnet,
# mit dem Finger trifft man ihn trotzdem so gut wie in voller Groesse.

func _has_point(p: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).grow((size.x / maxf(scale.x, 0.1) - size.x) / 2.0).has_point(p)
