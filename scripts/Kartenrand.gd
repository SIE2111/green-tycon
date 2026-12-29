extends Node2D
# Leichter Strich am Boden rund um die Karte: So sieht man, bis wohin man bauen kann (Wunsch des Nutzers 29.12.2026).

const Strich = preload("res://scripts/Strich.gd")
const FARBE := Color(1.0, 0.97, 0.82, 0.55)
const BREIT := 6.0

var welt = null
var _breit := BREIT

func _process(_delta: float) -> void:   # herausgezoomt breiter, damit man ihn auch dann noch sieht
	var b: float = snappedf(maxf(BREIT, 2.4 / maxf(welt.scale.x, 0.01)), 1.0)
	if b != _breit:
		_breit = b
		queue_redraw()

func _draw() -> void:
	if welt == null:
		return
	var a := Vector2(welt.BAULAND.position)
	var b := Vector2(welt.BAULAND.end)
	var s = Strich.new()
	s.zug(PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y), a].map(func(p): return welt.iso(p))), FARBE, _breit)
	s.zeichne(self)
