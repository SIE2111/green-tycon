extends Node2D
# Vergnuegungspark in Bewegung (Wunsch des Nutzers): die Gondeln des Riesenrads fahren im Kreis und
# haengen dabei immer senkrecht, ein Zug faehrt die Achterbahn ab. Bild ohne Gondeln und Zug:
# assets/kirmes/<id>.png, Lage aus tools/kirmes_bewegung.py (KirmesDaten.gd). Koordinaten = Bildpunkte.

const KirmesDaten = preload("res://scripts/KirmesDaten.gd")
const RAD_RUNDE := 40.0   # Sekunden fuer eine Umdrehung des Riesenrads
const GONDEL_FARBEN := [Color(0.80, 0.33, 0.28), Color(0.88, 0.60, 0.30), Color(0.90, 0.76, 0.38)]
const UMRISS := Color(0.28, 0.22, 0.2)
const WAGEN := 4
# Masse in Bildpunkten, passend zum Bild aus Bogen K1 (1000 breit)
const GONDEL_BREIT := 38.0
const WAGEN_BREIT := 25.0
const WAGEN_ABSTAND := 23.0
const STEIL := 1.1   # steiler kippt ein Wagen nicht, dann ist es eine Kehre

# Eigene Bilder (docs/kirmes_bogen.md, Bogen K2) gehen vor, sonst zeichnet der Code
const BILD := "res://assets/kirmes/%s.png"
var _gondeln: Array = []       # Texturen gondel_rot, gondel_orange, gondel_gelb
var _wagen_bild: Dictionary = {}   # "vorn", "mitte"

var id: String = ""
var _winkel: float = 0.0
var _weg: float = 0.0        # Strecke des Zuges in Bildpunkten
var _laengen: Array = []     # aufsummierte Laenge der Achterbahn
var _strecke: Array = []
var _vorn: Texture2D = null   # Felge, Stuetzen und Nabe vor den Gondeln
var _oben: float = 0.0        # hoechster Punkt der Achterbahn

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_winkel = randf() * TAU
	for g in ["gondel_rot", "gondel_orange", "gondel_gelb"]:
		if ResourceLoader.exists(BILD % g):
			_gondeln.append(load(BILD % g))
	for w in ["vorn", "mitte"]:
		if ResourceLoader.exists(BILD % ("bahn_" + w)):
			_wagen_bild[w] = load(BILD % ("bahn_" + w))
	if ResourceLoader.exists(BILD % (id + "_vorn")):
		_vorn = load(BILD % (id + "_vorn"))
	_strecke = _rund(KirmesDaten.BAHN.get(id, []))
	_oben = INF
	for p in _strecke:
		_oben = minf(_oben, p.y)
	var summe := 0.0
	_laengen = [0.0]
	for i in _strecke.size():
		summe += (_strecke[i] as Vector2).distance_to(_strecke[(i + 1) % _strecke.size()])
		_laengen.append(summe)
	_weg = randf() * summe

# Aus den abgelesenen Punkten eine weiche Kurve machen
func _rund(l: Array) -> Array:
	var aus: Array = []
	for i in l.size():
		for t in 6:
			aus.append((l[i] as Vector2).cubic_interpolate(l[(i + 1) % l.size()], l[i - 1], l[(i + 2) % l.size()], t / 6.0))
	return aus

func _process(delta: float) -> void:
	_winkel = fmod(_winkel + TAU / RAD_RUNDE * delta, TAU)
	if _strecke.size() > 1:
		var tief: float = _punkt(_weg).y   # unten schneller, oben langsamer, wie bei einer echten Achterbahn
		_weg = fmod(_weg + (45.0 + (tief - _oben) * 0.75) * delta, _laengen[-1])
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
			if _gondeln.is_empty():
				_gondel(c + e.rotated(w), GONDEL_FARBEN[i % GONDEL_FARBEN.size()])
			else:   # der Buegel haengt an der Felge
				var tex: Texture2D = _gondeln[i % _gondeln.size()]
				var hoehe: float = GONDEL_BREIT * tex.get_height() / tex.get_width()
				draw_texture_rect(tex, Rect2(c + e.rotated(w) + Vector2(-GONDEL_BREIT / 2.0, -3.0), Vector2(GONDEL_BREIT, hoehe)), false)
		if _vorn != null:
			draw_texture(_vorn, Vector2.ZERO)
	if _strecke.size() > 1:
		for i in WAGEN:
			var s: float = _weg - i * WAGEN_ABSTAND
			var p := _punkt(s)
			var winkel: float = (_punkt(s + 3.0) - _punkt(s - 3.0)).angle()
			var wb: Texture2D = _wagen_bild.get("vorn" if i == 0 else "mitte")
			if wb == null:
				_wagen(p, winkel, i == 0)
			else:   # Raeder auf der Schiene; nach links gespiegelt, in den Kehren dreht er sich und wirkt kuerzer
				var h: float = WAGEN_BREIT * wb.get_height() / wb.get_width()
				var seite: float = 1.0 if absf(winkel) <= PI / 2.0 else -1.0
				var neigung: float = winkel if seite > 0.0 else wrapf(winkel - PI, -PI, PI)
				var kurz: float = clampf((PI / 2.0 - absf(neigung)) / (PI / 2.0 - STEIL), 0.45, 1.0)
				draw_set_transform(p, clampf(neigung, -STEIL, STEIL) * kurz, Vector2(seite * kurz, 1.0))
				draw_texture_rect(wb, Rect2(-WAGEN_BREIT / 2.0, 2.0 - h, WAGEN_BREIT, h), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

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
