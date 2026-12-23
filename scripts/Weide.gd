extends Node2D
# Eine fertige Weide auf der Karte (Auftrag "Weidezaun bauen"): Zaun und 20 Kuehe, nur Schmuck.
# Der Ursprung ist die untere Spitze der Flaeche, damit sie richtig sortiert wird.

const Zaun = preload("res://scripts/Weidezaun.gd")
const BREIT := 5
const TIEF := 4

var welt = null
var kachel := Vector2i.ZERO

func _punkt(x: float, y: float) -> Vector2:
	return welt.iso(Vector2(kachel) + Vector2(x, y)) - position

func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([_punkt(0.1, 0.1), _punkt(BREIT - 0.1, 0.1), _punkt(BREIT - 0.1, TIEF - 0.1), _punkt(0.1, TIEF - 0.1)]), Color(0.42, 0.66, 0.28, 0.75))
	_zaun([Vector2(0.1, TIEF - 0.1), Vector2(0.1, 0.1), Vector2(BREIT - 0.1, 0.1)])
	var t: Vector2 = _punkt(BREIT / 2.0, 0.45)
	draw_rect(Rect2(t - Vector2(22, 9), Vector2(44, 16)), Color(0.42, 0.28, 0.15))
	draw_rect(Rect2(t - Vector2(18, 6), Vector2(36, 8)), Color(0.45, 0.75, 0.95))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kachel)
	for summe in BREIT + TIEF - 1:   # von hinten nach vorn
		for x in BREIT:
			var y: int = summe - x
			if y >= 0 and y < TIEF:
				Zaun.kuh(self, _punkt(x + rng.randf_range(0.35, 0.65), y + rng.randf_range(0.45, 0.7)), 1.25, rng.randi() % 1000)
	_zaun([Vector2(0.1, TIEF - 0.1), Vector2(BREIT - 0.1, TIEF - 0.1), Vector2(BREIT - 0.1, 0.1)])

func _zaun(ecken: Array) -> void:
	for i in ecken.size() - 1:
		var a: Vector2 = ecken[i]
		var b: Vector2 = ecken[i + 1]
		for h in [-20.0, -10.0]:
			draw_line(_punkt(a.x, a.y) + Vector2(0, h), _punkt(b.x, b.y) + Vector2(0, h), Color(0.6, 0.42, 0.24), 4.0, true)
		var n: int = int(a.distance_to(b) / 0.6)
		for j in n + 1:
			var p: Vector2 = a.lerp(b, float(j) / n)
			draw_line(_punkt(p.x, p.y), _punkt(p.x, p.y) + Vector2(0, -26), Color(0.42, 0.28, 0.15), 6.0, true)
