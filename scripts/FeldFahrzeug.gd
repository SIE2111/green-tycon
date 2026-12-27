extends Node2D
# Traktor und Maehdrescher fahren auf den Feldern Bahn fuer Bahn (Wunsch des Nutzers 23.12.2026).
# Nur Schmuck: am Spielstand aendert sich nichts. Haengt am Bild des Feldes (TileWorld.zeige).
# Getreide, Sonnenblumen, Kartoffeln und Klee stehen Pflanze fuer Pflanze (Wunsch des Nutzers 25.12.2026):
# der Maehdrescher maeht seine Spur ab, hinter dem Traktor wird gesaet und es waechst nach.
# Die Pflanzen (assets/felder) schneidet tools/feld_pflanzen.py aus den Feldbildern.
# Bilder: assets/verkehr/<id>_v.png (faehrt nach rechts unten) und _h.png (nach rechts oben), Bogen V11.
# Ohne Bild zeichnet der Code ein einfaches Fahrzeug.

# Feld -> ob dort auch geerntet wird (dann wechseln sich Traktor und Maehdrescher ab)
const FELDER := {"getreidefeld": true, "sonnenblumen": true, "heckenacker": true, "kartoffelacker": false, "kleefeld": false}
const BREITE := {"traktor_alt": 60.0, "traktor": 64.0, "etraktor": 64.0, "maehdrescher": 92.0}
const TEMPO := 0.35       # Kacheln je Sekunde
const RAND := 0.45        # so weit bleibt das Fahrzeug vom Feldrand weg
const BAHN := 0.55        # Abstand der Bahnen
const WACHSEN := 125.0    # Sekunden, bis nach dem Saeen alles wieder gross ist (27.12.2026 fuenfmal so lang, Wunsch des Nutzers)
const PAUSE := 4.0        # nach dem Saeen bleibt das Feld so viele Fahrten lang leer: zusammen fuenfmal so lang bis zum Maehen
# Feld -> Pflanze, Reihen je Bahn, Abstand in der Reihe (Kacheln), Boden, Ernterest
const PFLANZEN := {
	"getreidefeld": ["weizen", [-0.16, 0.02, 0.2], 0.17, Color(0.79, 0.66, 0.34), Color(0.66, 0.5, 0.2), 0.4],
	"sonnenblumen": ["sonnenblume", [0.0], 0.42, Color(0.47, 0.33, 0.21), Color(0.66, 0.6, 0.3), 0.85],
	"kartoffelacker": ["kartoffel", [0.0], 0.5, Color(0.53, 0.37, 0.23), Color(0.45, 0.5, 0.24), 1.0],
	"kleefeld": ["klee", [-0.13, 0.14], 0.3, Color(0.45, 0.55, 0.27), Color(0.38, 0.5, 0.22), 1.0],
}
const SCHMUCK := {"getreidefeld": "strohballen", "kartoffelacker": "kisten", "kleefeld": "bienenstock"}   # steht vorne am Feldrand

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
var _p: Array = []        # je Pflanze: [Ort in Kacheln, Wachstum 0..1 (0 = abgemaeht), gesaet, Groesse, Bahn]
var _pflanze: Texture2D
var _schmuck: Texture2D
var _skala := 1.0
var _takt := 0.0
var _pause := 0.0         # so lange waechst es noch, kein Fahrzeug auf dem Feld
var _wartet := false      # das Feldbild dahinter wird im naechsten Bild ausgeblendet

func _ready() -> void:
	var y := RAND
	var hin := true
	while y <= groesse - RAND + 0.01:
		_wege.append(Vector2(RAND if hin else groesse - RAND, y))
		_wege.append(Vector2(groesse - RAND if hin else RAND, y))
		y += BAHN
		hin = not hin
	_runde = 1   # zuerst ernten, dann saeen
	_waehle()
	_i = (randi() % (_wege.size() / 2)) * 2   # nicht alle Felder starten gleich
	_ort = _wege[_i]
	if PFLANZEN.has(feld):
		_pflanzen_setzen()
		_wartet = true

# Die Pflanzen in Reihen entlang der Bahnen. Bahnen, die schon hinter dem Fahrzeug liegen, sind schon bearbeitet.
func _pflanzen_setzen() -> void:
	var d: Array = PFLANZEN[feld]
	_pflanze = _bild_feld(d[0])
	_schmuck = _bild_feld(SCHMUCK.get(feld, ""))
	_skala = groesse * 128.0 / 763.0   # so gross wie im gemalten Feldbild
	var zufall := RandomNumberGenerator.new()
	zufall.seed = hash(feld) + groesse
	var bahn := 0
	var y := RAND
	while y <= groesse - RAND + 0.01:
		for versatz in d[1]:
			var x: float = 0.22 + zufall.randf() * 0.08
			while x <= groesse - 0.2:
				var ort := Vector2(x, y + float(versatz)) + Vector2(zufall.randf_range(-0.04, 0.04), zufall.randf_range(-0.03, 0.03))
				var fertig: bool = bahn < _i / 2
				_p.append([ort, (0.0 if _id == "maehdrescher" else 1.0) if fertig else 1.0, false, zufall.randf_range(0.9, 1.08), bahn])
				x += float(d[2])
		y += BAHN
		bahn += 1
	_p.sort_custom(func(a, b): return a[0].x + a[0].y < b[0].x + b[0].y)   # hinten zuerst zeichnen

func _bild_feld(n: String) -> Texture2D:
	var p: String = "res://assets/felder/%s.png" % n
	return load(p) if n != "" and ResourceLoader.exists(p) else null

# Was die Spur trifft: der Maehdrescher maeht ab, der Traktor saet neu
func _spur(von: Vector2, bis: Vector2) -> void:
	if absf(von.y - bis.y) > 0.001:   # Wenden am Rand
		return
	var x0: float = minf(von.x, bis.x)
	var x1: float = maxf(von.x, bis.x)
	if x0 <= RAND + 0.01:   # am Ende der Bahn auch die Pflanzen ganz am Feldrand
		x0 = 0.0
	if x1 >= groesse - RAND - 0.01:
		x1 = groesse
	var bahn: int = int(round((bis.y - RAND) / BAHN))
	for q in _p:
		if q[4] == bahn and q[0].x >= x0 and q[0].x < x1:
			if _id == "maehdrescher":
				q[1] = 0.0
				q[2] = false
			else:
				q[1] = 0.12
				q[2] = true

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
	if _wartet and _pflanze != null:   # erst jetzt haengt das Feldbild sicher an seinem Platz
		_wartet = false
		for spr in get_parent().get_meta("bilder", []):
			(spr as CanvasItem).self_modulate.a = 0.0
	for q in _p:
		if q[1] > 0.0 and q[1] < 1.0:
			q[1] = minf(1.0, q[1] + d / WACHSEN)
	if _pause > 0.0:
		_pause -= d
		if _pause <= 0.0:
			_waehle()
		_zeichnen(d)
		return
	var ziel: Vector2 = _wege[(_i + 1) % _wege.size()]
	var weg: Vector2 = ziel - _ort
	var schritt: float = TEMPO * d
	var vorher: Vector2 = _ort
	if weg.length() <= schritt:
		_spur(vorher, ziel)
		_ort = ziel
		_i = (_i + 1) % _wege.size()
		if _i == _wege.size() - 1:   # Feld fertig: Bahnen rueckwaerts, ein anderes Fahrzeug
			_wege.reverse()
			_i = 0
			_runde += 1
			if _id == "maehdrescher":
				_waehle()
			else:   # gesaet: jetzt muss es erst wachsen
				_pause = maxf(PAUSE * _fahrzeit(), WACHSEN)
	else:
		_richtung = weg.normalized()
		_ort += _richtung * schritt
		_spur(vorher, _ort)
	_zeichnen(d)

func _fahrzeit() -> float:   # Sekunden fuer einmal ueber das ganze Feld
	var lang := 0.0
	for i in _wege.size() - 1:
		lang += (_wege[i] as Vector2).distance_to(_wege[i + 1])
	return lang / TEMPO

func _zeichnen(d: float) -> void:
	_takt += d
	if _takt >= 0.05:   # 20-mal je Sekunde reicht und schont das Handy
		_takt = 0.0
		queue_redraw()

func _draw() -> void:
	if _pflanze == null:
		_fahrzeug()
		return
	_boden()
	var tiefe: float = _ort.x + _ort.y
	var gemalt := false
	for q in _p:
		if not gemalt and q[0].x + q[0].y > tiefe + 0.45:   # die eigene Spur liegt unter dem Fahrzeug
			_fahrzeug()
			gemalt = true
		_eine(q)
	if not gemalt:
		_fahrzeug()
	if _schmuck != null:
		var g: Vector2 = _schmuck.get_size() * _skala
		var ort: Vector2 = _punkt(Vector2(groesse - 0.35, groesse - 0.3))
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(_schmuck, Rect2(ort.x - g.x / 2.0, ort.y - g.y + 12.0 * _skala, g.x, g.y), false)

# Die Erde unter den Pflanzen, mit unebenem Rand und Furchen
func _boden() -> void:
	draw_set_transform(Vector2.ZERO)
	var farbe: Color = PFLANZEN[feld][3]
	var rand := PackedVector2Array()
	var ecken := [Vector2(0.08, 0.08), Vector2(groesse - 0.08, 0.08), Vector2(groesse - 0.08, groesse - 0.08), Vector2(0.08, groesse - 0.08)]
	for e in 4:
		for s in 8:
			var k: Vector2 = (ecken[e] as Vector2).lerp(ecken[(e + 1) % 4], s / 8.0)
			rand.append(_punkt(k) + Vector2(sin(e * 9.0 + s * 4.7) * 4.0, cos(e * 5.0 + s * 3.1) * 3.0))
	draw_colored_polygon(rand, farbe)
	var y := RAND - BAHN / 2.0
	while y < groesse - 0.1:
		draw_line(_punkt(Vector2(0.15, maxf(y, 0.12))), _punkt(Vector2(groesse - 0.15, maxf(y, 0.12))), farbe.darkened(0.18), 3.0)
		y += BAHN

func _eine(q: Array) -> void:
	var ort: Vector2 = _punkt(q[0])
	var rest: Color = PFLANZEN[feld][4]
	draw_set_transform(Vector2.ZERO)
	if q[1] <= 0.0:   # abgemaeht: nur Stoppeln
		for s in [-7.0, -2.0, 3.0, 8.0]:
			draw_line(ort + Vector2(s, 0), ort + Vector2(s + 1.5, -7.0), rest.darkened(0.12), 2.0)
		return
	var w: float = q[1]
	var g: Vector2 = _pflanze.get_size() * _skala * float(q[3]) * float(PFLANZEN[feld][5]) * (0.25 + 0.75 * w)
	var fuss: float = g.y * (0.45 if feld == "kleefeld" or feld == "kartoffelacker" else 0.08)   # flache Pflanzen sitzen mittig
	var ton := Color(1, 1, 1) if w >= 1.0 else Color(0.75, 1.1, 0.6).lerp(Color(1, 1, 1), w)   # junge Pflanzen sind gruen
	draw_texture_rect(_pflanze, Rect2(ort.x - g.x / 2.0, ort.y - g.y + fuss, g.x, g.y), false, ton)

func _fahrzeug() -> void:
	if _pause > 0.0:
		return
	var an: Vector2 = _punkt(_ort)
	var v := Vector2((_richtung.x - _richtung.y) * 64.0, (_richtung.x + _richtung.y) * 32.0)
	var breit: float = BREITE[_id]
	var spiegel := Vector2(-1.0 if v.x < 0.0 else 1.0, 1.0)
	draw_set_transform(an, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, breit * 0.36, Color(0, 0, 0, 0.25))
	var t: Texture2D = _v if v.y > 0.0 else _h
	if t != null:
		var g: Vector2 = t.get_size() * (breit / t.get_width())
		draw_set_transform(an, 0.0, spiegel)
		draw_texture_rect(t, Rect2(-g.x / 2.0, breit * 0.25 - g.y, g.x, g.y), false)
		return
	# ohne Bild: Rumpf, Kabine und Raeder, der Maehdrescher mit Schneidwerk vorn
	draw_set_transform(an, 0.0, spiegel)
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
