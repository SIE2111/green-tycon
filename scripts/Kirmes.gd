extends Node2D
# Vergnuegungspark in Bewegung (Wunsch des Nutzers): die Gondeln des Riesenrads fahren im Kreis und
# haengen dabei immer senkrecht, ein Zug faehrt die Achterbahn ab. Bild ohne Gondeln und Zug:
# assets/kirmes/<id>.png, Lage aus tools/kirmes_bewegung.py (KirmesDaten.gd). Koordinaten = Bildpunkte.

const KirmesDaten = preload("res://scripts/KirmesDaten.gd")
const RAD_RUNDE := 40.0   # Sekunden fuer eine Umdrehung des Riesenrads
const GONDEL_FARBEN := [Color(0.80, 0.33, 0.28), Color(0.88, 0.60, 0.30), Color(0.90, 0.76, 0.38)]
const UMRISS := Color(0.28, 0.22, 0.2)
const WAGEN := 4

var id: String = ""
var _winkel: float = 0.0
var _weg: float = 0.0        # Strecke des Zuges in Bildpunkten
var _laengen: Array = []     # aufsummierte Laenge der Achterbahn
var _strecke: Array = []

func _ready() -> void:
	_winkel = randf() * TAU
	_strecke = KirmesDaten.BAHN.get(id, [])
	var summe := 0.0
	_laengen = [0.0]
	for i in _strecke.size():
		summe += (_strecke[i] as Vector2).distance_to(_strecke[(i + 1) % _strecke.size()])
		_laengen.append(summe)
	_weg = randf() * summe

func _process(delta: float) -> void:
	_winkel = fmod(_winkel + TAU / RAD_RUNDE * delta, TAU)
	if _strecke.size() > 1:
		var tief: float = _punkt(_weg).y   # unten schneller, oben langsamer, wie bei einer echten Achterbahn
		_weg = fmod(_weg + (35.0 + (tief - 95.0) * 0.9) * delta, _laengen[-1])
	queue_redraw()

func _punkt(s: float) -> Vector2:
	s = fposmod(s, _laengen[-1])
	for i in _strecke.size():
		if s <= _laengen[i + 1]:
			var t: float = (s - _laengen[i]) / maxf(0.001, _laengen[i + 1] - _laengen[i])
			return (_strecke[i] as Vector2).lerp(_strecke[(i + 1) % _strecke.size()], t)
	return _strecke[0]

func _draw() -> void:
	var rad: Array = KirmesDaten.RAD.get(id, [])
	if not rad.is_empty():
		var c: Vector2 = rad[0]
		var ach: Vector2 = rad[1]
		var w: float = deg_to_rad(float(rad[2]))
		var n: int = int(rad[3])
		for i in n:
			var t: float = _winkel + TAU * i / n
			var e := Vector2(ach.x * cos(t), ach.y * sin(t))
			_gondel(c + e.rotated(w), GONDEL_FARBEN[i % GONDEL_FARBEN.size()])
	if _strecke.size() > 1:
		for i in WAGEN:
			var s: float = _weg - i * 15.0
			var p := _punkt(s)
			_wagen(p, (_punkt(s + 3.0) - _punkt(s - 3.0)).angle(), i == 0)

# Gondel haengt am Aufhaengepunkt p und schaukelt nicht
func _gondel(p: Vector2, farbe: Color) -> void:
	draw_line(p, p + Vector2(0, 7), UMRISS, 2.0)
	draw_circle(p, 2.5, UMRISS)
	var dach := PackedVector2Array([p + Vector2(-13, 11), p + Vector2(-9, 6), p + Vector2(9, 6), p + Vector2(13, 11)])
	draw_colored_polygon(dach, farbe.lightened(0.15))
	draw_polyline(dach, UMRISS, 1.5)
	var koerper := Rect2(p + Vector2(-12, 11), Vector2(24, 21))
	draw_rect(koerper, farbe)
	draw_rect(Rect2(p + Vector2(-10, 13), Vector2(20, 9)), Color(0.85, 0.92, 0.95))   # Fenster
	draw_line(p + Vector2(0, 13), p + Vector2(0, 22), UMRISS, 1.0)
	draw_rect(koerper, UMRISS, false, 1.5)

# Ein Wagen der Achterbahn, quer zur Fahrtrichtung zwei Koepfe
func _wagen(p: Vector2, richtung: float, vorne: bool) -> void:
	draw_set_transform(p, richtung, Vector2.ONE)
	draw_circle(Vector2(-3, -8), 2.6, Color(0.95, 0.8, 0.6))
	draw_circle(Vector2(3, -8), 2.6, Color(0.45, 0.3, 0.2))
	var k := Rect2(Vector2(-7, -6), Vector2(14, 8))
	draw_rect(k, Color(0.82, 0.18, 0.18))
	draw_rect(Rect2(Vector2(-7, -3), Vector2(14, 2)), Color(0.98, 0.85, 0.3))
	if vorne:
		draw_rect(Rect2(Vector2(5, -6), Vector2(2, 8)), Color(0.98, 0.85, 0.3))
	draw_rect(k, UMRISS, false, 1.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
