extends Node2D
# Ein Gleis rund um das ganze Spielfeld, ohne Weichen (Wunsch des Nutzers 27.12.2026). Es liegt auf der Wiese gleich
# ausserhalb der Karte: dort stoert es keine Strasse und kein Haus. Ueber den Fluss gehen zwei Bruecken, das grosse
# Gleis kreuzt es einmal oben und einmal unten. Nur Schmuck. Darauf faehrt ein Zug immer im Kreis (RundZug.gd).

const ABSTAND := 1.2      # Kacheln ausserhalb des Kartenrands
const RADIUS := 8.0       # so weich sind die Ecken
const HOCH := Vector2(0, -105)

var welt
var elektrisch := false
var _linie: Array = []    # Punkte in Kacheln, geschlossen
var _fluss: Array = []    # [x von, x bis] des Wassers am oberen und am unteren Rand, [] = keins
var zug = null

func starte(w) -> void:
	welt = w
	var a: float = -welt.RAND - ABSTAND
	var b: float = welt.N + welt.RAND + ABSTAND
	_linie = []
	var ecken := [Vector2(a, a), Vector2(b, a), Vector2(b, b), Vector2(a, b)]
	for i in 4:
		var p: Vector2 = ecken[i]
		var rein: Vector2 = (p - (ecken[(i + 3) % 4] as Vector2)).normalized()
		var raus: Vector2 = ((ecken[(i + 1) % 4] as Vector2) - p).normalized()
		var m: Vector2 = p - rein * RADIUS + raus * RADIUS
		for s in 25:   # Viertelkreis
			var t: float = s / 24.0 * PI / 2.0
			_linie.append(m - raus * RADIUS * cos(t) + rein * RADIUS * sin(t))
		var lang: float = b - a - 2.0 * RADIUS
		for s in range(1, int(lang)):
			_linie.append(p + raus * (RADIUS + lang * s / float(int(lang))))
	for y in [-welt.RAND, welt.N + welt.RAND - 1]:
		var xs: Array = range(-welt.RAND, welt.N + welt.RAND).filter(func(x): return welt.boden.get(Vector2i(x, y), "gras") == "wasser")
		_fluss.append([xs.min(), xs.max() + 1] if not xs.is_empty() else [])
	zug = load("res://scripts/RundZug.gd").new()
	zug.welt = welt
	zug.weg = _linie
	zug.kreuzungen = [a, b]
	add_child(zug)
	queue_redraw()

func _process(_d: float) -> void:
	if welt != null and welt.bahn != null and welt.bahn.elektrisch != elektrisch:   # die Oberleitung gilt auch hier
		elektrisch = welt.bahn.elektrisch
		zug.elektrisch = elektrisch
		queue_redraw()

func _versetzt(ab: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	var n: int = _linie.size()
	for i in n + 1:
		var r: Vector2 = (_linie[(i + 1) % n] - _linie[(i + n - 1) % n]).normalized()
		p.append(welt.iso(_linie[i % n] + r.orthogonal() * ab))
	return p

func _draw() -> void:
	if _linie.is_empty():
		return
	for i in 2:
		if not _fluss[i].is_empty():
			_bruecke(float(_fluss[i][0]) - 0.7, float(_fluss[i][1]) + 0.7, -welt.RAND - ABSTAND if i == 0 else welt.N + welt.RAND + ABSTAND)
	var xh: float = welt.bahn.bahnhof.x + welt.bahn.GLEIS
	var innen := _versetzt(0.36)
	var aussen := _versetzt(-0.36)
	var n: int = _linie.size()
	for i in n:
		if absf(_linie[i].x - xh) > 1.0 or absf(_linie[(i + 1) % n].x - xh) > 1.0:
			if not (_ueber_fluss(_linie[i]) and _ueber_fluss(_linie[(i + 1) % n])):
				draw_colored_polygon(PackedVector2Array([innen[i], innen[i + 1], aussen[i + 1], aussen[i]]), Color(0.56, 0.52, 0.47))
	var schwellen := PackedVector2Array()
	var rest := 0.13
	for i in n:
		var von: Vector2 = _linie[i]
		var bis: Vector2 = _linie[(i + 1) % n]
		var laenge: float = von.distance_to(bis)
		var quer: Vector2 = (bis - von).normalized().orthogonal() * 0.28
		while rest < laenge:
			var p: Vector2 = von.lerp(bis, rest / laenge)
			rest += 0.27
			if absf(p.x - xh) > 0.4:   # an der Kreuzung liegen die Schwellen vom grossen Gleis
				schwellen.append(welt.iso(p - quer))
				schwellen.append(welt.iso(p + quer))
		rest -= laenge
	draw_multiline(schwellen, Color(0.36, 0.25, 0.17), 5.0)
	for ab in [-0.17, 0.17]:
		var s := _versetzt(ab)
		draw_polyline(s, Color(0.24, 0.24, 0.26), 4.0, true)
		for i in s.size():
			s[i] += Vector2(0, -1.5)
		draw_polyline(s, Color(0.72, 0.73, 0.76), 1.5, true)
	if elektrisch:
		var draht := _versetzt(0.0)
		for i in draht.size():
			draht[i] += HOCH
		draw_polyline(draht, Color(0.15, 0.15, 0.17), 2.0, true)
		var mast := _versetzt(-0.55)
		for i in range(0, n, 3):
			if not _ueber_fluss(_linie[i]):
				draw_line(mast[i], mast[i] + HOCH + Vector2(0, -8), Color(0.35, 0.37, 0.4), 4.0, true)
				draw_line(mast[i] + HOCH, draht[i], Color(0.35, 0.37, 0.4), 2.0, true)

func _ueber_fluss(p: Vector2) -> bool:
	var f: Array = _fluss[0 if p.y < 0.0 else 1]
	return not f.is_empty() and p.x > float(f[0]) - 0.7 and p.x < float(f[1]) + 0.7 and (p.y < -welt.RAND or p.y > welt.N + welt.RAND)

# Eiserne Bahnbruecke: Pfeiler im Wasser, Traeger an der Seite, Fahrbahn
func _bruecke(x0: float, x1: float, y: float) -> void:
	var unter := Vector2(0, 15)
	for i in 4:
		var x: float = lerpf(x0 + 0.5, x1 - 0.5, i / 3.0)
		for q in [-0.4, 0.45]:
			var fuss: Vector2 = welt.iso(Vector2(x, y + q)) + Vector2(0, 34)
			draw_set_transform(fuss, 0.0, Vector2(1.0, 0.5))
			draw_circle(Vector2.ZERO, 13.0, Color(0.0, 0.05, 0.1, 0.25))
			draw_set_transform(Vector2.ZERO)
			draw_line(fuss, fuss - Vector2(0, 34), Color(0.52, 0.5, 0.47), 13.0)
	var v0: Vector2 = welt.iso(Vector2(x0, y + 0.55))
	var v1: Vector2 = welt.iso(Vector2(x1, y + 0.55))
	draw_colored_polygon(PackedVector2Array([v0, v1, v1 + unter, v0 + unter]), Color(0.29, 0.33, 0.36))
	draw_line(v0 + unter, v1 + unter, Color(0.16, 0.18, 0.2), 2.5, true)
	var naht := PackedVector2Array()
	for i in 13:
		var o: Vector2 = v0.lerp(v1, i / 12.0)
		naht.append_array([o, o + unter])
	draw_multiline(naht, Color(0.2, 0.23, 0.26), 2.0)
	draw_colored_polygon(PackedVector2Array([welt.iso(Vector2(x0, y - 0.55)), welt.iso(Vector2(x1, y - 0.55)), v1, v0]), Color(0.45, 0.47, 0.48))
	for q in [-0.55, 0.55]:
		draw_line(welt.iso(Vector2(x0, y + q)), welt.iso(Vector2(x1, y + q)), Color(0.36, 0.4, 0.43), 5.0, true)
