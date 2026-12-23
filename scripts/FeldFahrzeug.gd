extends Node2D
# Traktor und Maehdrescher fahren auf den Feldern Bahn fuer Bahn (Wunsch des Nutzers 23.12.2026).
# Nur Schmuck: am Spielstand aendert sich nichts. Haengt am Bild des Feldes (TileWorld.zeige).
# Bilder: assets/verkehr/<id>_v.png (faehrt nach rechts unten) und _h.png (nach rechts oben), Bogen V11.
# Ohne Bild zeichnet der Code ein einfaches Fahrzeug.

# Feld -> ob dort auch geerntet wird (dann wechseln sich Traktor und Maehdrescher ab)
const FELDER := {"getreidefeld": true, "sonnenblumen": true, "heckenacker": true, "kartoffelacker": false, "kleefeld": false}
const BREITE := {"traktor_alt": 60.0, "traktor": 64.0, "etraktor": 64.0, "maehdrescher": 92.0}
const TEMPO := 0.35       # Kacheln je Sekunde
const RAND := 0.45        # so weit bleibt das Fahrzeug vom Feldrand weg
const BAHN := 0.55        # Abstand der Bahnen

var groesse := 3
var feld := ""
var _wege: Array = []     # Punkte in Kacheln, ab der oberen Ecke des Feldes
var _i := 0
var _ort := Vector2.ZERO
var _richtung := Vector2.RIGHT
var _runde := 0
var _id := ""
var _v: Texture2D
var _h: Texture2D

func _ready() -> void:
	var y := RAND
	var hin := true
	while y <= groesse - RAND + 0.01:
		_wege.append(Vector2(RAND if hin else groesse - RAND, y))
		_wege.append(Vector2(groesse - RAND if hin else RAND, y))
		y += BAHN
		hin = not hin
	_runde = randi() % 2
	_waehle()
	_i = randi() % _wege.size()   # nicht alle Felder starten gleich
	_ort = _wege[_i]
	position = _punkt(_ort)

func _waehle() -> void:
	var jahr: int = int(TimelineManager.current_year)
	_id = "traktor_alt" if jahr < 2000 else ("traktor" if jahr < 2025 else "etraktor")
	if FELDER.get(feld, false) and _runde % 2 == 1:
		_id = "maehdrescher"
	_v = _bild(_id + "_v")
	_h = _bild(_id + "_h")

func _bild(n: String) -> Texture2D:
	var p: String = "res://assets/verkehr/%s.png" % n
	return load(p) if ResourceLoader.exists(p) else null

# Kacheln ab der oberen Ecke -> Welt-Pixel ab der unteren Spitze (dort sitzt das Feldbild)
func _punkt(k: Vector2) -> Vector2:
	var r: Vector2 = k - Vector2(groesse, groesse)
	return Vector2((r.x - r.y) * 64.0, (r.x + r.y) * 32.0)

func _process(d: float) -> void:
	var ziel: Vector2 = _wege[(_i + 1) % _wege.size()]
	var weg: Vector2 = ziel - _ort
	var schritt: float = TEMPO * d
	if weg.length() <= schritt:
		_ort = ziel
		_i = (_i + 1) % _wege.size()
		if _i == _wege.size() - 1:   # Feld fertig: Bahnen rueckwaerts, ein anderes Fahrzeug
			_wege.reverse()
			_i = 0
			_runde += 1
			_waehle()
	else:
		_richtung = weg.normalized()
		_ort += _richtung * schritt
	position = _punkt(_ort)
	queue_redraw()

func _draw() -> void:
	var v := Vector2((_richtung.x - _richtung.y) * 64.0, (_richtung.x + _richtung.y) * 32.0)
	var breit: float = BREITE[_id]
	var spiegel := Vector2(-1.0 if v.x < 0.0 else 1.0, 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, breit * 0.36, Color(0, 0, 0, 0.25))
	var t: Texture2D = _v if v.y > 0.0 else _h
	if t != null:
		var g: Vector2 = t.get_size() * (breit / t.get_width())
		draw_set_transform(Vector2.ZERO, 0.0, spiegel)
		draw_texture_rect(t, Rect2(-g.x / 2.0, breit * 0.25 - g.y, g.x, g.y), false)
		return
	# ohne Bild: Rumpf, Kabine und Raeder, der Maehdrescher mit Schneidwerk vorn
	draw_set_transform(Vector2.ZERO, 0.0, spiegel)
	var ernte: bool = _id == "maehdrescher"
	var s: float = breit / 64.0
	var vorn: float = 1.0 if v.y > 0.0 else -1.0
	var farbe := Color(0.93, 0.72, 0.16) if ernte else (Color(0.3, 0.62, 0.3) if _id != "traktor_alt" else Color(0.75, 0.24, 0.18))
	var rumpf := PackedVector2Array([Vector2(-24, -14), Vector2(4, -28), Vector2(26, -16), Vector2(26, -6), Vector2(-2, 8), Vector2(-24, -4)])
	for i in rumpf.size():
		rumpf[i] *= s
	draw_colored_polygon(rumpf, farbe)
	draw_rect(Rect2(Vector2(-10, -38) * s, Vector2(18, 16) * s), farbe.darkened(0.15))
	draw_rect(Rect2(Vector2(-7, -35) * s, Vector2(12, 9) * s), Color(0.68, 0.85, 0.93))
	if ernte:
		draw_line(Vector2(0, 14 * vorn - 2) * s, Vector2(34, -3 * vorn - 2) * s, Color(0.62, 0.16, 0.12), 7.0 * s)
	for rad in [[Vector2(-15, 0), 10.0], [Vector2(13, 4), 7.0]]:
		draw_circle(rad[0] * s, rad[1] * s, Color(0.14, 0.13, 0.12))
		draw_circle(rad[0] * s, rad[1] * 0.45 * s, Color(0.7, 0.7, 0.68))
