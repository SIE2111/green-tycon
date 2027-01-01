extends Node
# Zug auf dem Schienenkreis (Netz.gd, Wunsch des Nutzers 22.12.2026): faehrt immer im Kreis
# und haelt kurz im Bahnhof. Drei Wagen mit den Bildern des grossen Zugs (Wunsch des Nutzers 23.12.2026); jeder Wagen ist ein eigener Knoten,
# damit er richtig vor und hinter Haeusern steht.

const ZugBild = preload("res://scripts/ZugBild.gd")
const TEMPO := 1.4        # Kacheln pro Sekunde
const HALT := 5.0         # Sekunden im Bahnhof
const WAGEN := 3
const LAENGE := 0.95      # Kacheln je Wagen
const LUECKE := 0.08
const BREITE := 0.36
const HOEHE := 26.0

var welt
var weg: Array = []        # Punkte der Schleife (Kachel-Koordinaten, Kachelmitte), geschlossen
var halt_bei: int = -1     # Index des Bahnhofsfelds im Weg
var elektrisch := false
var nostalgie := false      # Dampflok und alte Wagen (Wunsch des Nutzers 1.1.2027)
var bahnhof := Rect2()      # Grund des Bahnhofs: steht dort das Bahnhofsbild, faehrt der Zug sichtbar auf dem hinteren Gleis
var bahnhof_id := ""
var _laenge := 0.0
var _abschnitte: Array = []   # Laenge bis zum Punkt i
var _ort := 0.0
var _halt := 0.0
var _gehalten := false
var _wagen: Array = []
var bild_breite := 100.0   # so breit ist ein Wagenbild
var pause := false         # der grosse Zug ist gerade zu Besuch im Kreis: dieser Zug wartet unsichtbar

func _ready() -> void:
	if weg.size() < 3:
		queue_free()
		return
	_rund()
	_abschnitte = [0.0]
	for i in weg.size():
		_laenge += (weg[i] as Vector2).distance_to(weg[(i + 1) % weg.size()])
		_abschnitte.append(_laenge)
	for i in WAGEN:
		var n := Node2D.new()
		n.draw.connect(_zeichne.bind(n, i))
		welt._ebene.add_child(n)
		_wagen.append(n)

# Dieselben Boegen, die Schienen.gd zeichnet: von Feldrand zu Feldrand, durch die Feldmitte gezogen
func _rund() -> void:
	var n: int = weg.size()
	var neu: Array = []
	var halt_neu := -1
	for i in n:
		var m: Vector2 = weg[i]
		var a: Vector2 = (m + (weg[(i + n - 1) % n] as Vector2)) / 2.0
		var b: Vector2 = (m + (weg[(i + 1) % n] as Vector2)) / 2.0
		if i == halt_bei:
			halt_neu = neu.size() + 2
		for t in [0.0, 0.25, 0.5, 0.75]:
			neu.append(a.lerp(m, t).lerp(m.lerp(b, t), t))
	weg = neu
	halt_bei = halt_neu

func _exit_tree() -> void:
	for n in _wagen:
		if is_instance_valid(n):
			n.queue_free()

func _punkt(s: float) -> Vector2:
	s = fposmod(s, _laenge)
	var i := 0
	while i < weg.size() - 1 and _abschnitte[i + 1] < s:
		i += 1
	var a: Vector2 = weg[i]
	var b: Vector2 = weg[(i + 1) % weg.size()]
	var t: float = (s - float(_abschnitte[i])) / maxf(0.001, a.distance_to(b))
	return a.lerp(b, t)

func _process(delta: float) -> void:
	if _wagen.is_empty():
		return
	for i in _wagen.size():   # elektrisch faehrt nur der kleine Triebwagen (ein Wagen), die anderen bleiben unsichtbar
		_wagen[i].visible = not pause and i < _anzahl()
	if pause:
		return
	if _halt > 0.0:
		_halt -= delta
	else:
		var vorher := _ort
		_ort = fposmod(_ort + TEMPO * delta, _laenge)
		if halt_bei >= 0:
			var ziel: float = float(_abschnitte[halt_bei])
			var drin: bool = (vorher < ziel and _ort >= ziel) or (vorher > _ort and (vorher < ziel or _ort >= ziel))
			if drin and not _gehalten:
				_halt = HALT
				_gehalten = true
				_ort = ziel
			elif not drin:
				_gehalten = false
	for i in _anzahl():
		var vorn: float = _ort - i * (LAENGE + LUECKE)
		var mitte: Vector2 = _punkt(vorn - LAENGE / 2.0)   # genau auf dem Gleis, auch in Kurven
		var n: Node2D = _wagen[i]
		n.position = welt.iso(mitte)
		n.z_index = 1 if bahnhof.has_point(mitte) and welt.haus_flaechen.has(bahnhof_id) and not welt.leere_plaetze.has(bahnhof_id) else 0
		n.set_meta("vorn", _punkt(vorn))
		n.set_meta("hinten", _punkt(vorn - LAENGE))
		n.queue_redraw()

func _anzahl() -> int:
	return 1 if elektrisch and ResourceLoader.exists("res://assets/verkehr/tw_klein_v.png") else _wagen.size()

# Elektrischer Zug: die gezeichneten Triebwagen-Bilder (Bogen V9 und V10), je nach Fahrtrichtung auf dem Bildschirm.
# Ein einzelner Wagen ist der kleine Triebwagen mit acht Ansichten, mehrere sind Kopf-, Mittel- und Endwagen mit vier.
const TW_LANG := 104.0
func _zeichne_bild(n: Node2D, nr: int, a: Vector2, b: Vector2) -> bool:
	var d: Vector2 = welt.iso(a) - welt.iso(b)
	var pfad: String
	var spiegeln := false
	var lang := TW_LANG
	if bild_breite <= 120.0:
		var w: int = posmod(roundi(d.angle() / (PI / 4.0)), 8)   # 0 = rechts, 1 = rechts unten, 2 = unten ...
		match w:
			0: pfad = "tw_klein_o_v"
			4: pfad = "tw_klein_o_h"
			2:
				pfad = "tw_klein_s_v"
				lang = TW_LANG * 0.55
			6:
				pfad = "tw_klein_s_h"
				lang = TW_LANG * 0.55
			1: pfad = "tw_klein_v"
			3:
				pfad = "tw_klein_v"
				spiegeln = true
			7: pfad = "tw_klein_h"
			_:
				pfad = "tw_klein_h"
				spiegeln = true
	else:   # der grosse Zug auf Besuch: gleiche Wagen und gleiche Groesse wie auf dem grossen Gleis
		lang = bild_breite
		var letzter: bool = nr == _wagen.size() - 1 and nr > 0
		if absf(d.x) > absf(d.y) * 0.75 and absf(d.x) < absf(d.y) * 4.5:
			var tw: String = "tw_kopf" if nr == 0 else ("tw_ende" if letzter else "tw_mitte")
			pfad = "%s_%s" % [tw, "v" if d.y > 0.0 else "h"]
			spiegeln = d.x < 0.0
		elif absf(d.x) > absf(d.y):
			pfad = "tw_klein_o_v" if (d.x > 0.0) != letzter else "tw_klein_o_h"
			lang = bild_breite * 1.15
		else:
			pfad = "tw_klein_s_v" if (d.y > 0.0) != letzter else "tw_klein_s_h"
			lang = bild_breite * 0.46
	pfad = "res://assets/verkehr/%s.png" % pfad
	if not ResourceLoader.exists(pfad):
		return false
	var sp: Sprite2D = _bild(n)
	var rauch = n.get_node_or_null("Rauch")
	if rauch != null:   # vorher fuhr hier die Diesellok
		rauch.queue_free()
	sp.texture = load(pfad)
	var g: Vector2 = sp.texture.get_size()
	var f: float = lang / maxf(g.x, g.y * 0.5)
	sp.scale = Vector2(f, f)
	sp.flip_h = spiegeln
	# so hoch ueber dem unteren Bildrand liegt die Gleismitte: schraeg wie beim grossen Zug, von der Seite knapp, von vorne ein Drittel
	var fuss: float = g.x / 4.0
	if pfad.contains("_o_"):
		fuss = g.x * 0.05
	elif pfad.contains("_s_"):
		fuss = g.y * 0.33
	sp.offset = Vector2(-g.x / 2.0, -g.y + fuss)
	_neige(sp, d, 0.0 if pfad.contains("_o_") else (PI / 2.0 if pfad.contains("_s_") else atan(0.5)))
	return true

# In Kurven dreht sich das Bild ein wenig mit dem Gleis (steil = Neigung, in der es gemalt ist)
func _neige(sp: Sprite2D, d: Vector2, steil: float) -> void:
	var ist: float = atan2(absf(d.y), absf(d.x))
	# dieselbe Grenze wie bei der Bildwahl (d.y > 0): genau waagrecht drehte das Bild sonst verkehrt herum
	var runter: bool = d.y > 0.0
	sp.rotation = clampf(ist - steil, -0.45, 0.45) * (1.0 if (d.x >= 0.0) == runter else -1.0)

func _bild(n: Node2D) -> Sprite2D:
	var sp: Sprite2D = n.get_node_or_null("bild")
	if sp == null:   # wie beim grossen Zug (Bahn.gd): ein Sprite je Wagen
		sp = Sprite2D.new()
		sp.name = "bild"
		sp.centered = false
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		n.add_child(sp)
	return sp

func _wagen_name(nr: int) -> String:
	if nostalgie:
		return "zug_dampflok" if nr == 0 else ("zug_nostalgie_gruen" if nr % 2 == 1 else "zug_nostalgie_rot")
	return "zug_diesellok" if nr == 0 else "zug_wagen_alt"

# Ohne Oberleitung: Diesellok und Personenwagen wie beim grossen Zug. Die Bilder gibt es schraeg nach unten (_v)
# und nach oben (_h), nach links gespiegelt.
func _lok_bild(n: Node2D, nr: int, a: Vector2, b: Vector2) -> bool:
	if ZugBild.kann(_wagen_name(nr)) and a != b:   # gemaltes Bild, das sich mit dem Gleis dreht
		var alt = n.get_node_or_null("bild")
		if alt != null:
			alt.free()
		ZugBild.zeichne(n, _wagen_name(nr), a - b, bild_breite / 224.0)
		if _wagen_name(nr) in ["zug_diesellok", "zug_dampflok"]:
			var qualm = n.get_node_or_null("Rauch")
			if qualm == null:
				qualm = welt.rauchfahne(bild_breite / 165.0)
				qualm.dampf = nostalgie
				n.add_child(qualm)
			qualm.position = ZugBild.schlot("zug_dampflok", a - b, bild_breite / 224.0) if nostalgie else Vector2(0, -0.31 * bild_breite)   # am Schlot, sonst am Dach
		return true
	var d: Vector2 = welt.iso(a) - welt.iso(b)
	var pfad := "res://assets/verkehr/%s_%s.png" % [_wagen_name(nr), "v" if d.y > 0.0 else "h"]
	var steil: float = atan(0.5)
	var lang: float = bild_breite
	if absf(atan2(absf(d.y), absf(d.x)) - steil) > 0.45:   # genau senkrecht oder waagrecht: eigene Ansicht, sonst gezeichnet
		if absf(d.x) > absf(d.y):
			pfad = "res://assets/verkehr/%s_o_%s.png" % [_wagen_name(nr), "v" if d.x > 0.0 else "h"]
			steil = 0.0
			lang *= 1.15
		else:
			pfad = "res://assets/verkehr/%s_s_%s.png" % [_wagen_name(nr), "v" if d.y > 0.0 else "h"]
			steil = PI / 2.0
			lang *= 0.46
	if not ResourceLoader.exists(pfad):
		for name in ["bild", "Rauch"]:   # das schraege Bild stuende neben den Schienen
			var alt = n.get_node_or_null(name)
			if alt != null:
				alt.free()
		return false
	var sp: Sprite2D = _bild(n)
	sp.texture = load(pfad)
	var g: Vector2 = sp.texture.get_size()
	var f: float = lang / maxf(g.x, g.y * 0.5)
	sp.scale = Vector2(f, f)
	sp.flip_h = d.x < 0.0 and steil > 0.0 and steil < 1.0
	var fuss: float = g.x / 4.0 if steil > 0.0 and steil < 1.0 else (g.x * 0.05 if steil == 0.0 else g.y * 0.33)
	sp.offset = Vector2(-g.x / 2.0, -g.y + fuss)
	_neige(sp, d, steil)
	if nr == 0:   # die Diesellok raucht wie auf dem grossen Gleis
		var rauch = n.get_node_or_null("Rauch")
		if rauch == null:
			rauch = welt.rauchfahne(bild_breite / 165.0)
			n.add_child(rauch)
		rauch.position = ((sp.offset + sp.texture.get_size() * Vector2(0.5, 0.28)) * f).rotated(sp.rotation)
	return true

func _zeichne(n: Node2D, nr: int) -> void:
	if not n.has_meta("vorn"):
		return
	var a: Vector2 = n.get_meta("vorn")
	var b: Vector2 = n.get_meta("hinten")
	if elektrisch and _zeichne_bild(n, nr, a, b):
		return
	if not elektrisch and _lok_bild(n, nr, a, b):
		return
	var r: Vector2 = (a - b).normalized()
	var gross: bool = bild_breite > 120.0   # so gross wie die Bilder des grossen Zugs
	var q := Vector2(-r.y, r.x) * BREITE / 2.0 * (1.5 if gross else 1.0)
	var boden: Array = [a + q, a - q, b - q, b + q]
	var unten: Array = []
	for p in boden:
		unten.append(welt.iso(p) - n.position)
	var hoch := Vector2(0, -HOEHE * (1.5 if gross else 1.0))
	var farbe := Color(0.82, 0.16, 0.14) if elektrisch else (Color(0.55, 0.14, 0.12) if nr == 0 else Color(0.22, 0.46, 0.3))
	n.draw_colored_polygon(PackedVector2Array(unten.map(func(p): return p + Vector2(3, 4))), Color(0, 0, 0, 0.2))   # Schatten
	for i in 4:   # Seiten, die zum Betrachter zeigen
		var p0: Vector2 = unten[i]
		var p1: Vector2 = unten[(i + 1) % 4]
		var aussen: Vector2 = ((p0 + p1) / 2.0) - (unten[0] + unten[2]) / 2.0
		if aussen.y <= 0.0:
			continue
		n.draw_colored_polygon(PackedVector2Array([p0, p1, p1 + hoch, p0 + hoch]), farbe.darkened(0.15))
		var f0: Vector2 = p0.lerp(p1, 0.1) + hoch * 0.45
		var f1: Vector2 = p0.lerp(p1, 0.9) + hoch * 0.45
		n.draw_colored_polygon(PackedVector2Array([f0, f1, f1 + hoch * 0.32, f0 + hoch * 0.32]), Color(0.75, 0.86, 0.95))   # Fensterband
		n.draw_line(p0 + hoch * 0.12, p1 + hoch * 0.12, Color(0.95, 0.95, 0.92), 1.5)
	n.draw_colored_polygon(PackedVector2Array(unten.map(func(p): return p + hoch)), Color(0.78, 0.79, 0.82))   # Dach
	if elektrisch and nr == 0:   # Stromabnehmer
		var m: Vector2 = ((unten[0] + unten[2]) / 2.0) + hoch
		n.draw_line(m, m + Vector2(0, -12), Color(0.2, 0.2, 0.22), 1.6)
		n.draw_line(m + Vector2(-6, -12), m + Vector2(6, -12), Color(0.2, 0.2, 0.22), 1.6)
