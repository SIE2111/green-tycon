extends Node2D
# Max' Lieblingsplatz auf der Karte (Auftrag "Bau deinen Lieblingsplatz"), so wie er ihn gestellt hat, nur Schmuck.
# Der Ursprung ist die untere Spitze der Flaeche, damit er richtig sortiert wird.

const Spiel = preload("res://scripts/Lieblingsplatz.gd")
const BREIT := 5
const TIEF := 4

var welt = null
var kachel := Vector2i.ZERO
var dinge: Array = []        # [x, y, Kennung] im Spielfeld

func _punkt(x: float, y: float) -> Vector2:
	return welt.iso(Vector2(kachel) + Vector2(x, y)) - position

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	draw_colored_polygon(PackedVector2Array([_punkt(0.1, 0.1), _punkt(BREIT - 0.1, 0.1), _punkt(BREIT - 0.1, TIEF - 0.1), _punkt(0.1, TIEF - 0.1)]), Color(0.42, 0.66, 0.28, 0.8))
	var alle: Array = dinge.map(func(d): return [_punkt((int(d[0]) + 0.5) * BREIT / float(Spiel.SPALTEN), (int(d[1]) + 0.5) * TIEF / float(Spiel.REIHEN)), String(d[2])])
	alle.sort_custom(func(a, b): return a[0].y < b[0].y)
	var breit: float = absf(welt.iso(Vector2(1, 0)).x - welt.iso(Vector2.ZERO).x)
	for a in alle:
		Spiel.ding(self, a[1], a[0] + Vector2(0, 6), breit * 0.68)
