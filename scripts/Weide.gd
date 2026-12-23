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
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	draw_colored_polygon(PackedVector2Array([_punkt(0.1, 0.1), _punkt(BREIT - 0.1, 0.1), _punkt(BREIT - 0.1, TIEF - 0.1), _punkt(0.1, TIEF - 0.1)]), Color(0.42, 0.66, 0.28, 0.75))
	_zaun([Vector2(0.1, TIEF - 0.1), Vector2(0.1, 0.1), Vector2(BREIT - 0.1, 0.1)])
	var t: Vector2 = _punkt(BREIT / 2.0, 0.45)
	Zaun.stell(self, "traenke", t + Vector2(0, 12), 44.0)
	Zaun.stell(self, "futtertrog", _punkt(1.0, 0.9) + Vector2(0, 8), 40.0)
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
		var n: int = maxi(1, roundi(a.distance_to(b)))
		var stuecke: Array = []
		for j in n:
			var p: Vector2 = a.lerp(b, float(j) / n)
			var q: Vector2 = a.lerp(b, float(j + 1) / n)
			stuecke.append([_punkt(p.x, p.y), _punkt(q.x, q.y)])
		stuecke.sort_custom(func(m, k): return m[0].y + m[1].y < k[0].y + k[1].y)   # hinten zuerst
		for st in stuecke:
			var links: Vector2 = st[0] if st[0].x < st[1].x else st[1]
			var rechts: Vector2 = st[1] if st[0].x < st[1].x else st[0]
			if rechts.y <= links.y:   # steigt nach rechts, wie gemalt
				Zaun.stueck(self, "zaun_schraeg", Vector2(0.13, 1.0), Vector2(0.87, 0.625), links, rechts)
			else:   # andere Richtung: gespiegelt
				Zaun.stueck(self, "zaun_schraeg", Vector2(0.13, 1.0), Vector2(0.87, 0.625), rechts, links)
